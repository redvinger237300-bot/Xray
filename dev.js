const express = require('express');
const router = express.Router();
const fs = require('fs-extra');
const path = require('path');
const { authMiddleware, requireRole } = require('../middleware/auth');

const DB_PATH = path.join(__dirname, '../database.json');
const getDB = () => fs.readJsonSync(DB_PATH);
const saveDB = (db) => fs.writeJsonSync(DB_PATH, db, { spaces: 2 });

// GET /dev/stats - Statistik keseluruhan (dev only)
router.get('/stats', authMiddleware, requireRole('dev'), (req, res) => {
  const db = getDB();
  res.json({
    success: true,
    stats: {
      totalUsers: db.users.length,
      activeUsers: db.users.filter(u => u.isActive).length,
      totalSenders: db.senders.length,
      activeSenders: db.senders.filter(s => s.isActive).length,
      totalLogs: db.logs.length,
      appConfig: db.config
    }
  });
});

// PATCH /dev/config - Update konfigurasi app (dev only)
router.patch('/config', authMiddleware, requireRole('dev'), (req, res) => {
  const db = getDB();
  const { maintenanceMode, appName } = req.body;

  if (maintenanceMode !== undefined) db.config.maintenanceMode = maintenanceMode;
  if (appName) db.config.appName = appName;

  saveDB(db);
  res.json({ success: true, message: 'Config berhasil diupdate', config: db.config });
});

// PATCH /dev/sender-limit/:userId - Dev set sender limit user tertentu
router.patch('/sender-limit/:userId', authMiddleware, requireRole('dev'), (req, res) => {
  const db = getDB();
  const { limit } = req.body;
  const user = db.users.find(u => u.id === req.params.userId);
  if (!user) return res.status(404).json({ success: false, message: 'User tidak ditemukan' });

  user.senderLimit = parseInt(limit);
  saveDB(db);
  res.json({ success: true, message: `Sender limit ${user.username} diset ke ${limit}` });
});

// POST /dev/reset-sender/:userId - Dev reset sender usage user
router.post('/reset-sender/:userId', authMiddleware, requireRole('dev'), (req, res) => {
  const db = getDB();
  const user = db.users.find(u => u.id === req.params.userId);
  if (!user) return res.status(404).json({ success: false, message: 'User tidak ditemukan' });

  user.senderUsed = 0;
  user.senderResetDate = new Date().toISOString();
  saveDB(db);
  res.json({ success: true, message: `Sender usage ${user.username} berhasil direset` });
});

// GET /dev/all-logs - Semua log activity (dev only)
router.get('/all-logs', authMiddleware, requireRole('dev'), (req, res) => {
  const db = getDB();
  res.json({ success: true, logs: db.logs.slice(-100) });
});

// DELETE /dev/clear-logs - Hapus semua log (dev only)
router.delete('/clear-logs', authMiddleware, requireRole('dev'), (req, res) => {
  const db = getDB();
  db.logs = [];
  saveDB(db);
  res.json({ success: true, message: 'Semua log berhasil dihapus' });
});

module.exports = router;
