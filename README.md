# Air Quality App

Aplikasi mobile untuk mengecek kualitas udara (Air Quality Index / AQI) berdasarkan nama kota, dibuat dengan **Flutter**. Data diambil secara real-time dari REST API **WAQI (World Air Quality Index)**.

Proyek ini dibuat untuk memenuhi tugas evaluasi mata kuliah **Pemrograman Mobile**

## Identitas

| | |
|---|---|
| **Nama** | Ainun Jariah |
| **NIM** | D121241074 |
| **Mata Kuliah** | Pemrograman Mobile |

## Fitur

- Mencari kualitas udara berdasarkan nama kota (contoh: Jakarta, London, Beijing)
- Menampilkan nilai **US AQI**, kategori (Baik s.d. Berbahaya) dengan warna, dan saran kesehatan
- Menampilkan polutan dominan serta detail polutan: PM2.5, PM10, O₃, NO₂, SO₂, CO
- Menampilkan informasi cuaca: suhu, kelembapan, kecepatan angin, dan tekanan udara
- Tampilan **Loading**, **Success**, dan **Error** (dengan tombol *Coba Lagi*)
- *Pull-to-refresh* untuk memperbarui data
- **Riwayat pencarian** dan **kota terakhir** tersimpan di perangkat
- Mendukung mode terang dan gelap sesuai pengaturan perangkat

## Teknologi

- [Flutter](https://flutter.dev) dan Dart
- Package [`http`](https://pub.dev/packages/http) untuk request REST API
- Package [`shared_preferences`](https://pub.dev/packages/shared_preferences) untuk penyimpanan lokal
- API [WAQI](https://aqicn.org/api/)

## Struktur Folder

```
lib/
├── main.dart                       # Entry point dan tema aplikasi
├── config/
│   └── api_config.dart             # Host dan token API
├── models/
│   ├── air_quality.dart            # Model data + factory fromJson
│   └── air_quality_exception.dart  # Error dengan pesan ramah pengguna
├── services/
│   ├── air_quality_service.dart    # Pemanggil REST API
│   └── storage_service.dart        # SharedPreferences
├── utils/
│   └── aqi_helper.dart             # Kategori AQI, warna, dan saran
├── screens/
│   └── home_screen.dart            # Halaman utama (FutureBuilder)
└── widgets/
    ├── aqi_card.dart
    ├── pollutant_grid.dart
    ├── weather_row.dart
    ├── history_chips.dart
    └── error_view.dart
test/
└── air_quality_test.dart           # Unit test model dan kategori AQI
```

## Cara Menjalankan

### 1. Prasyarat

- [Flutter SDK](https://docs.flutter.dev/get-started/install) terpasang (cek dengan `flutter doctor`)
- Emulator Android, perangkat Android, atau browser Chrome

### 2. Clone dan install dependency

```bash
git clone https://github.com/ainunria/air-quality-app.git
cd air-quality-app
flutter pub get
```

### 3. Dapatkan token API (gratis)

1. Daftar di https://aqicn.org/data-platform/token/
2. Token akan dikirim ke email.

### 4. Jalankan aplikasi

Token diberikan lewat `--dart-define` supaya tidak tersimpan di dalam kode:

```bash
flutter run --dart-define=WAQI_TOKEN=TOKEN_KAMU
```

Untuk menjalankan di Chrome:

```bash
flutter run -d chrome --dart-define=WAQI_TOKEN=TOKEN_KAMU
```

> Tanpa token, aplikasi memakai token `demo` yang hanya mendukung beberapa stasiun, sehingga banyak kota akan menampilkan pesan "tidak ditemukan".

### 5. Menjalankan test

```bash
flutter test
```

## Catatan

- Jika nama kota tidak ditemukan, coba nama dalam bahasa Inggris atau kota besar terdekat.
- Data kualitas udara bersumber dari [World Air Quality Index Project](https://waqi.info).

## Tangkapan Layar
<img width="609" height="928" alt="Screenshot 2026-12-02 102007" src="https://github.com/user-attachments/assets/09d006ee-2feb-4963-98a6-a1748ac6a111" />

