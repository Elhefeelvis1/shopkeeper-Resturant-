import React, { useState, useEffect } from 'react';
import { db } from '../db/dexieDb';
import { syncAll } from '../services/syncService';
import { useToast } from '../context/ToastContext';
import { X, RefreshCw, AlertCircle, ShoppingBag, CheckCircle2, Clock } from 'lucide-react';

const OfflineQueueModal = ({ isOpen, onClose, onQueueUpdated }) => {
  const [salesQueue, setSalesQueue] = useState([]);
  const [isSyncing, setIsSyncing] = useState(false);
  const { showToast } = useToast();

  const loadQueues = async () => {
    try {
      const sales = await db.salesQueue.toArray();
      setSalesQueue(sales || []);
    } catch (err) {
      console.error('Failed to load sales queue:', err);
    }
  };

  useEffect(() => {
    if (isOpen) {
      loadQueues();
    }
  }, [isOpen]);

  if (!isOpen) return null;

  const handleSyncNow = async () => {
    if (!navigator.onLine) {
      showToast('error', 'Cannot sync while offline. Please connect to internet/server first.');
      return;
    }

    setIsSyncing(true);
    try {
      const result = await syncAll();
      await loadQueues();
      if (onQueueUpdated) onQueueUpdated();
      showToast('success', `Sync completed! ${result?.uploadedSales || 0} transaction(s) uploaded.`);
    } catch (err) {
      showToast('error', `Sync failed: ${err.message}`);
    } finally {
      setIsSyncing(false);
    }
  };

  const currentCount = salesQueue.length;

  return (
    <div className="fixed inset-0 z-50 bg-black/50 backdrop-blur-sm flex items-center justify-center p-4">
      <div className="bg-white rounded-2xl shadow-xl w-full max-w-2xl overflow-hidden flex flex-col max-h-[90vh]">
        {/* Modal Header */}
        <div className="flex items-center justify-between px-6 py-4 border-b border-gray-100 bg-gray-50/50">
          <div className="flex items-center gap-3">
            <div className="p-2 rounded-xl bg-amber-100 text-amber-700">
              <Clock size={20} />
            </div>
            <div>
              <h2 className="text-lg font-bold text-gray-800">Offline Sales Queue</h2>
              <p className="text-xs text-gray-500">
                {currentCount === 0 ? 'All transactions are synchronized' : `${currentCount} pending offline record(s)`}
              </p>
            </div>
          </div>
          <div className="flex items-center gap-2">
            <button
              onClick={handleSyncNow}
              disabled={isSyncing || currentCount === 0 || !navigator.onLine}
              className="flex items-center gap-1.5 px-3 py-1.5 text-white rounded-lg text-xs font-semibold shadow-sm transition disabled:opacity-50 cursor-pointer bg-indigo-600 hover:bg-indigo-700"
            >
              <RefreshCw size={14} className={isSyncing ? 'animate-spin' : ''} />
              <span>{isSyncing ? 'Syncing...' : 'Sync Now'}</span>
            </button>
            <button
              onClick={onClose}
              className="p-1.5 text-gray-400 hover:text-gray-600 hover:bg-gray-100 rounded-lg transition cursor-pointer"
            >
              <X size={18} />
            </button>
          </div>
        </div>

        {/* Content Body */}
        <div className="p-6 overflow-y-auto flex-1 space-y-3">
          {salesQueue.length === 0 ? (
            <div className="text-center py-12 text-gray-400">
              <CheckCircle2 size={40} className="mx-auto text-emerald-400 mb-2 opacity-80" />
              <p className="text-sm font-medium text-gray-600">No pending retail sales</p>
              <p className="text-xs text-gray-400 mt-1">All retail sales have been successfully sent to the main database.</p>
            </div>
          ) : (
            salesQueue.map((item) => (
              <div
                key={item.id}
                className={`p-4 rounded-xl border transition ${
                  item.error_message
                    ? 'border-red-200 bg-red-50/40'
                    : 'border-gray-200 bg-gray-50/50 hover:bg-gray-50'
                }`}
              >
                <div>
                  <div className="flex items-center gap-2 flex-wrap">
                    <span className="text-xs font-bold text-gray-800">
                      Amount: ₦{Number(item.payload?.totalAmount || 0).toLocaleString()}
                    </span>
                    <span className="text-[10px] px-2 py-0.5 rounded-full bg-indigo-100 text-indigo-700 font-medium">
                      {item.payload?.payRoute || 'Cash'}
                    </span>
                    <span className="text-[10px] px-2 py-0.5 rounded-full bg-gray-200 text-gray-700">
                      {item.payload?.items?.length || 0} item(s)
                    </span>
                    {item.status && (
                      <span className={`text-[10px] px-2 py-0.5 rounded-full font-medium ${
                        item.status === 'syncing' ? 'bg-amber-100 text-amber-700' : 'bg-blue-100 text-blue-700'
                      }`}>
                        {item.status}
                      </span>
                    )}
                  </div>
                  <p className="text-[11px] text-gray-500 mt-1">
                    Recorded: {new Date(item.created_at).toLocaleString()} • Attempts: {item.sync_attempts || 0}
                  </p>
                  {item.error_message && (
                    <div className="flex items-center gap-1.5 text-xs text-red-600 mt-2 bg-red-100/60 px-2.5 py-1.5 rounded-lg">
                      <AlertCircle size={14} className="shrink-0" />
                      <span>{item.error_message}</span>
                    </div>
                  )}
                </div>
              </div>
            ))
          )}
        </div>

        {/* Modal Footer */}
        <div className="px-6 py-3 border-t border-gray-100 bg-gray-50/50 flex justify-end">
          <button
            onClick={onClose}
            className="px-4 py-2 bg-white border border-gray-300 text-gray-700 hover:bg-gray-50 rounded-lg text-xs font-semibold shadow-xs transition cursor-pointer"
          >
            Close
          </button>
        </div>
      </div>
    </div>
  );
};

export default OfflineQueueModal;
