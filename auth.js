const express = require('express');
const router = express.Router();
const bcrypt = require('bcryptjs');
const jwt = require('jsonwebtoken');
const fs = require('fs-extra');
const path = require('path');
const { v4: uuidv4 } = require('uuid');
const { jwtSecret } = require('../keylist.json');
const { authMiddleware, requireRole } = require('../middleware/auth');

const DB_PATH = path.join(__dirname, '../database.json');
const getDB = () => fs.readJsonSync(DB_PATH);
const saveDB = (db) => fs.writeJsonSync(DB_PATH, db, { spaces: 2 });

// POST /auth/login - Login semua role
router.post('/login', async (req, res) => {
  try {
    const { username, password } = req.body;
    if (!username || !password)
      return res.status(400).json({ success: false, message: 'Username dan password wajib diisi' });

    const db = getDB();
    const user = db.users.find(u => u.username === username && u.isActive);
    if (!user)
      return res.status(401).json({ success: false, message: 'Username tidak ditemukan' });

    // Bandingkan password hash
    const match = await bcrypt.compare(password, user.password);
    if (!match)
      return res.status(401).json({ success: false, message: 'Password salah' });

    // Generate JWT 7 hari
    const token = jwt.sign({ id: user.id, role: user.role }, jwtSecret, { expiresIn: '7d' });

    res.json({
      success: true,
      token,
      user: {
        id: user.id,
        username: user.username,
        role: user.role,
        senderLimit: user.senderLimit,
        senderUsed: user.senderUsed
      }
    });
  } catch (err) {
    res.status(500).json({ success: false, message: 'Server error', error: err.message });
  }
});

// POST /auth/create-user - Dev bisa buat semua, Reseller hanya buat premium
router.post('/create-user', authMiddleware, async (req, res) => {
  try {
    const { username, password, role } = req.body;
    const creator = req.user;

    // Validasi role yang boleh dibuat
    const allowedByDev = ['dev', 'owner', 'admin', 'reseller', 'premium'];
    const allowedByOwner = ['admin', 'reseller', 'premium'];
    const allowedByAdmin = ['reseller', 'premium'];
    const allowedByReseller = ['premium'];

    let allowed = [];
    if (creator.role === 'dev') allowed = allowedByDev;
    else if (creator.role === 'owner') allowed = allowedByOwner;
    else if (creator.role === 'admin') allowed = allowedByAdmin;
    else if (creator.role === 'reseller') allowed = allowedByReseller;
    else return res.status(403).json({ success: false, message: 'Role kamu tidak bisa buat user' });

    if (!allowed.includes(role))
      return res.status(403).json({ success: false, message: `Role kamu tidak bisa membuat user dengan role ${role}` });

    const db = getDB();
    // Cek username duplicate
    if (db.users.find(u => u.username === username))
      return res.status(400).json({ success: false, message: 'Username sudah dipakai' });

    const hashedPass = await bcrypt.hash(password, 10);

    // Sender limit per role
    const senderLimitMap = {
      dev: 999,
      owner: 2,
      admin: 2,
      reseller: 2,
      premium: 2
    };

    const newUser = {
      id: uuidv4(),
      username,
      password: hashedPass,
      role,
      createdBy: creator.id,
      createdAt: new Date().toISOString(),
      senderLimit: senderLimitMap[role] || 2,
      senderUsed: 0,
      senderResetDate: new Date().toISOString(),
      isActive: true
    };

    db.users.push(newUser);
    saveDB(db);

    res.json({ success: true, message: `User ${username} (${role}) berhasil dibuat`, userId: newUser.id });
  } catch (err) {
    res.status(500).json({ success: false, message: 'Server error', error: err.message });
  }
});

// GET /auth/users - Dev/Owner/Admin lihat semua user
router.get('/users', authMiddleware, requireRole('dev', 'owner', 'admin'), (req, res) => {
  const db = getDB();
  // Filter berdasarkan role
  let users = db.users;
  if (req.user.role === 'admin') users = users.filter(u => ['reseller', 'premium'].includes(u.role));
  if (req.user.role === 'owner') users = users.filter(u => u.role !== 'dev');

  res.json({
    success: true,
    users: users.map(u => ({
      id: u.id,
      username: u.username,
      role: u.role,
      isActive: u.isActive,
      senderLimit: u.senderLimit,
      senderUsed: u.senderUsed,
      createdAt: u.createdAt
    }))
  });
});

// DELETE /auth/delete-user/:id - Dev bisa hapus semua
router.delete('/delete-user/:id', authMiddleware, requireRole('dev', 'owner', 'admin'), (req, res) => {
  const db = getDB();
  const idx = db.users.findIndex(u => u.id === req.params.id);
  if (idx === -1) return res.status(404).json({ success: false, message: 'User tidak ditemukan' });

  // Owner/Admin tidak bisa hapus dev
  if (db.users[idx].role === 'dev' && req.user.role !== 'dev')
    return res.status(403).json({ success: false, message: 'Tidak bisa hapus Dev' });

  db.users.splice(idx, 1);
  saveDB(db);
  res.json({ success: true, message: 'User berhasil dihapus' });
});

// PATCH /auth/toggle-user/:id - Aktif/nonaktifkan user
router.patch('/toggle-user/:id', authMiddleware, requireRole('dev', 'owner', 'admin'), (req, res) => {
  const db = getDB();
  const user = db.users.find(u => u.id === req.params.id);
  if (!user) return res.status(404).json({ success: false, message: 'User tidak ditemukan' });

  user.isActive = !user.isActive;
  saveDB(db);
  res.json({ success: true, message: `User ${user.username} sekarang ${user.isActive ? 'aktif' : 'nonaktif'}` });
});

module.exports = router;
