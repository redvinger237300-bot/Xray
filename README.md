# CRASS PROJECT — PANDUAN DEPLOYMENT

---

## STRUKTUR PROJECT

```
crass-project/
├── API_SERVER/     ← Backend Node.js (jalankan di VPS)
└── BASE_APK/       ← Source Flutter (build jadi APK)
```

---

## BAGIAN 1 — DEPLOY API SERVER

### Requirement
- VPS / Panel dengan Node.js v18+
- Port 3000 terbuka di firewall

### Langkah

**1. Upload folder `API_SERVER` ke VPS kamu**

**2. Install dependency**
```bash
cd API_SERVER
npm install
```

**3. Install Baileys (untuk nokos worker)**
```bash
npm install @whiskeysockets/baileys
```

**4. Edit konfigurasi VPS**
Buka `API_SERVER/vps.json` dan ubah:
```json
{
  "host": "0.0.0.0",
  "port": 3000,
  "baseUrl": "http://IP_VPS_KAMU:3000"
}
```
Ganti `IP_VPS_KAMU` dengan IP VPS kamu.

**5. Jalankan server**
```bash
node index.js
```
Atau pakai PM2 agar tetap hidup:
```bash
npm install -g pm2
pm2 start index.js --name crass-api
pm2 save
pm2 startup
```

**6. Test server online**
```
GET http://IP_VPS_KAMU:3000/ping
```
Response: `{"success":true,"message":"Crass Project API Online"}`

### Akun Dev Default
- Username: `sultan`
- Password: `akunmlff`
- Role: `dev` (akses penuh)

---

## BAGIAN 2 — BUILD APK

### Requirement
- Flutter SDK 3.x terinstall di PC
- Android Studio / JDK 17

### Langkah

**1. Edit BASE URL API**
Buka `BASE_APK/lib/services/api_service.dart`, ubah:
```dart
static const String baseUrl = 'http://IP_VPS_KAMU:3000';
```

**2. Taruh gambar Itachi**
Copy gambar Itachi (rename jadi `itachi_bg.png`) ke:
```
BASE_APK/assets/images/itachi_bg.png
```

**3. Download font Orbitron**
Download dari Google Fonts, taruh di:
```
BASE_APK/fonts/Orbitron-Regular.ttf
BASE_APK/fonts/Orbitron-Bold.ttf
```

**4. Install dependency Flutter**
```bash
cd BASE_APK
flutter pub get
```

**5. Build APK**
```bash
flutter build apk --release
```
APK tersimpan di: `BASE_APK/build/outputs/flutter-apk/app-release.apk`

**6. Install ke HP**
Transfer `app-release.apk` ke HP dan install.

---

## BAGIAN 3 — CARA PAKAI APK

### Login
- Buka APK → masukkan username & password
- Kalau server offline → muncul dialog SERVER OFFLINE → tekan RETRY setelah server online

### Tambah Sender Private
1. Masuk menu **SENDER**
2. Tekan **TAMBAH SENDER PRIVATE**
3. Masukkan nomor WA sender (`62xxxxxxxxxx`)
4. Masukkan **Session Data** (credentials Baileys dari nomor sender)
5. Sender otomatis masuk ke pool global

> **Apa itu Session Data?**
> Session data adalah file autentikasi WhatsApp dari library Baileys.
> Cara dapat: scan QR pakai script Baileys, lalu copy isi file `creds.json`

### Kirim Crash
1. Masuk menu **CRASH TOOL**
2. Masukkan nomor target (`62xxxxxxxxxx`)
3. Pilih sender dari dropdown
4. Set repeat count (berapa kali relay dikirim)
5. Tekan **SEND CRASH**

### Dev Panel (hanya role dev)
- Lihat statistik user, sender, log
- Toggle maintenance mode
- Hapus semua log
- Toggle aktif/nonaktif sender

### Jatah Sender Per Role
| Role | Jatah Sender |
|------|-------------|
| Dev | Unlimited |
| Owner | 2 |
| Admin | 2 |
| Reseller | 2 |
| Premium | 2 |

Jatah reset otomatis setiap hari jam 00:00.

---

## ROLE & KEMAMPUAN

| Fitur | Dev | Owner | Admin | Reseller | Premium |
|-------|-----|-------|-------|----------|---------|
| Crash Tool | ✅ | ✅ | ✅ | ✅ | ✅ |
| Tambah Sender Private | ✅ | ✅ | ✅ | ✅ | ✅ |
| Buat User Owner | ✅ | ❌ | ❌ | ❌ | ❌ |
| Buat User Admin | ✅ | ✅ | ❌ | ❌ | ❌ |
| Buat User Reseller | ✅ | ✅ | ✅ | ❌ | ❌ |
| Buat User Premium | ✅ | ✅ | ✅ | ✅ | ❌ |
| Dev Panel | ✅ | ❌ | ❌ | ❌ | ❌ |
| Toggle Sender | ✅ | ❌ | ❌ | ❌ | ❌ |
| Lihat Semua Log | ✅ | ✅ | ✅ | ❌ | ❌ |

---

## NOTES

- Setiap user pasang sender private → langsung masuk pool global
- Pool global bisa dipakai semua role
- Reset jatah sender: harian otomatis jam 00:00
- Dev tidak kena batas jatah sender
