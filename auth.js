const jwt = require('jsonwebtoken');
const fs = require('fs-extra');
const path = require('path');
const { jwtSecret } = require('../keylist.json');

// Baca database live
const getDB = () => fs.readJsonSync(path.join(__dirname, '../database.json'));

// Verifikasi JWT token dari header Authorization
const authMiddleware = (req, res, next) => {
  const authHeader = req.headers['authorization'];
  if (!authHeader) return res.status(401).json({ success: false, message: 'Token tidak ditemukan' });

  const token = authHeader.split(' ')[1];
  if (!token) return res.status(401).json({ success: false, message: 'Format token salah' });

  try {
    const decoded = jwt.verify(token, jwtSecret);
    const db = getDB();
    // Cari user di database, pastikan masih aktif
    const user = db.users.find(u => u.id === decoded.id && u.isActive);
    if (!user) return res.status(401).json({ success: false, message: 'User tidak ditemukan / nonaktif' });

    req.user = user; // inject user ke request
    next();
  } catch (err) {
    return res.status(401).json({ success: false, message: 'Token tidak valid atau expired' });
  }
};

// Middleware role-based access
const requireRole = (...roles) => {
  return (req, res, next) => {
    if (!roles.includes(req.user.role)) {
      return res.status(403).json({ success: false, message: 'Akses ditolak untuk role kamu' });
    }
    next();
  };
};

module.exports = { authMiddleware, requireRole };
