export const allowedTables = ['all_stocks', 'customers', 'suppliers', 'categories', 'units', 'companies'];

export const importGenericCsv = async (req, res, db) => {
    try {
        const { tableName, mappings, data } = req.body;
        
        if (!allowedTables.includes(tableName)) {
            return res.status(403).json({ success: false, message: "Table not allowed for import" });
        }
        
        if (!data || data.length === 0) {
            return res.status(400).json({ success: false, message: "No data provided" });
        }

        // Get actual schema to validate mappings (on pool connection)
        const schemaResult = await db.query(`
            SELECT column_name, data_type, is_nullable
            FROM information_schema.columns
            WHERE table_name = $1 AND table_schema = 'public';
        `, [tableName]);
        const schemaCols = schemaResult.rows.map(r => r.column_name);
        const schemaTypes = {};
        schemaResult.rows.forEach(r => { schemaTypes[r.column_name] = r.data_type; });

        const targetCols = Object.keys(mappings).filter(col => schemaCols.includes(col));
        if (targetCols.length === 0) {
            return res.status(400).json({ success: false, message: "No valid mappings provided" });
        }

        // Dedicated client for transaction
        const client = await db.connect();
        try {
            await client.query('BEGIN');
            
            let insertedCount = 0;
            for (const row of data) {
                const cols = [];
                const vals = [];
                const params = [];
                let pCounter = 1;

                for (const tCol of targetCols) {
                    const csvCol = mappings[tCol];
                    if (row[csvCol] !== undefined && row[csvCol] !== null && row[csvCol] !== "") {
                        let val = row[csvCol];
                        const dataType = schemaTypes[tCol];
                        if (dataType && ['numeric', 'integer', 'real', 'double precision', 'decimal', 'money'].includes(dataType) && typeof val === 'string') {
                            val = val.replace(/,/g, '');
                        }
                        cols.push(tCol);
                        params.push(val);
                        vals.push(`$${pCounter}`);
                        pCounter++;
                    }
                }

                if (cols.length > 0) {
                    const query = `INSERT INTO ${tableName} (${cols.join(', ')}) VALUES (${vals.join(', ')})`;
                    await client.query(query, params);
                    insertedCount++;
                }
            }
            
            await client.query('COMMIT');
            res.json({ success: true, message: `Successfully imported ${insertedCount} rows into ${tableName}` });
        } catch (err) {
            await client.query('ROLLBACK');
            throw err;
        } finally {
            client.release();
        }
    } catch (err) {
        console.error("Bulk import error:", err);
        res.status(500).json({ success: false, message: err.message });
    }
};

export const importStocksCsv = async (req, res, db) => {
    try {
        const { mappings, data } = req.body;
        const userId = req.user ? req.user.id : 1;

        if (!data || data.length === 0) {
            return res.status(400).json({ success: false, message: "No data provided" });
        }

        // 1. Upfront Schema and Mapping Validations
        if (!mappings['name'] || !mappings['unit']) {
            return res.status(400).json({ 
                success: false, 
                message: "Missing mandatory mappings: 'Item Name' and 'Base Unit' are required." 
            });
        }

        // Validate mappings against actual all_stocks schema
        const actualSchemaResult = await db.query(`
            SELECT column_name, data_type
            FROM information_schema.columns
            WHERE table_name = 'all_stocks' AND table_schema = 'public';
        `);
        const allStockValidCols = actualSchemaResult.rows.map(r => r.column_name);
        const allStockTypes = {};
        actualSchemaResult.rows.forEach(r => { allStockTypes[r.column_name] = r.data_type; });

        // 2. Database Transaction Phase with dedicated client
        const client = await db.connect();
        try {
            await client.query('BEGIN');
            
            let insertedCount = 0;
            
            for (const row of data) {
                // Resolve Unit ID
                let unitId = null;
                const unitCol = mappings['unit'];
                const unitName = row[unitCol];
                const unitRes = await client.query('SELECT id FROM units WHERE name = $1', [unitName]);
                if (unitRes.rows.length > 0) {
                    unitId = unitRes.rows[0].id;
                } else {
                    const newUnit = await client.query('INSERT INTO units (name) VALUES ($1) RETURNING id', [unitName]);
                    unitId = newUnit.rows[0].id;
                }

                // Resolve Category ID (Optional)
                let categoryId = null;
                const catCol = mappings['category'];
                if (catCol && row[catCol] !== undefined && row[catCol] !== null && String(row[catCol]).trim() !== '') {
                    const catVal = String(row[catCol]).trim();
                    const catNum = parseInt(catVal, 10);
                    if (!isNaN(catNum)) {
                        const catRes = await client.query('SELECT id FROM categories WHERE id = $1', [catNum]);
                        if (catRes.rows.length > 0) categoryId = catRes.rows[0].id;
                    }
                    if (!categoryId) {
                        const catRes = await client.query('SELECT id FROM categories WHERE LOWER(name) = LOWER($1)', [catVal]);
                        if (catRes.rows.length > 0) {
                            categoryId = catRes.rows[0].id;
                        } else if (isNaN(catNum)) {
                            const newCat = await client.query('INSERT INTO categories (name) VALUES ($1) RETURNING id', [catVal]);
                            categoryId = newCat.rows[0].id;
                        }
                    }
                }

                // If no category was resolved, use an existing fallback category to prevent foreign key violation
                if (!categoryId) {
                    const fallbackCat = await client.query("SELECT id FROM categories WHERE id = 0 OR LOWER(name) = 'uncategorized' ORDER BY id ASC LIMIT 1");
                    if (fallbackCat.rows.length > 0) {
                        categoryId = fallbackCat.rows[0].id;
                    } else {
                        const anyCat = await client.query("SELECT id FROM categories ORDER BY id ASC LIMIT 1");
                        if (anyCat.rows.length > 0) {
                            categoryId = anyCat.rows[0].id;
                        } else {
                            const newCat = await client.query("INSERT INTO categories (name) VALUES ('Uncategorized') RETURNING id");
                            categoryId = newCat.rows[0].id;
                        }
                    }
                }

                // Resolve Company ID (Optional)
                let companyId = null;
                const compCol = mappings['company'];
                if (compCol && row[compCol] !== undefined && row[compCol] !== null && String(row[compCol]).trim() !== '') {
                    const compVal = String(row[compCol]).trim();
                    const compNum = parseInt(compVal, 10);
                    if (!isNaN(compNum)) {
                        const compRes = await client.query('SELECT id FROM companies WHERE id = $1', [compNum]);
                        if (compRes.rows.length > 0) companyId = compRes.rows[0].id;
                    }
                    if (!companyId) {
                        const compRes = await client.query('SELECT id FROM companies WHERE name = $1', [compVal]);
                        if (compRes.rows.length > 0) {
                            companyId = compRes.rows[0].id;
                        } else if (isNaN(compNum)) {
                            const newComp = await client.query('INSERT INTO companies (name) VALUES ($1) RETURNING id', [compVal]);
                            companyId = newComp.rows[0].id;
                        }
                    }
                }

                // Build all_stocks insert
                const stockCols = ['unit_id', 'category_id', 'company_id', 'user_id'];
                const stockVals = [unitId, categoryId, companyId, userId];
                
                for (const [dbCol, csvCol] of Object.entries(mappings)) {
                    // Ignore virtual columns and overridden IDs
                    if (['unit', 'category', 'company', 'quantity', 'cost_per_unit', 'expiry_date', 'unit_id', 'category_id', 'company_id', 'user_id'].includes(dbCol)) {
                        continue;
                    }
                    
                    if (allStockValidCols.includes(dbCol)) {
                        if (row[csvCol] !== undefined && row[csvCol] !== null && row[csvCol] !== "") {
                            let val = row[csvCol];
                            const dataType = allStockTypes[dbCol];
                            if (dataType && ['numeric', 'integer', 'real', 'double precision', 'decimal', 'money'].includes(dataType) && typeof val === 'string') {
                                val = val.replace(/,/g, '');
                            }
                            stockCols.push(dbCol);
                            stockVals.push(val);
                        }
                    }
                }
                
                const paramsList = stockCols.map((_, i) => `$${i + 1}`).join(', ');
                const insertQuery = `INSERT INTO all_stocks (${stockCols.join(', ')}) VALUES (${paramsList}) RETURNING id`;
                const result = await client.query(insertQuery, stockVals);
                const productId = result.rows[0].id;
                
                // Handle stock_lots if quantity > 0
                const qtyCol = mappings['quantity'];
                const qtyStr = qtyCol && row[qtyCol] ? String(row[qtyCol]).replace(/,/g, '') : '0';
                const quantity = parseFloat(qtyStr);
                if (quantity > 0) {
                    const costCol = mappings['cost_per_unit'];
                    const costStr = costCol && row[costCol] ? String(row[costCol]).replace(/,/g, '') : '0';
                    const costVal = parseFloat(costStr) || 0;
                    
                    const expiryCol = mappings['expiry_date'];
                    let expiryDateVal = expiryCol && row[expiryCol] ? row[expiryCol] : null;
                    if (expiryDateVal && isNaN(Date.parse(expiryDateVal))) {
                        expiryDateVal = null;
                    }
                    
                    await client.query(`
                        INSERT INTO stock_lots (product_id, quantity_in_lot, cost_per_unit, expiry_date)
                        VALUES ($1, $2, $3, $4)
                    `, [productId, quantity, costVal, expiryDateVal]);
                }
                
                insertedCount++;
            }
            
            await client.query('COMMIT');
            res.json({ success: true, message: `Successfully imported ${insertedCount} stock items.` });
        } catch (err) {
            await client.query('ROLLBACK');
            throw err;
        } finally {
            client.release();
        }
    } catch (err) {
        console.error("Bulk stock import error:", err);
        res.status(500).json({ success: false, message: err.message });
    }
};
