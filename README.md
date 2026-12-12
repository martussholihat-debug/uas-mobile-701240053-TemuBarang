# TemuBarang – Aplikasi Pelaporan Barang Hilang dan Ditemukan

**TemuBarang** merupakan aplikasi berbasis mobile yang dikembangkan menggunakan Flutter untuk membantu pengguna melaporkan dan menemukan barang yang hilang maupun barang yang ditemukan. Aplikasi ini menyediakan pencatatan laporan barang secara digital sehingga informasi dapat dikelola dengan lebih mudah dan terstruktur.

## Identitas Pengembang

- **Nama:** Marttus sholihat
- **NIM:** 701240053
- **Program Studi:** Sistem Informasi
- **Kelas:** 5B
- **Mata Kuliah:** Pemrograman Mobile

## Latar Belakang

Kehilangan barang atau menemukan barang milik orang lain merupakan permasalahan yang sering terjadi. Informasi mengenai barang tersebut terkadang sulit disampaikan dan ditemukan karena belum dikelola dalam satu tempat.

Oleh karena itu, dikembangkan aplikasi TemuBarang sebagai media pelaporan barang hilang dan ditemukan. Aplikasi ini memungkinkan pengguna mencatat informasi barang, melihat detail laporan, serta mencari laporan berdasarkan nama barang.

## Tujuan Aplikasi

1. Mempermudah pengguna dalam membuat laporan barang hilang dan ditemukan.
2. Membantu pengguna mencari informasi barang melalui fitur pencarian dan filter.
3. Menyimpan data laporan secara lokal menggunakan database SQLite.
4. Menyediakan informasi barang secara lebih terstruktur.

## Fitur Utama

- **Tambah Laporan:** Membuat laporan barang hilang atau ditemukan.
- **Edit Laporan:** Mengubah informasi laporan yang sudah tersimpan.
- **Hapus Laporan:** Menghapus laporan dengan konfirmasi terlebih dahulu.
- **Detail Barang:** Melihat informasi lengkap dari suatu laporan.
- **Pencarian:** Mencari laporan berdasarkan nama barang.
- **Filter Laporan:** Memfilter laporan berdasarkan kategori hilang atau ditemukan.
- **Foto Barang:** Menambahkan foto barang dari galeri perangkat.
- **Kontak WhatsApp:** Menghubungi pelapor melalui WhatsApp.
- **Penyimpanan SQLite:** Menyimpan data agar tetap tersedia setelah aplikasi ditutup.
- **Halaman Tentang:** Menampilkan informasi mengenai aplikasi.

## Teknologi yang Digunakan

| Teknologi | Keterangan |
|---|---|
| Flutter | Framework pengembangan aplikasi |
| Dart | Bahasa pemrograman |
| Material 3 | Desain antarmuka |
| SQLite | Database lokal |
| Provider | Pengelolaan state |
| Image Picker | Memilih foto dari galeri |
| URL Launcher | Membuka WhatsApp |

## Struktur Folder Project

```text
lib/
├── models/
│   └── barang.dart
├── providers/
│   └── barang_provider.dart
├── screens/
│   ├── detail_barang_screen.dart
│   ├── tambah_barang_screen.dart
│   └── tentang_screen.dart
├── services/
│   └── database_helper.dart
└── main.dart

assets/
└── images/
    └── logo.png

test/
└── widget_test.dart
```

## Tampilan Aplikasi

Screenshot aplikasi akan ditambahkan pada folder `screenshots/`.

| No. | Tampilan |
|---|---|
| 1 | Halaman Beranda |
| 2 | Halaman Tambah Laporan |
| 3 | Halaman Detail Barang |
| 4 | Halaman Edit Laporan |
| 5 | Halaman Tentang |

## Cara Menjalankan Project

Pastikan Flutter dan Dart sudah terpasang pada perangkat komputer.

1. Clone repository:

```bash
git clone https://github.com/martussholihat-debug/uas-mobile-701240053-TemuBarang.git
```

2. Masuk ke folder project:

```bash
cd uas-mobile-701240053-TemuBarang
```

3. Unduh seluruh dependencies:

```bash
flutter pub get
```

4. Jalankan aplikasi:

```bash
flutter run
```

## Pengujian

Pengujian dilakukan untuk memastikan fitur aplikasi berjalan sesuai fungsinya.

- Pengujian tambah laporan.
- Pengujian edit laporan.
- Pengujian hapus laporan.
- Pengujian pencarian dan filter.
- Pengujian penyimpanan data menggunakan SQLite.
- Pengujian unit menggunakan `flutter test`.
- Pemeriksaan kode menggunakan `flutter analyze`.

Hasil pengujian unit: **All tests passed**.

Hasil pemeriksaan kode: **No issues found**.

## Repository

Source code aplikasi dapat diakses melalui GitHub:

https://github.com/martussholihat-debug/uas-mobile-701240053-TemuBarang

## APK dan Video Demonstrasi

## Download Aplikasi

Aplikasi TemuBarang versi 1.0.0 dapat diunduh melalui GitHub Releases.

**Versi:** 1.0.0  
**Platform:** Android  
**Format:** APK

[Download TemuBarang v1.0.0](https://github.com/martussholihat-debug/uas-mobile-701240053-TemuBarang/releases/download/v1.0.0/TemuBarang_701240053_v1.0.0.apk)

[Halaman GitHub Release](https://github.com/martussholihat-debug/uas-mobile-701240053-TemuBarang/releases/tag/v1.0.0)


- **Video Demonstrasi:** Akan ditambahkan setelah proses perekaman.

---

Dikembangkan sebagai project Ujian Akhir Semester (UAS) mata kuliah Pemrograman Mobile.