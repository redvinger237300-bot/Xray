const express = require('express');
const router = express.Router();
const fs = require('fs-extra');
const path = require('path');
const { v4: uuidv4 } = require('uuid');
const { authMiddleware, requireRole } = require('../middleware/auth');

const DB_PATH = path.join(__dirname, '../database.json');
const getDB = () => fs.readJsonSync(DB_PATH);
const saveDB = (db) => fs.writeJsonSync(DB_PATH, db, { spaces: 2 });

// GET /sender/list - Lihat semua sender global + milik sendiri
router.get('/list', authMiddleware, (req, res) => {
  const db = getDB();
  const user = req.user;

  // Dev bisa lihat semua
  if (user.role === 'dev') {
    return res.json({ success: true, senders: db.senders });
  }

  // Role lain lihat sender global + sender private milik sendiri
  const visible = db.senders.filter(s =>
    s.type === 'global' || s.ownerId === user.id
  );

  res.json({ success: true, senders: visible });
});

// POST /sender/add-private - User pasang sender private sendiri (masuk ke global pool)
router.post('/add-private', authMiddleware, async (req, res) => {
  try {
    const { number, sessionData } = req.body; // number = nomor WA sender, sessionData = credentials baileys
    const user = req.user;

    if (!number || !sessionData)
      return res.status(400).json({ success: false, message: 'Nomor dan session data wajib diisi' });

    const db = getDB();

    // Cek apakah user sudah mencapai limit sender
    const userSenders = db.senders.filter(s => s.ownerId === user.id);
    if (user.role !== 'dev' && userSenders.length >= user.senderLimit)
      return res.status(400).json({ success: false, message: `Limit sender kamu sudah penuh (${user.senderLimit})` });

    const newSender = {
      id: uuidv4(),
      number,                    // nomor WA sender
      sessionData,               // session baileys / credentials
      type: 'global',            // sender private masuk ke global pool
      ownerId: user.id,          // pemilik asli sender ini
      ownerName: user.username,
      addedAt: new Date().toISOString(),
      isActive: true,
      usageCount: 0
    };

    db.senders.push(newSender);

    // Update senderUsed user
    const userInDB = db.users.find(u => u.id === user.id);
    if (userInDB) userInDB.senderUsed = userSenders.length + 1;

    saveDB(db);
    res.json({ success: true, message: `Sender ${number} berhasil ditambahkan ke pool global`, senderId: newSender.id });
  } catch (err) {
    res.status(500).json({ success: false, message: 'Server error', error: err.message });
  }
});

// POST /sender/add-global - Dev/Owner/Admin tambah sender langsung ke global
router.post('/add-global', authMiddleware, requireRole('dev', 'owner', 'admin'), async (req, res) => {
  try {
    const { number, sessionData } = req.body;
    if (!number || !sessionData)
      return res.status(400).json({ success: false, message: 'Nomor dan session data wajib' });

    const db = getDB();

    const newSender = {
      id: uuidv4(),
      number,
      sessionData,
      type: 'global',
      ownerId: req.user.id,
      ownerName: req.user.username,
      addedAt: new Date().toISOString(),
      isActive: true,
      usageCount: 0
    };

    db.senders.push(newSender);
    saveDB(db);
    res.json({ success: true, message: `Sender global ${number} berhasil ditambahkan`, senderId: newSender.id });
  } catch (err) {
    res.status(500).json({ success: false, message: 'Server error', error: err.message });
  }
});

// DELETE /sender/remove/:id - Hapus sender (dev bisa semua, owner sender milik sendiri)
router.delete('/remove/:id', authMiddleware, (req, res) => {
  const db = getDB();
  const user = req.user;
  const idx = db.senders.findIndex(s => s.id === req.params.id);
  if (idx === -1) return res.status(404).json({ success: false, message: 'Sender tidak ditemukan' });

  // Hanya dev atau pemilik sender yang bisa hapus
  if (user.role !== 'dev' && db.senders[idx].ownerId !== user.id)
    return res.status(403).json({ success: false, message: 'Kamu bukan pemilik sender ini' });

  // Update senderUsed
  const userInDB = db.users.find(u => u.id === user.id);
  if (userInDB && userInDB.senderUsed > 0) userInDB.senderUsed--;

  db.senders.splice(idx, 1);
  saveDB(db);
  res.json({ success: true, message: 'Sender berhasil dihapus' });
});

// GET /sender/status - Lihat jumlah sender tersisa
router.get('/status', authMiddleware, (req, res) => {
  const db = getDB();
  const user = req.user;
  const userInDB = db.users.find(u => u.id === user.id);

  const totalGlobal = db.senders.filter(s => s.type === 'global' && s.isActive).length;
  const myUsed = userInDB?.senderUsed || 0;
  const myLimit = userInDB?.senderLimit || 2;

  res.json({
    success: true,
    globalSenderCount: totalGlobal,
    mySenderUsed: myUsed,
    mySenderLimit: myLimit,
    mySenderRemaining: Math.max(0, myLimit - myUsed),
    nextResetDate: userInDB?.senderResetDate
  });
});

// PATCH /sender/toggle/:id - Dev aktif/nonaktifkan sender
router.patch('/toggle/:id', authMiddleware, requireRole('dev'), (req, res) => {
  const db = getDB();
  const sender = db.senders.find(s => s.id === req.params.id);
  if (!sender) return res.status(404).json({ success: false, message: 'Sender tidak ditemukan' });

  sender.isActive = !sender.isActive;
  saveDB(db);
  res.json({ success: true, message: `Sender ${sender.number} sekarang ${sender.isActive ? 'aktif' : 'nonaktif'}` });
});

module.exports = router;
