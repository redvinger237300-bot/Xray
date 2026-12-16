const express = require('express');
const cors = require('cors');
const helmet = require('helmet');
const rateLimit = require('express-rate-limit');
const bcrypt = require('bcryptjs');
const fs = require('fs-extra');
const path = require('path');
const cron = require('node-cron');
const pino = require('pino');
const {
  default: makeWASocket,
  useMultiFileAuthState,
  DisconnectReason
} = require('@whiskeysockets/baileys');

const vpsConfig = require('./vps.json');
const app = express();

// ─── Security Middleware ───────────────────────────────────────────────────────
app.use(helmet());
app.use(cors({ origin: '*' }));
app.use(express.json({ limit: '10mb' }));

// Rate limit: 100 request per 15 menit per IP
const limiter = rateLimit({
  windowMs: 15 * 60 * 1000,
  max: 100,
  message: { success: false, message: 'Terlalu banyak request, coba lagi nanti' }
});
app.use(limiter);

// ─── Baileys State (Sultan API gabung di sini) ────────────────────────────────
let sock;
let waConnected = false;
let waConnecting = false;

async function startWhatsApp() {
  if (waConnecting) return;
  waConnecting = true;

  const { state, saveCreds } = await useMultiFileAuthState('./session');

  sock = makeWASocket({
    auth: state,
    logger: pino({ level: 'silent' }), // silent agar log bersih
    browser: ['Crass Project', 'Chrome', '1.0.0']
  });

  sock.ev.on('creds.update', saveCreds);

  sock.ev.on('connection.update', async ({ connection, lastDisconnect }) => {
    if (connection === 'open') {
      waConnected = true;
      waConnecting = false;
      console.log('✅ WhatsApp Sender Connected!');
    }

    if (connection === 'close') {
      waConnected = false;
      waConnecting = false;
      const code = lastDisconnect?.error?.output?.statusCode;
      // Auto reconnect kecuali logged out
      if (code !== DisconnectReason.loggedOut) {
        console.log('🔄 Reconnecting WhatsApp...');
        setTimeout(startWhatsApp, 3000);
      } else {
        console.log('❌ WhatsApp logged out. Pair ulang lewat /wa/pair');
      }
    }
  });
}

// ─── WhatsApp Routes (Sultan API) ─────────────────────────────────────────────

// POST /wa/pair - Generate pairing code untuk sender
app.post('/wa/pair', async (req, res) => {
  try {
    const { number } = req.body;

    if (!number || !/^\d{10,15}$/.test(number)) {
      return res.status(400).json({
        success: false,
        message: 'Nomor wajib diisi, format: 62xxxxxxxxxx tanpa +'
      });
    }

    if (!sock) {
      return res.status(503).json({
        success: false,
        message: 'WhatsApp socket belum siap, tunggu beberapa detik'
      });
    }

    if (sock.authState.creds.registered) {
      return res.status(400).json({
        success: false,
        message: 'Sender sudah terhubung, tidak perlu pair ulang'
      });
    }

    const code = await sock.requestPairingCode(number);

    res.json({
      success: true,
      pairingCode: code,
      message: `Masukkan kode ${code} di WhatsApp nomor ${number}`
    });

  } catch (error) {
    res.status(500).json({ success: false, message: error.message });
  }
});

// GET /wa/status - Cek status koneksi WA
app.get('/wa/status', (req, res) => {
  res.json({
    success: true,
    connected: waConnected,
    pairingReady: !!sock
  });
});

// ─── App Routes ───────────────────────────────────────────────────────────────
app.use('/auth', require('./routes/auth'));
app.use('/sender', require('./routes/sender'));
app.use('/crash', require('./routes/crash')(getSock)); // inject sock getter
app.use('/dev', require('./routes/dev'));

// Getter sock & status untuk dipakai di routes/crash.js
function getSock() {
  return { sock, waConnected };
}

// Health check
app.get('/ping', (req, res) => {
  res.json({
    success: true,
    message: 'Crass Project API Online',
    version: '1.0.0',
    waConnected
  });
});

// 404 handler
app.use((req, res) => {
  res.status(404).json({ success: false, message: 'Endpoint tidak ditemukan' });
});

// ─── Init Dev Account ─────────────────────────────────────────────────────────
async function initDevAccount() {
  const DB_PATH = path.join(__dirname, 'database.json');
  const db = fs.readJsonSync(DB_PATH);
  const dev = db.users.find(u => u.username === 'sultan' && u.role === 'dev');

  if (dev && dev.password.includes('placeholder')) {
    dev.password = await bcrypt.hash('akunmlff', 10);
    dev.senderResetDate = new Date().toISOString();
    fs.writeJsonSync(DB_PATH, db, { spaces: 2 });
    console.log('✅ Dev account initialized: sultan / akunmlff');
  }
}

// ─── Cron: Reset sender harian ────────────────────────────────────────────────
cron.schedule('0 0 * * *', () => {
  const DB_PATH = path.join(__dirname, 'database.json');
  const db = fs.readJsonSync(DB_PATH);
  db.users.forEach(user => {
    if (user.role !== 'dev') {
      user.senderUsed = 0;
      user.senderResetDate = new Date().toISOString();
    }
  });
  fs.writeJsonSync(DB_PATH, db, { spaces: 2 });
  console.log('🔄 Sender usage direset (daily reset)');
});

// ─── Start ────────────────────────────────────────────────────────────────────
initDevAccount().then(() => {
  app.listen(vpsConfig.port, vpsConfig.host, () => {
    console.log(`🚀 Crass Project API running at ${vpsConfig.baseUrl}`);
    console.log(`📌 Port: ${vpsConfig.port}`);
    // Start Baileys WA connection
    startWhatsApp();
  });
});
