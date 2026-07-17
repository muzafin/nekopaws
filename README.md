<div align="center">

<img src="assets/images/logo_nekopaws.png" alt="NekoPaws Logo" width="100"/>

# 🐾 NekoPaws

### Aplikasi Perawatan Kucing & Komunitas Peduli Kucing Liar

[![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?style=for-the-badge&logo=flutter&logoColor=white)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-3.x-0175C2?style=for-the-badge&logo=dart&logoColor=white)](https://dart.dev)
[![Firebase](https://img.shields.io/badge/Firebase-FFCA28?style=for-the-badge&logo=firebase&logoColor=black)](https://firebase.google.com)
[![License](https://img.shields.io/badge/License-MIT-green?style=for-the-badge)](LICENSE)

**NekoPaws** adalah aplikasi mobile Android yang membantu pemilik kucing dalam merawat hewan peliharaannya secara digital, sekaligus membangun komunitas peduli kucing liar di sekitar kita.

[📥 Download APK](#-download-apk) · [📖 Fitur](#-fitur-utama) · [🛠️ Teknologi](#️-teknologi-yang-digunakan) · [🚀 Tahapan Pengembangan](#-tahapan-pengembangan)

</div>

---

## 📥 Download APK

| Versi | Link | Keterangan |
|-------|------|------------|
| v1.0.0 (Release) | [⬇️ Download APK](https://github.com/muzafin/nekopaws/releases/latest) | Versi lengkap dengan semua fitur |

> **Cara Install:** Aktifkan *Install from Unknown Sources* di Pengaturan HP kamu, lalu buka file APK yang sudah diunduh.

---

## ✨ Fitur Utama

| Fitur | Deskripsi |
|-------|-----------|
| 🔐 **Google Sign-In** | Login aman menggunakan akun Google via Firebase Auth |
| 🐱 **Manajemen Kucing** | Tambah, lihat, dan kelola data kucing peliharaan |
| 🍽️ **Jadwal Makan** | Catat dan pantau jadwal makan harian kucing |
| 💉 **Rekam Medis** | Simpan riwayat vaksin, obat cacing, dan pemeriksaan |
| 🗺️ **Lapor Kucing Liar** | Laporkan kucing liar lengkap dengan foto & lokasi GPS |
| 🔔 **Notifikasi Harian** | Pengingat otomatis di latar belakang via WorkManager |
| 💡 **Fakta Kucing** | Fakta unik kucing baru setiap hari dari REST API |
| 🌙 **Dark Mode** | Dukungan tema terang & gelap |

---

## 🛠️ Teknologi yang Digunakan

```
📱 Frontend
   └── Flutter 3.x + Dart 3.x
   └── Riverpod (State Management)
   └── GoRouter (Navigasi)
   └── Google Fonts

💾 Penyimpanan Lokal
   └── SharedPreferences (Preferensi pengguna & auth lokal)
   └── SQLite / sqflite (Data kucing, feeding, health records)

☁️ Backend & Cloud
   └── Firebase Authentication (Google Sign-In)
   └── Cloud Firestore (Laporan kucing liar komunitas)

📡 Jaringan & API
   └── HTTP (REST API untuk Cat Fact)
   └── WorkManager (Background task harian)

📍 Perangkat Keras
   └── Geolocator (GPS & Lokasi)
   └── flutter_map + OpenStreetMap (Peta interaktif)
   └── Image Picker (Kamera & Galeri)

🔔 Notifikasi
   └── flutter_local_notifications
```

---

## 🚀 Tahapan Pengembangan

Proyek ini dikembangkan secara bertahap (*incremental development*) sesuai materi perkuliahan. Lihat masing-masing branch untuk detail setiap tahapan:

| Branch | Materi | Fitur yang Ditambahkan |
|--------|--------|------------------------|
| [`tahap-1`](https://github.com/muzafin/nekopaws/tree/tahap-1) | Activity & Intent · UI/UX | Navigasi antar halaman, desain UI lengkap, data statis |
| [`tahap-2`](https://github.com/muzafin/nekopaws/tree/tahap-2) | SharedPreferences · SQLite · WorkManager | Login lokal, simpan data kucing offline, notifikasi latar belakang |
| [`tahap-3`](https://github.com/muzafin/nekopaws/tree/tahap-3) | REST API | Integrasi Cat Fact API, pengambilan data dari internet |
| [`main`](https://github.com/muzafin/nekopaws/tree/main) | Firebase · GPS · Maps | Versi lengkap: Google Sign-In, Firestore, peta, kamera |

---

## 🏗️ Arsitektur Proyek

```
lib/
├── core/
│   ├── database/          # Konfigurasi SQLite (AppDatabase)
│   ├── router/            # Navigasi GoRouter
│   ├── services/          # PrefsService, NotificationService, CatFactService
│   └── theme/             # AppColors, AppTextStyles
├── features/
│   ├── auth/              # Login & Register (Firebase Auth + Google)
│   ├── cats/              # Manajemen Kucing (CRUD SQLite)
│   ├── community/         # Laporan Kucing Liar (Firestore + Maps)
│   ├── adoption/          # Adopsi Kucing
│   ├── dashboard/         # Bottom Navigation Shell
│   ├── onboarding/        # Layar Pengenalan Aplikasi
│   ├── profile/           # Profil Pengguna
│   └── splash/            # Layar Splash
└── shared/
    └── widgets/           # Komponen UI yang dapat digunakan ulang
```

---

## ⚙️ Cara Menjalankan Proyek

### Prasyarat
- Flutter SDK `>=3.3.0`
- Android Studio / VS Code
- Akun Firebase (untuk fitur lengkap)
- Emulator Android atau HP fisik

### Langkah-langkah

```bash
# 1. Clone repository
git clone https://github.com/muzafin/nekopaws.git
cd nekopaws

# 2. Install dependensi
flutter pub get

# 3. (Opsional) Jalankan code generation untuk Riverpod
dart run build_runner build

# 4. Jalankan aplikasi
flutter run
```

> **Catatan Firebase:** Untuk menjalankan fitur Google Sign-In dan Komunitas, pastikan kamu sudah mengonfigurasi `google-services.json` di folder `android/app/` sesuai dengan project Firebase kamu sendiri.

---

## 📸 Screenshot

> *Screenshot akan ditambahkan setelah build APK final.*

---

## 👤 Developer

**Muzafin**
- GitHub: [@muzafin](https://github.com/muzafin)

---

## 📄 Lisensi

Proyek ini dibuat untuk keperluan Tugas Akhir.

---

<div align="center">
  Made with ❤️ and 🐱 for cats everywhere
</div>
