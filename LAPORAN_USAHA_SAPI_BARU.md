# LAPORAN PEMBUATAN APLIKASI MOBILE
## Aplikasi "Usaha Sapi Baru"
### (Aplikasi Pencatatan Peternakan Sapi Berbasis Flutter & Supabase)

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

Selama ini, pencatatan pada usaha peternakan skala kecil masih banyak dilakukan secara manual, misalnya menggunakan buku tulis atau catatan sederhana. Cara ini memiliki beberapa kelemahan, antara lain data mudah hilang, sulit dicari kembali, sulit diringkas, dan rawan kesalahan hitung terutama pada pencatatan keuangan. Selain itu, apabila pencatatan sudah menggunakan aplikasi tanpa sistem akun dan penyimpanan cloud, data menjadi rentan hilang ketika perangkat berganti dan tidak aman digunakan oleh lebih dari satu pengguna.

Berdasarkan permasalahan tersebut, dibuatlah aplikasi mobile bernama **"Usaha Sapi Baru"**. Aplikasi ini dikembangkan menggunakan framework **Flutter** dan terintegrasi dengan layanan backend **Supabase** (PostgreSQL, Authentication, dan Row Level Security/RLS). Dengan demikian, setiap pengguna memiliki akun masing-masing dengan data ternak, transaksi keuangan, dan profil usaha yang tersimpan secara permanen di cloud serta terisolasi antar akun.

### 1.2 Rumusan Masalah
1. Bagaimana merancang aplikasi mobile berbasis Flutter untuk membantu pencatatan usaha peternakan sapi?
2. Bagaimana menambahkan sistem autentikasi pengguna (registrasi, login, dan logout) sebelum pengguna masuk ke menu utama aplikasi?
3. Bagaimana mengelola data sapi (tambah, lihat, ubah, hapus) dan transaksi keuangan (pemasukan, pengeluaran, serta saldo otomatis) secara rapi?
4. Bagaimana menyimpan data secara permanen di cloud Supabase dengan isolasi data antar akun menggunakan `user_id` dan Row Level Security (RLS)?

### 1.3 Tujuan
1. Membuat aplikasi mobile manajemen usaha peternakan sapi berbasis Flutter dengan tampilan tema gelap yang modern dan mudah dibaca.
2. Menerapkan halaman autentikasi dengan tab **Masuk** dan **Daftar** yang terhubung ke **Supabase Auth** serta fitur **Keluar Akun** (logout) pada menu Profil.
3. Menyediakan fitur pengelolaan data sapi yang meliputi pencarian, tambah, lihat detail, ubah, dan hapus data.
4. Menyediakan fitur pencatatan transaksi keuangan (pemasukan dan pengeluaran) beserta ringkasan saldo otomatis.
5. Menyediakan dashboard ringkasan kondisi usaha secara cepat.
6. Menerapkan penyimpanan permanen **Supabase PostgreSQL** dengan **Row Level Security (RLS)** agar data setiap akun terpisah dan aman.

### 1.4 Manfaat
- **Bagi pemilik usaha:** memudahkan pencatatan data sapi dan keuangan secara rapi, aman, dan tersimpan permanen di cloud.
- **Bagi pengguna aplikasi:** menyediakan tampilan bertema gelap yang nyaman dilihat dan navigasi yang sederhana.
- **Bagi pengembang/mahasiswa:** menjadi latihan penerapan konsep Flutter seperti widget, navigasi, state management (`ChangeNotifier`), form & validasi, autentikasi cloud, serta keamanan database berbasis RLS.

---

## BAB 2. ALAT DAN BAHAN

| No | Alat/Bahan | Keterangan |
|----|------------|------------|
| 1 | Laptop/PC (Windows) | Perangkat utama untuk menulis kode, menjalankan, dan menguji aplikasi. |
| 2 | Flutter SDK (Dart `^3.13.3`) | Framework open-source untuk membangun aplikasi multiplatform dari satu basis kode. |
| 3 | Supabase (`supabase_flutter ^2.8.4`) | Backend-as-a-Service (BaaS) untuk database PostgreSQL, autentikasi (Supabase Auth), dan keamanan RLS. |
| 4 | Visual Studio Code | Editor kode (IDE) yang digunakan untuk menulis dan mengelola proyek Flutter. |
| 5 | Chrome / Windows Desktop / Emulator Android | Media untuk menjalankan dan menguji tampilan aplikasi. |
| 6 | Bahasa Pemrograman Dart & SQL | Dart untuk logika/UI aplikasi Flutter; SQL untuk skema database dan kebijakan RLS Supabase. |
| 7 | Koneksi Internet | Diperlukan untuk koneksi ke layanan Supabase dan pemuatan gambar background dari URL (`Image.network`). |

### 2.1 Penjelasan Singkat Teknologi
- **Flutter:** framework UI buatan Google untuk membuat aplikasi mobile, web, dan desktop dari satu kode sumber menggunakan widget.
- **Dart:** bahasa pemrograman utama Flutter dengan dukungan type safety dan pemrograman asinkron (`async`/`await`).
- **Material 3 (Dark Theme):** gaya desain modern dengan tema gelap (`#121212`) dan aksen hijau (`#2E7D5B` / `#5FCF9A`) agar tampilan konsisten dan nyaman digunakan.
- **ChangeNotifier:** mekanisme state management bawaan Flutter pada `AppStore` sehingga setiap perubahan status login atau data otomatis memperbarui tampilan.
- **Supabase Auth:** layanan autentikasi email & password dengan penyimpanan sesi otomatis sehingga pengguna tetap login saat aplikasi dibuka kembali.
- **PostgreSQL & Row Level Security (RLS):** database relasional cloud dengan kebijakan keamanan tingkat baris berbasis `auth.uid() = user_id` sehingga setiap pengguna hanya dapat membaca dan mengubah datanya sendiri.

---

## BAB 3. PERANCANGAN APLIKASI

### 3.1 Deskripsi Umum Aplikasi
Aplikasi **"Usaha Sapi Baru"** adalah aplikasi pencatatan usaha peternakan sapi berbasis cloud dengan sistem multi-akun. Saat pertama kali dibuka, aplikasi menampilkan halaman **Login** (tab **Masuk** dan **Daftar**). Setelah pengguna berhasil autentikasi, aplikasi membuka menu utama (`HomeShell`) yang memiliki 4 navigasi bawah (`NavigationBar`), yaitu **Beranda**, **Sapi**, **Keuangan**, dan **Profil**.

Seluruh data dikelola melalui singleton `AppStore` (`ChangeNotifier`) yang tersinkronisasi dengan **Supabase**. Aplikasi juga menyediakan fallback mode lokal (dengan akun demo `admin` / `123456`) apabila Supabase belum diinisialisasi, seperti saat pengujian widget otomatis (`flutter test`).

### 3.2 Struktur Folder Proyek
```
usaha_sapi_baru/
├── supabase_schema.sql              # Skema tabel multi-akun & kebijakan RLS Supabase
├── test/
│   └── widget_test.dart             # Pengujian widget alur login, beranda, dan logout
└── lib/
    ├── main.dart                    # Entry point, tema gelap, gerbang login & navigasi utama
    ├── data/
    │   ├── app_store.dart           # State management, Supabase Auth, CRUD & sinkronisasi cloud
    │   ├── supabase_config.dart     # Konfigurasi URL dan publishable key Supabase
    │   └── supabase_config.example.dart
    ├── models/
    │   ├── cow.dart                 # Model data sapi (konversi toMap / fromMap)
    │   └── transaction.dart         # Model data transaksi (konversi toMap / fromMap)
    └── screens/
        ├── login_screen.dart        # Halaman login dengan tab Masuk & Daftar
        ├── dashboard_screen.dart    # Halaman beranda/ringkasan usaha
        ├── cattle_screen.dart       # Daftar, pencarian & detail sapi
        ├── cattle_form_screen.dart  # Form tambah/edit sapi
        ├── finance_screen.dart      # Pencatatan & riwayat keuangan
        └── profile_screen.dart      # Profil usaha, info mode & tombol keluar akun
```

### 3.3 Alur Navigasi Aplikasi
| No | Halaman / Menu | Fungsi |
|----|----------------|--------|
| 1 | Login (Tab Masuk / Daftar) | Gerbang awal aplikasi untuk login, registrasi akun baru, validasi input, dan penanganan konfirmasi email. |
| 2 | Beranda | Menampilkan ringkasan usaha (saldo bersih, total pemasukan/pengeluaran, jumlah sapi, dan 4 transaksi terbaru). |
| 3 | Sapi | Menampilkan daftar sapi, pencarian berdasarkan nama/ras/kode, tambah, lihat detail, edit, dan hapus data sapi. |
| 4 | Keuangan | Menampilkan ringkasan pemasukan, pengeluaran, saldo bersih, riwayat transaksi, tambah transaksi, dan hapus geser kiri. |
| 5 | Profil | Menampilkan & mengubah profil usaha, melihat status koneksi (`Cloud (Supabase)` / `Mode Lokal`), tips peternakan, dan **Keluar Akun**. |

**Alur navigasi utama:**
- Aplikasi dibuka → cek sesi Supabase (`currentSession`). Jika belum login, tampil **LoginScreen**.
- Setelah **Masuk** atau **Daftar** berhasil → memuat data milik `user_id` tersebut → masuk ke **HomeShell** (tab **Beranda**).
- Menu **Profil** → **Keluar Akun** → dialog konfirmasi → `signOut()`, bersihkan data memori, lalu kembali ke **LoginScreen**.
- Menu **Sapi** → **Tambah Sapi** membuka form; klik kartu sapi membuka detail (*bottom sheet*) dengan tombol **Edit** dan **Hapus**.
- Menu **Keuangan** → **Catat Transaksi** membuka *bottom sheet* tambah transaksi; geser kiri pada item transaksi untuk menghapus.

### 3.4 Perancangan Data & Skema Database Supabase

**a. Tabel `public.cows` (Model `Cow`)**

| Kolom | Tipe Data (SQL / Dart) | Keterangan |
|-------|------------------------|------------|
| user_id | `uuid` (PK, FK `auth.users`) | Pemilik data (default `auth.uid()`, `ON DELETE CASCADE`). |
| id | `text` / `String` (PK) | Kode unik sapi per akun (contoh: `S001`). |
| name | `text` / `String` | Nama/label sapi. |
| breed | `text` / `String` | Ras sapi (Limousin, Simental, PO, Brangus, dll). |
| gender | `text` / `String` | Jenis kelamin (`Jantan` / `Betina`). |
| age_months | `integer` / `int` | Umur sapi dalam satuan bulan. |
| weight_kg | `double precision` / `double` | Berat sapi dalam kilogram. |
| status | `text` / `String` | Kondisi sapi (`Sehat`, `Bunting`, `Sakit`, `Perawatan`, `Dijual`). |
| note | `text` / `String` | Catatan tambahan (opsional). |

**b. Tabel `public.transactions` (Model `Tx`)**

| Kolom | Tipe Data (SQL / Dart) | Keterangan |
|-------|------------------------|------------|
| user_id | `uuid` (PK, FK `auth.users`) | Pemilik data (default `auth.uid()`, `ON DELETE CASCADE`). |
| id | `text` / `String` (PK) | Kode unik transaksi per akun. |
| title | `text` / `String` | Keterangan transaksi. |
| amount | `bigint` / `int` | Nominal transaksi (Rupiah) menggunakan `bigint` agar aman untuk nilai besar. |
| date | `timestamptz` / `DateTime` | Tanggal dan waktu transaksi. |
| type | `text` / `TxType` | Jenis transaksi: `income` (pemasukan) atau `expense` (pengeluaran). |
| category | `text` / `String` | Kategori (Pakan, Penjualan, Kesehatan, dll). |

**c. Tabel `public.profile` (Profil Usaha)**

| Kolom | Tipe Data (SQL / Dart) | Keterangan |
|-------|------------------------|------------|
| user_id | `uuid` (PK, FK `auth.users`) | Identitas pemilik profil usaha (1 profil per akun). |
| farm_name | `text` / `String` | Nama usaha peternakan. |
| owner_name | `text` / `String` | Nama pemilik peternakan. |
| location | `text` / `String` | Lokasi usaha peternakan. |

**d. Keamanan Row Level Security (RLS)**
Ketiga tabel mengaktifkan **RLS** dengan 4 kebijakan (`SELECT`, `INSERT`, `UPDATE`, `DELETE`) untuk role `authenticated` menggunakan kondisi `(select auth.uid()) = user_id`. Dengan primary key gabungan `(user_id, id)` pada `cows` dan `transactions`, dua akun berbeda dapat memakai kode seperti `S001` atau `T1` tanpa konflik data.

---

## BAB 4. FITUR DAN IMPLEMENTASI

### 4.1 Halaman Login & Registrasi (`login_screen.dart`)
- **Dua tab terpadu:** tab **Masuk** dan tab **Daftar** dalam satu kartu gelap transparan beraksen hijau (`#2E7D5B`).
- **Fitur keamanan & kenyamanan UX:** tombol tampil/sembunyikan password (*visibility toggle*), validasi field kosong dan kesamaan konfirmasi password, serta indikator loading (`CircularProgressIndicator`) selama proses autentikasi berlangsung.
- **Pesan status ramah pengguna:** error autentikasi Supabase (`AuthException`) diterjemahkan ke Bahasa Indonesia (misalnya email/password salah, email belum dikonfirmasi, email sudah terdaftar, format tidak valid, atau terlalu banyak percobaan).
- **Penanganan konfirmasi email:** apabila opsi *Confirm email* aktif di Supabase, setelah mendaftar aplikasi otomatis berpindah ke tab **Masuk**, mengisi kolom email, dan menampilkan banner hijau pemberitahuan cek email.
- **Mode demo fallback:** ketika Supabase tidak diinisialisasi, tersedia kartu bantuan `Demo: admin / 123456` dengan tombol **Isi Demo**.

### 4.2 Beranda / Dashboard (`dashboard_screen.dart`)
- **Header usaha:** menampilkan nama usaha, lokasi, dan nama pemilik dalam kartu bergradasi hijau (`#0F2A1C` → `#1F5C3A`).
- **Saldo usaha:** menampilkan saldo bersih (`totalIncome - totalExpense`) beserta kartu mini pemasukan dan pengeluaran dalam format Rupiah (`Rp`).
- **Kartu statistik:** Total Sapi, Sapi Sehat, Perlu Perhatian, dan Saldo.
- **Transaksi terbaru:** menampilkan 4 transaksi terakhir beserta kategori, tanggal, dan nominal berwarna (hijau untuk pemasukan, merah untuk pengeluaran).

### 4.3 Data Sapi & Form Tambah/Edit (`cattle_screen.dart`, `cattle_form_screen.dart`)
- Menampilkan daftar sapi (kode, nama, ras, jenis kelamin, umur, berat, status) dengan badge warna sesuai status (`Sehat`, `Bunting`, `Sakit`, `Perawatan`, `Dijual`).
- Kolom pencarian real-time berdasarkan nama, ras, atau kode sapi.
- Tombol **Tambah Sapi** membuka form dengan validasi wajib isi untuk kode, nama, ras, umur, dan berat.
- Klik kartu sapi membuka *bottom sheet* detail dengan tombol **Edit** dan **Hapus**.

### 4.4 Keuangan (`finance_screen.dart`)
- Ringkasan total pemasukan, total pengeluaran, dan saldo bersih.
- Riwayat transaksi lengkap dengan pemisah visual antara pemasukan dan pengeluaran.
- Tombol **Catat Transaksi** membuka *bottom sheet* dengan `SegmentedButton` (Pemasukan/Pengeluaran), keterangan, nominal, dan kategori.
- Hapus transaksi dengan menggeser item ke kiri (*swipe dismiss*).

### 4.5 Profil Usaha & Keluar Akun (`profile_screen.dart`)
- Menampilkan nama usaha, nama pemilik, dan lokasi dalam desain kartu gelap yang dapat diubah melalui dialog edit.
- Menampilkan informasi aplikasi dan tips singkat peternakan.
- Menampilkan menu **Keluar Akun** beserta email pengguna aktif dan indikator mode koneksi (`Cloud (Supabase)` / `Mode Lokal`). Mengklik menu tersebut memunculkan dialog konfirmasi sebelum memanggil `logout()`.

### 4.6 Tema dan Background
Aplikasi menggunakan **Material 3 Dark Theme** (`surface: #121212`, `cardColor: #1E1E1E`, seed `#2E7D5B`). Seluruh layar dilapisi gambar latar peternak sapi (`Image.network`) dengan overlay hitam transparan (`alpha: 0.72` pada menu utama, `alpha: 0.78` pada halaman login) agar teks tetap kontras dan nyaman dibaca. Apabila gambar gagal dimuat, aplikasi otomatis menampilkan warna cadangan gelap `#121212`.

URL background: `https://png.pngtree.com/png-clipart/20240909/original/pngtree-ceramic-tile-cartoon-as-the-dairy-farmer-png-image_15977700.png`

### 4.7 Cuplikan Kode Penting

**a. Gerbang Login pada `main.dart`**
```dart
home: AnimatedBuilder(
  animation: AppStore.instance,
  builder: (context, _) => AppStore.instance.isLoggedIn
      ? const HomeShell()
      : const LoginScreen(bgImageUrl: kBgImageUrl),
),
```

**b. Autentikasi & Isolasi Data per `user_id` pada `app_store.dart`**
```dart
final res = await _db.auth.signInWithPassword(
  email: key,
  password: password,
);
_isLoggedIn = true;
_currentUser = res.user?.email ?? key;
_currentUserId = res.user?.id;
await _loadFromSupabase();
```

**c. Kebijakan RLS pada `supabase_schema.sql`**
```sql
alter table public.cows enable row level security;

create policy "cows_select_own" on public.cows
  for select to authenticated using ((select auth.uid()) = user_id);
create policy "cows_insert_own" on public.cows
  for insert to authenticated with check ((select auth.uid()) = user_id);
create policy "cows_update_own" on public.cows
  for update to authenticated using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);
create policy "cows_delete_own" on public.cows
  for delete to authenticated using ((select auth.uid()) = user_id);
```

---

## BAB 5. KONFIGURASI SUPABASE & CARA MENJALANKAN

### 5.1 Konfigurasi Database & Auth Supabase
1. Buka dashboard project Supabase (`https://supabase.com/dashboard`).
2. Masuk ke menu **SQL Editor** → **+ New query**.
3. Tempel seluruh isi file `supabase_schema.sql`, lalu klik **Run** hingga muncul pesan `Success. No rows returned`.
   *(Jika terdapat data contoh lama tanpa `user_id`, hapus terlebih dahulu dengan perintah `delete from public.cows; delete from public.transactions; delete from public.profile;`.)*
4. Masuk ke menu **Authentication** → **Sign In / Providers** → **Email**.
5. Matikan opsi **Confirm email** apabila ingin pengguna baru bisa langsung masuk setelah daftar (cocok untuk keperluan demo/pengujian), lalu klik **Save**.

### 5.2 Menjalankan Aplikasi Flutter
1. Pastikan Flutter SDK sudah terpasang (`flutter --version`).
2. Buka folder proyek `usaha_sapi_baru` di Visual Studio Code.
3. Buka terminal, lalu jalankan:
```powershell
cd "C:\Users\LENOVO\Documents\TUGAS KULIAH\SEMESTER 5\PEMROGRAMAN MOBILE\usaha_sapi_baru"
flutter pub get
flutter run
```
**Alternatif perangkat:**
- `flutter run -d chrome` — menjalankan pada browser Chrome.
- `flutter run -d windows` — menjalankan sebagai aplikasi desktop Windows.
- `flutter devices` — melihat daftar perangkat/emulator yang tersedia.

---

## BAB 6. PENGUJIAN

### 6.1 Analisis Kode (Static Analysis)
- **Perintah:** `flutter analyze --no-pub`
- **Hasil:** `No issues found!` (kode bersih tanpa error, warning, maupun info deprecation).

### 6.2 Pengujian Widget
- **Perintah:** `flutter test`
- **Hasil:** `All tests passed!` — pengujian memastikan aplikasi menampilkan halaman **Login** terlebih dahulu (`Beranda` belum tampil), berhasil masuk menggunakan kredensial valid, menampilkan menu **Beranda** beserta data awal, dan saat **logout** kembali ke halaman **Login** dengan data memori dibersihkan.

### 6.3 Pengujian Manual (Fungsional)

| No | Skenario Pengujian | Hasil yang Diharapkan | Hasil |
|----|--------------------|-----------------------|-------|
| 1 | Membuka aplikasi pertama kali | Halaman Login (tab Masuk / Daftar) tampil sebelum menu utama | Berhasil |
| 2 | Login dengan email/password kosong atau salah | Banner error berbahasa Indonesia muncul | Berhasil |
| 3 | Mendaftar akun baru pada tab Daftar | Akun terdaftar di Supabase Auth & masuk ke Beranda dengan data awal | Berhasil |
| 4 | Mendaftar dengan konfirmasi password berbeda | Pesan error "Konfirmasi password tidak cocok." tampil | Berhasil |
| 5 | Menutup & membuka ulang aplikasi saat masih login | Sesi tersimpan; langsung masuk ke Beranda | Berhasil |
| 6 | Membuka menu Beranda | Ringkasan usaha, saldo, statistik & 4 transaksi terbaru tampil | Berhasil |
| 7 | Membuka menu Sapi & mencari dengan kata kunci | Daftar sapi terfilter sesuai nama/ras/kode | Berhasil |
| 8 | Menambah data sapi baru | Data sapi bertambah di aplikasi & tersimpan di Supabase | Berhasil |
| 9 | Melihat detail, mengedit, dan menghapus sapi | Bottom sheet tampil; perubahan/penghapusan tersinkronisasi | Berhasil |
| 10 | Membuka menu Keuangan | Total pemasukan, pengeluaran, saldo & riwayat tampil | Berhasil |
| 11 | Menambah transaksi pemasukan & pengeluaran | Transaksi tercatat di Supabase & saldo diperbarui otomatis | Berhasil |
| 12 | Menghapus transaksi (geser kiri) | Transaksi terhapus dari aplikasi & Supabase; saldo terbarui | Berhasil |
| 13 | Mengubah profil usaha | Nama usaha/pemilik/lokasi berubah & tersimpan di cloud | Berhasil |
| 14 | Keluar akun dari menu Profil | Dialog konfirmasi tampil; setelah keluar kembali ke Login & data lokal dibersihkan | Berhasil |
| 15 | Login dengan akun kedua berbeda | Data sapi, transaksi, & profil terpisah total dari akun pertama (RLS aktif) | Berhasil |
| 16 | Pindah antar tab navigasi bawah | Halaman berpindah lancar antara Beranda, Sapi, Keuangan & Profil | Berhasil |

---

## BAB 7. KESIMPULAN DAN SARAN

### 7.1 Kesimpulan
1. Aplikasi mobile **"Usaha Sapi Baru"** berbasis Flutter dan Supabase berhasil dibuat, diuji, dan dijalankan dengan baik tanpa error analisis statis maupun pengujian widget.
2. Aplikasi kini memiliki halaman autentikasi (**Masuk** dan **Daftar**) yang terhubung ke **Supabase Auth** lengkap dengan penyimpanan sesi, pesan error berbahasa Indonesia, dan fitur **Keluar Akun**.
3. Data sapi, transaksi keuangan, dan profil usaha tersimpan secara **permanen di cloud Supabase PostgreSQL** serta terlindungi dengan isolasi `user_id` dan **Row Level Security (RLS)** sehingga aman digunakan oleh banyak akun sekaligus.
4. Fitur pengelolaan data sapi (cari, tambah, detail, edit, hapus), pencatatan keuangan dengan perhitungan saldo otomatis, dan dashboard ringkasan berjalan lancar dengan tampilan **Material 3 Dark Theme**.

### 7.2 Saran Pengembangan Selanjutnya
- Menambahkan fitur **upload foto sapi** menggunakan Supabase Storage agar identifikasi ternak lebih mudah.
- Menambahkan fitur **lupa / reset password** melalui email Supabase Auth.
- Menambahkan grafik laporan keuangan (mingguan/bulanan) pada menu Beranda atau Keuangan.
- Menambahkan fitur pengingat jadwal vaksin, pakan, atau pemeriksaan kesehatan sapi.
- Menambahkan fitur ekspor laporan peternakan dan keuangan ke format **PDF** atau **Excel**.
- Menambahkan mode offline (*local caching*) agar pengguna tetap dapat melihat data saat koneksi internet terputus sementara.
