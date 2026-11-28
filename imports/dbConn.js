import pg from 'pg';
import dotenv from 'dotenv';

dotenv.config();

const db = new pg.Pool({
    user: process.env.DB_USER || 'postgres',
    host: process.env.DB_HOST || 'localhost',
    database: process.env.DB_NAME || 'shop_keeper',
    password: process.env.DB_PASSWORD || 'Marcelinus',
    port: process.env.DB_PORT || 5432,

    // Connection Pool Limits
    max: 20,
    idleTimeoutMillis: 30000,
    connectionTimeoutMillis: 5000,
    maxUses: 7500,
});

export default db;