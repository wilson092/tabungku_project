# Laporan Proyek TabungKu Mobile
Integrasi Aplikasi Flutter dengan REST API Berautentikasi Token

Nama: Wilson Fabian
NIM: 20240801098

## 1. Pendahuluan

TabungKu adalah aplikasi untuk mencatat tugas harian (to-do) dan keuangan pribadi. Kalau data hanya disimpan di ponsel, data tidak bisa dibuka dari perangkat lain. Karena itu, pada proyek ini data disimpan di server dan diakses aplikasi Flutter melalui REST API FastAPI. Setiap pengguna login dengan token JWT dan hanya melihat datanya sendiri.

Tujuan proyek:

| Sub-CPMK | Tujuan | Dibahas di |
|---|---|---|
| 1.1 | Menyusun layout antarmuka dengan widget dasar Flutter | Bagian 2 |
| 1.2 | Mengelola state dan navigasi dengan GetX | Bagian 3 |
| 2.1 | Mengambil dan menampilkan data dari REST API | Bagian 4 |
| 2.2 | Menangani autentikasi token dan galat jaringan | Bagian 5 |

Ruang lingkupnya login, daftar/tambah/ubah to-do, daftar/tambah/ubah transaksi, dan penanganan galat. Dashboard admin dan deploy produksi tidak termasuk.

## 2. Rancangan Layout

### 2.1 Halaman

| Halaman | Isi |
|---|---|
| Splash | Logo dan pemeriksaan sesi |
| Login | Kolom username dan kata sandi, tombol Masuk |
| Beranda | Saldo, pemasukan, pengeluaran, jumlah to-do belum selesai |
| Daftar To-do | Judul, deskripsi, tenggat, tombol ubah, tombol tambah |
| Form To-do | Judul, deskripsi, tenggat, status selesai |
| Daftar Transaksi | Judul, kategori, tanggal, nominal |
| Form Transaksi | Judul, nominal, jenis, kategori, tanggal |

### 2.2 Prinsip yang dipakai

- Widget dasar Flutter seperti Scaffold, AppBar, Column, Row, Card, ListView, dan TextFormField.
- Warna dan gaya tampilan dikumpulkan di `lib/app/theme/app_theme.dart` supaya seragam di semua halaman.
- Tampilan galat memakai satu widget bersama (`ErrorView`), sehingga bentuk pesan dan tombol Coba lagi sama di Beranda dan halaman daftar.
- SafeArea dan halaman yang bisa digulir dipakai agar isi tidak terpotong saat ruang layar mengecil, misalnya ketika keyboard muncul.
- Daftar mendukung tarik untuk memuat ulang, serta punya tampilan memuat, kosong, dan galat.

## 3. Arsitektur State dan Navigasi GetX

### 3.1 Lapisan aplikasi

```mermaid
flowchart LR
    V[View] -->|aksi pengguna| C[GetxController]
    C -->|state lewat Obx| V
    C --> R[Repository]
    R --> A[ApiClient Dio]
    A --> B[FastAPI]
    B --> D[(SQLite)]
```

View hanya menampilkan data dan meneruskan aksi. Logika berada di controller, sedangkan urusan mengambil dan mengirim data ada di repository. Pemisahan ini membuat perubahan pada API tidak perlu mengubah tampilan.

```
lib/
├── app/        routes, theme, bindings, services
├── core/       network, errors, storage, widgets
├── data/       models, repositories
└── modules/    splash, auth, home, todo, transaction
```

### 3.2 Pengelolaan state

- State tiap halaman disimpan di `GetxController` dan diamati dengan `Obx`.
- Controller dipasang lewat `Binding` saat halaman dibuka.
- Data sesi pengguna dikelola terpusat di `SessionService`.
- `TextEditingController` dilepas pada `onClose`.

### 3.3 Navigasi

```mermaid
flowchart TD
    S[Splash] -->|token valid| H[Beranda]
    S -->|tidak ada token| L[Login]
    L -->|login berhasil| H
    H --> TD[Daftar To-do]
    H --> TR[Daftar Transaksi]
    TD --> FT[Form To-do]
    TR --> FR[Form Transaksi]
    H -->|logout| L
```

Semua rute didaftarkan sebagai named route (`GetPage`). Saat mengubah data, item yang dipilih dikirim ke form sebagai `arguments`, lalu form terisi dengan data lama. Beranda, To-do, dan Transaksi dilindungi `AuthMiddleware`.

## 4. Integrasi REST API

| Method | Path | Kegunaan |
|---|---|---|
| POST | `/auth/login` | Login dan menerima token |
| GET | `/auth/me` | Memeriksa token dan mengambil profil |
| GET, POST | `/todos` | Lihat dan tambah to-do |
| PUT | `/todos/{todo_id}` | Ubah to-do |
| GET, POST | `/transactions` | Lihat dan tambah transaksi |
| PUT | `/transactions/{transaction_id}` | Ubah transaksi |

- Data dari server diubah menjadi objek model sebelum ditampilkan.
- Ringkasan Beranda dihitung dari data API (saldo = pemasukan - pengeluaran) dan dimuat ulang setelah kembali dari daftar atau form.
- Form memvalidasi isian, dan tombol simpan dinonaktifkan selama pengiriman agar data tidak tersimpan dua kali.
- Backend memakai SQLite dan SQLAlchemy. Password disimpan dalam bentuk hash, dan data disaring berdasarkan pemilik token.

## 5. Autentikasi Token dan Penanganan Galat

### 5.1 Alur token

```mermaid
sequenceDiagram
    participant U as Pengguna
    participant A as Aplikasi
    participant S as Secure Storage
    participant B as Backend
    U->>A: Username dan kata sandi
    A->>B: POST /auth/login
    B-->>A: Token JWT
    A->>S: Simpan token
    A->>B: Request + Authorization Bearer
    alt Token valid
        B-->>A: Data
    else Token tidak valid atau kedaluwarsa
        B-->>A: 401
        A->>S: Hapus token
        A-->>U: Halaman login, sesi berakhir
    end
```

- Token disimpan dengan `flutter_secure_storage`.
- `AuthInterceptor` menambahkan header Bearer ke setiap request terproteksi.
- Saat aplikasi dibuka, Splash memeriksa waktu kedaluwarsa token lalu memastikannya lewat `/auth/me`.
- Jika server membalas 401, `SessionService` menghapus sesi dan mengarahkan ke login. Beberapa 401 yang datang bersamaan hanya menghasilkan satu pengalihan.

### 5.2 Penanganan galat

Pemetaan galat dikumpulkan di `lib/core/errors/error_mapper.dart`.

| Kondisi | Yang dilihat pengguna |
|---|---|
| Tidak ada koneksi | "Tidak ada koneksi internet." dan Coba lagi |
| Server tidak terjangkau | "Server tidak dapat dihubungi." dan Coba lagi |
| Timeout (hubung/kirim 12 detik, terima 18 detik) | "Server terlalu lama merespons." |
| Error 500 ke atas | "Server sedang bermasalah." |
| Login salah | Pesan username atau kata sandi salah |
| Token tidak valid atau kedaluwarsa | Kembali ke login |
| Data ditolak server (400/422), akses ditolak (403), tidak ditemukan (404) | Pesan sesuai jenis galat |

Indikator memuat selalu dimatikan lewat blok `finally`, sehingga tidak berputar terus saat request gagal.

## 6. Demo Aplikasi

### 6.1 Login dan Beranda

| Login | Login salah | Beranda |
|:---:|:---:|:---:|
| <img src="docs/screenshot/login.png" alt="Login" width="200"> | <img src="docs/screenshot/galat-login-salah.png" alt="Login salah" width="200"> | <img src="docs/screenshot/beranda.png" alt="Beranda" width="200"> |

### 6.2 To-do

| Daftar To-do | Tambah To-do |
|:---:|:---:|
| <img src="docs/screenshot/to-do.png" alt="Daftar To-do" width="200"> | <img src="docs/screenshot/tambah-to-do.png" alt="Tambah To-do" width="200"> |

### 6.3 Transaksi

| Daftar transaksi | Tambah transaksi | Ubah transaksi |
|:---:|:---:|:---:|
| <img src="docs/screenshot/daftar-transaksi.png" alt="Daftar transaksi" width="200"> | <img src="docs/screenshot/tambah-transaksi.png" alt="Tambah transaksi" width="200"> | <img src="docs/screenshot/ubah-transaksi.png" alt="Ubah transaksi" width="200"> |

### 6.4 Penanganan galat

| Tanpa koneksi | Server mati |
|:---:|:---:|
| <img src="docs/screenshot/galat-tanpa-koneksi.png" alt="Tanpa koneksi" width="200"> | <img src="docs/screenshot/galat-server-mati.png" alt="Server mati" width="200"> |

## 7. Hasil Pengujian

### 7.1 Pengujian manual di emulator (Pixel 7, API 33)

| No | Skenario | Hasil yang diharapkan | Hasil |
|---|---|---|---|
| 1 | Login | Masuk ke Beranda | Berhasil |
| 2 | Login dengan kata sandi salah | Muncul pesan, tetap di login | Berhasil |
| 3 | Menampilkan daftar to-do dan transaksi | Data dari server tampil | Berhasil |
| 4 | Menambah to-do | Data baru tersimpan dan tampil | Berhasil |
| 5 | Menambah transaksi | Data baru tersimpan dan tampil | Berhasil |
| 6 | Membuka form ubah transaksi | Form terisi data lama | Berhasil |
| 7 | Tanpa koneksi (mode pesawat) | Pesan dan tombol Coba lagi | Berhasil |
| 8 | Server dimatikan | Pesan dan tombol Coba lagi | Berhasil |
| 9 | Mengubah to-do | Perubahan tersimpan dan langsung tampil | Berhasil |
| 10 | Mengubah transaksi | Perubahan tampil dan saldo ikut diperbarui | Berhasil |

### 7.2 Pengujian otomatis

| Pengujian | Cakupan | Hasil |
|---|---|---|
| `flutter test` | Model, pemetaan galat termasuk timeout dan 500, penyimpanan token, token kedaluwarsa, penanganan 401 | 11 tes lulus |
| `pytest` (backend) | Login, token kedaluwarsa dan tidak valid, tambah/ubah data, validasi, pemisahan data antarpengguna | 9 tes lulus |

## 8. Kendala dan Penyelesaian

| Kendala | Penyebab | Penyelesaian |
|---|---|---|
| Build Android gagal | `connectivity_plus` 7.3.1 tidak cocok dengan Flutter 3.24.3 | Memakai versi 6.1.5 |
| Splash memuat terus | Nilai awal penanda pemeriksaan sesi salah, sehingga pemeriksaan tidak pernah jalan | Nilai awal diperbaiki |
| Pesan offline tidak muncul di daftar | Pesan hanya tampil saat daftar kosong | Galat ditampilkan walaupun data lama ada |

## 9. Kesimpulan

Aplikasi TabungKu sudah terhubung dengan REST API FastAPI. Pengguna dapat login, melihat, dan menambah to-do serta transaksi, dengan fitur ubah data melalui form yang sama. State dan navigasi dikelola dengan GetX, token disimpan secara aman, dan kondisi galat diberi pesan yang jelas. Pengembangan berikutnya bisa berupa hapus data, pencarian, dan deploy backend.