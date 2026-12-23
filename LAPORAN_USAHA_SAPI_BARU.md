# LAPORAN PEMBUATAN APLIKASI MOBILE
## Aplikasi "Usaha Sapi Baru"
### (Aplikasi Pencatatan Peternakan Sapi Berbasis Flutter)

**Universitas Muhammadiyah Magelang**  
**Program Studi S1 Teknik Informatika**

| | |
|---|---|
| **Nama** | Galih Hadyan Aryasatya |
| **NIM** | 24.0504.0033 |
| **Mata Kuliah** | Pemrograman Mobile |
| **Tahun** | 2026 |

---

## BAB 1. PENDAHULUAN

### 1.1 Latar Belakang
Peternakan sapi merupakan salah satu usaha yang memiliki potensi ekonomi yang baik. Dalam menjalankan usaha tersebut, pemilik peternakan perlu mencatat berbagai data penting secara rutin, seperti jumlah sapi yang dimiliki, kondisi kesehatan sapi, berat badan, umur, serta catatan pemasukan dan pengeluaran usaha.

Selama ini, pencatatan pada usaha peternakan skala kecil masih banyak dilakukan secara manual, misalnya menggunakan buku tulis atau catatan sederhana. Cara ini memiliki beberapa kelemahan, antara lain data mudah hilang, sulit dicari kembali, sulit diringkas, dan rawan kesalahan hitung terutama pada pencatatan keuangan. Akibatnya, pemilik usaha kesulitan memantau perkembangan ternak dan kondisi keuangan usaha secara cepat dan akurat.

Berdasarkan permasalahan tersebut, dibuatlah aplikasi mobile sederhana bernama **"Usaha Sapi Baru"**. Aplikasi ini dikembangkan menggunakan framework Flutter sehingga dapat dijalankan pada berbagai platform. Aplikasi ini dirancang untuk membantu pemilik peternakan mencatat data sapi dan transaksi keuangan secara lebih rapi, praktis, dan mudah dipahami.

### 1.2 Rumusan Masalah
1. Bagaimana merancang aplikasi mobile sederhana untuk membantu pencatatan usaha peternakan sapi?
2. Bagaimana mengelola data sapi (tambah, lihat, ubah, hapus) dalam satu aplikasi?
3. Bagaimana mencatat transaksi keuangan dan menampilkan ringkasan saldo usaha secara otomatis?

### 1.3 Tujuan
1. Membuat aplikasi mobile sederhana untuk manajemen usaha peternakan sapi.
2. Menyediakan fitur pengelolaan data sapi yang meliputi tambah, lihat detail, ubah, dan hapus data.
3. Menyediakan fitur pencatatan transaksi keuangan (pemasukan dan pengeluaran) beserta ringkasan saldo.
4. Menyediakan tampilan dashboard yang menampilkan ringkasan kondisi usaha secara cepat.
5. Menyediakan halaman profil usaha yang dapat diubah sesuai data pemilik.

### 1.4 Manfaat
- **Bagi pemilik usaha:** memudahkan pencatatan data sapi dan keuangan sehingga pemantauan usaha lebih praktis.
- **Bagi pengguna aplikasi:** menyediakan tampilan yang sederhana sehingga mudah dipahami dan mudah digunakan.
- **Bagi pengembang/mahasiswa:** menjadi latihan penerapan konsep Flutter seperti widget, navigasi, state management sederhana, dan pembuatan form.

---

## BAB 2. ALAT DAN BAHAN

| No | Alat/Bahan | Keterangan |
|----|------------|------------|
| 1 | Laptop/PC (Windows) | Perangkat utama untuk menulis kode, menjalankan, dan menguji aplikasi. |
| 2 | Flutter SDK (Dart ^3.10.3) | Framework open-source untuk membangun aplikasi multiplatform dengan satu basis kode. |
| 3 | Visual Studio Code | Editor kode (IDE) yang digunakan untuk menulis dan mengelola proyek Flutter. |
| 4 | Chrome / Windows Desktop / Emulator Android | Media untuk menjalankan dan menguji tampilan aplikasi. |
| 5 | Bahasa Pemrograman Dart | Bahasa pemrograman yang digunakan oleh Flutter. |
| 6 | Koneksi Internet | Diperlukan saat menjalankan aplikasi karena background gambar dimuat dari URL (Image.network). |

### 2.1 Penjelasan Singkat Teknologi
- **Flutter:** framework UI buatan Google untuk membuat aplikasi mobile, web, dan desktop dari satu kode sumber. Flutter menggunakan widget sebagai komponen utama tampilan.
- **Dart:** bahasa pemrograman yang digunakan Flutter. Sintaksnya mudah dipahami dan mendukung pembuatan aplikasi secara terstruktur.
- **Material 3:** gaya desain (design system) dari Google yang digunakan pada aplikasi ini agar tampilan modern, konsisten, dan mudah digunakan.
- **ChangeNotifier:** mekanisme sederhana bawaan Flutter untuk mengelola state/data. Ketika data berubah, tampilan yang terkait akan diperbarui secara otomatis.

---

## BAB 3. PERANCANGAN APLIKASI

### 3.1 Deskripsi Umum Aplikasi
Aplikasi "Usaha Sapi Baru" adalah aplikasi pencatatan sederhana untuk usaha peternakan sapi. Aplikasi ini memiliki 4 menu utama yang dapat diakses melalui navigasi bawah (NavigationBar), yaitu Beranda, Sapi, Keuangan, dan Profil. Seluruh data disimpan sementara di memori aplikasi (in-memory) menggunakan pola singleton `AppStore`.

### 3.2 Struktur Folder Proyek
```
usaha_sapi_baru/
└── lib/
    ├── main.dart                    # Entry point, tema, navigasi utama, background
    ├── data/
    │   └── app_store.dart           # Penyimpanan data in-memory (state)
    ├── models/
    │   ├── cow.dart                 # Model data sapi
    │   └── transaction.dart         # Model data transaksi
    └── screens/
        ├── dashboard_screen.dart    # Halaman beranda/ringkasan
        ├── cattle_screen.dart       # Daftar & detail sapi
        ├── cattle_form_screen.dart  # Form tambah/edit sapi
        ├── finance_screen.dart      # Pencatatan keuangan
        └── profile_screen.dart      # Profil usaha
```

**Keterangan:**
- **main.dart:** titik awal aplikasi, mengatur tema warna, judul aplikasi, dan navigasi bawah.
- **data/app_store.dart:** menyimpan data sapi, transaksi, dan profil usaha; berisi fungsi hitung saldo dan format Rupiah.
- **models/:** berisi cetakan (class) data sapi dan data transaksi agar struktur data konsisten.
- **screens/:** berisi tampilan tiap halaman yang dilihat pengguna.

### 3.3 Alur Navigasi Aplikasi
| No | Menu | Fungsi |
|----|------|--------|
| 1 | Beranda | Menampilkan ringkasan usaha (saldo, jumlah sapi, transaksi terbaru). |
| 2 | Sapi | Menampilkan daftar sapi, pencarian, tambah/edit/hapus data sapi. |
| 3 | Keuangan | Menampilkan ringkasan keuangan dan riwayat transaksi. |
| 4 | Profil | Menampilkan dan mengubah data profil usaha. |

**Alur tambahan:**
- Menu Sapi > tombol **Tambah Sapi** membuka form tambah sapi.
- Menu Sapi > klik data sapi membuka detail (bottom sheet), lalu bisa **Edit** atau **Hapus**.
- Menu Keuangan > tombol **Catat Transaksi** membuka form transaksi.

### 3.4 Perancangan Data

**a. Model Sapi (`Cow`)**

| Field | Tipe Data | Keterangan |
|-------|-----------|------------|
| id | String | Kode unik sapi (contoh: S001). |
| name | String | Nama/label sapi. |
| breed | String | Ras sapi (Limousin, Simental, PO, dll). |
| gender | String | Jenis kelamin (Jantan/Betina). |
| ageMonths | int | Umur sapi dalam satuan bulan. |
| weightKg | double | Berat sapi dalam kilogram. |
| status | String | Kondisi sapi (Sehat, Bunting, Sakit, Perawatan, Dijual). |
| note | String | Catatan tambahan (opsional). |

**b. Model Transaksi (`Tx`)**

| Field | Tipe Data | Keterangan |
|-------|-----------|------------|
| id | String | Kode unik transaksi. |
| title | String | Keterangan transaksi. |
| amount | int | Nominal transaksi (Rupiah). |
| date | DateTime | Tanggal transaksi. |
| type | TxType (enum) | Jenis transaksi: `income` (pemasukan) atau `expense` (pengeluaran). |
| category | String | Kategori (Pakan, Penjualan, Kesehatan, dll). |

---

## BAB 4. FITUR DAN IMPLEMENTASI

### 4.1 Beranda (Dashboard)
- **Header usaha:** menampilkan nama usaha, lokasi, dan nama pemilik dalam kartu bergradasi hijau.
- **Saldo usaha:** menampilkan saldo bersih (total pemasukan - total pengeluaran) dengan format Rupiah.
- **Kartu statistik:** Total Sapi, Sapi Sehat, Sapi Perlu Perhatian, dan Saldo.
- **Transaksi terbaru:** menampilkan 4 transaksi terakhir beserta jenis, kategori, tanggal, dan nominal.
- Nilai pada dashboard dihitung otomatis dari data di `AppStore`.

### 4.2 Data Sapi
- Menampilkan daftar sapi (kode, nama, ras, jenis kelamin, umur, berat, status) dalam bentuk kartu.
- Pencarian sapi berdasarkan nama/ras/kode.
- Tambah data sapi baru melalui form.
- Lihat detail sapi (bottom sheet), lalu dapat **Edit** atau **Hapus**.
- Status sapi: Sehat, Bunting, Sakit, Perawatan, Dijual (dengan warna badge berbeda).

### 4.3 Form Tambah/Edit Sapi
Form digunakan untuk menambah maupun mengubah data. Field: kode sapi, nama, ras, jenis kelamin, umur (bulan), berat (kg), status, dan catatan. Terdapat validasi wajib isi untuk kode, nama, dan ras.

### 4.4 Keuangan
- Ringkasan: total pemasukan, total pengeluaran, dan saldo bersih.
- Riwayat transaksi (pemasukan/pengeluaran) dengan keterangan, kategori, tanggal, nominal.
- Tambah transaksi melalui form (tipe, keterangan, nominal, kategori).
- Hapus transaksi dengan menggeser item ke kiri (swipe dismiss).
- Saldo dan ringkasan diperbarui otomatis setelah perubahan data.

### 4.5 Profil Usaha
- Menampilkan nama usaha, pemilik, dan lokasi.
- Data profil dapat diubah melalui dialog edit.
- Menampilkan informasi aplikasi dan tips peternakan singkat.

### 4.6 Tampilan dan Background
Seluruh halaman diberi background gambar peternak sapi yang dimuat dari URL menggunakan `Image.network`, dengan lapisan putih transparan (opacity 0.78) agar konten tetap terbaca. Jika gambar gagal dimuat, aplikasi menampilkan warna latar cadangan (fallback).

URL background: `https://png.pngtree.com/png-clipart/20240909/original/pngtree-ceramic-tile-cartoon-as-the-dairy-farmer-png-image_15977700.png`

### 4.7 Cuplikan Kode Penting

**a. Model Data Sapi (`lib/models/cow.dart`)**
```dart
class Cow {
  final String id;
  String name;
  String breed;
  String gender;
  int ageMonths;
  double weightKg;
  String status;
  String note;
}
```

**b. Model Transaksi (`lib/models/transaction.dart`)**
```dart
enum TxType { income, expense }

class Tx {
  final String id;
  final String title;
  final int amount;
  final DateTime date;
  final TxType type;
  final String category;
}
```

**c. Pengelolaan State (`lib/data/app_store.dart`)**
`AppStore` menggunakan pola singleton dan `ChangeNotifier`. Setiap perubahan data memanggil `notifyListeners()` agar tampilan otomatis diperbarui.

```dart
class AppStore extends ChangeNotifier {
  AppStore._();
  static final AppStore instance = AppStore._();

  int get balance => totalIncome - totalExpense;

  void addCow(Cow cow) { cows.insert(0, cow); notifyListeners(); }
  void updateCow(Cow cow) { /* cari index lalu ganti */ notifyListeners(); }
  void deleteCow(String id) { cows.removeWhere((c) => c.id == id); notifyListeners(); }
  void addTx(Tx tx) { txs.insert(0, tx); notifyListeners(); }
  void deleteTx(String id) { txs.removeWhere((t) => t.id == id); notifyListeners(); }
}
```

**d. Navigasi Utama (`lib/main.dart`)**
Menggunakan `MaterialApp` + `Scaffold` dengan `NavigationBar` (Material 3). Background dipasang global dengan `Stack` + `Image.network` + overlay putih transparan.

---

## BAB 5. CARA MENJALANKAN APLIKASI

1. Pastikan Flutter SDK sudah terpasang (`flutter --version`).
2. Buka folder proyek `usaha_sapi_baru` di Visual Studio Code.
3. Buka terminal (Ctrl + `).
4. Jalankan perintah berikut:

```powershell
cd "C:\Users\LENOVO\Documents\TUGAS KULIAH\SEMESTER 5\PEMROGRAMAN MOBILE\usaha_sapi_baru"
flutter pub get
flutter run -d chrome
```

**Alternatif perangkat:**
- `flutter run -d windows` — menjalankan sebagai aplikasi desktop Windows.
- `flutter run` — menjalankan di emulator Android / HP yang terhubung.
- `flutter devices` — melihat daftar perangkat yang tersedia.

**Catatan:** karena background memakai `Image.network`, perangkat perlu koneksi internet saat aplikasi dijalankan.

---

## BAB 6. PENGUJIAN

### 6.1 Analisis Kode (Static Analysis)
- **Perintah:** `flutter analyze`
- **Hasil:** `No issues found!` (kode lolos analisis statis).

### 6.2 Pengujian Widget
- **Perintah:** `flutter test`
- **Hasil:** pengujian dasar berhasil; aplikasi dapat dirender dan menampilkan halaman Beranda beserta nama usaha "Usaha Sapi Baru".

### 6.3 Pengujian Manual (Fungsional)

| No | Skenario Pengujian | Hasil yang Diharapkan | Hasil |
|----|--------------------|-----------------------|-------|
| 1 | Membuka aplikasi | Halaman Beranda tampil dengan ringkasan usaha | Berhasil |
| 2 | Membuka menu Sapi | Daftar data sapi tampil | Berhasil |
| 3 | Mencari sapi dengan kata kunci | Daftar terfilter sesuai kata kunci | Berhasil |
| 4 | Menambah data sapi baru | Data sapi bertambah di daftar | Berhasil |
| 5 | Melihat detail sapi | Bottom sheet detail sapi tampil | Berhasil |
| 6 | Mengedit data sapi | Data sapi berubah sesuai input | Berhasil |
| 7 | Menghapus data sapi | Data sapi terhapus dari daftar | Berhasil |
| 8 | Membuka menu Keuangan | Ringkasan dan riwayat transaksi tampil | Berhasil |
| 9 | Menambah transaksi pemasukan | Transaksi masuk riwayat & saldo bertambah | Berhasil |
| 10 | Menambah transaksi pengeluaran | Transaksi masuk riwayat & saldo berkurang | Berhasil |
| 11 | Menghapus transaksi (geser kiri) | Transaksi terhapus & saldo diperbarui | Berhasil |
| 12 | Mengubah profil usaha | Nama/lokasi/pemilik berubah | Berhasil |
| 13 | Pindah antar tab navigasi | Halaman berpindah sesuai menu | Berhasil |

---

## BAB 7. KESIMPULAN DAN SARAN

### 7.1 Kesimpulan
1. Aplikasi mobile "Usaha Sapi Baru" berbasis Flutter berhasil dibuat dan dapat dijalankan dengan baik.
2. Aplikasi memiliki fitur pengelolaan data sapi (tambah, lihat, ubah, hapus) yang memudahkan pencatatan data ternak.
3. Aplikasi memiliki fitur pencatatan keuangan (pemasukan dan pengeluaran) yang menghitung saldo secara otomatis.
4. Dashboard memberikan ringkasan informasi usaha secara cepat sehingga pemilik dapat memantau kondisi peternakan dengan mudah.
5. Tampilan aplikasi dibuat sederhana dengan navigasi Material 3 sehingga mudah dipahami dan mudah disampaikan kepada pengguna.

Secara umum, aplikasi ini sudah memenuhi tujuan pembuatan, yaitu menjadi alat bantu pencatatan usaha peternakan sapi yang sederhana dan praktis. Namun, data masih bersifat sementara (in-memory) sehingga perlu pengembangan lebih lanjut agar data tersimpan permanen.

### 7.2 Saran Pengembangan Selanjutnya
- Menyimpan data secara permanen menggunakan database lokal seperti SQLite/Hive atau SharedPreferences.
- Menambahkan fitur foto sapi agar identifikasi ternak lebih mudah.
- Menambahkan grafik laporan keuangan (mingguan/bulanan).
- Menambahkan fitur pengingat jadwal vaksin, pakan, atau pemeriksaan kesehatan sapi.
- Menambahkan fitur ekspor laporan ke PDF/Excel.
- Menambahkan sistem login multi-pengguna jika usaha dikelola lebih dari satu orang.
