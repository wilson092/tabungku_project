# Laporan Pengembangan dan Pengujian TabungKu

## Rancangan layout

Aplikasi menyediakan Splash, Login, Beranda, daftar To-do, form tambah/ubah To-do, daftar Transaksi, dan form tambah/ubah Transaksi. Beranda merangkum saldo, pemasukan, pengeluaran, dan To-do belum selesai. Tema dan nilai visual bersama dipusatkan pada `lib/app/theme/app_theme.dart`; halaman memakai widget dasar Flutter, SafeArea, kartu, formulir, indikator memuat, tampilan kosong/galat, serta pull-to-refresh. Form memakai validasi dan menonaktifkan simpan selama request berlangsung. Kesesuaian pada ukuran layar, pembesaran teks, orientasi, dan keyboard belum diuji sistematis.

### Screenshot antarmuka

Gambar berikut merupakan bukti visual yang disediakan di `docs/screenshot/`. Urutan mengikuti login, data, tambah, ubah, kemudian penanganan galat.

#### 1. Login

![Halaman login](screenshot/login.png)

Halaman Masuk menyediakan kolom username/email dan password serta tombol Masuk.

![Kredensial login salah](screenshot/galat-login-salah.png)

Form menampilkan pesan kredensial salah. Screenshot memperlihatkan keyboard terbuka.

#### 2. Data

![Beranda](screenshot/beranda.png)

Ringkasan menampilkan saldo, pemasukan, pengeluaran, dan jumlah To-do belum selesai, serta tautan ke daftar data.

![Daftar To-do](screenshot/to-do.png)

Daftar To-do menampilkan judul, deskripsi/tenggat, serta kontrol untuk membuka perubahan.

![Daftar transaksi](screenshot/daftar-transaksi.png)

Daftar transaksi memperlihatkan pemasukan dan pengeluaran beserta kategori, tanggal, dan nominal.

#### 3. Tambah

![Form tambah To-do](screenshot/tambah-to-do.png)

Form To-do menyediakan judul, deskripsi, tenggat, status selesai, dan tombol simpan.

![Form tambah transaksi](screenshot/tambah-transaksi.png)

Form transaksi menyediakan judul, nominal, jenis, kategori, tanggal, dan tombol simpan.

#### 4. Ubah

![Form ubah transaksi](screenshot/ubah-transaksi.png)

Form ubah transaksi menampilkan data transaksi pada kolom yang dapat diedit.

#### 5. Penanganan galat

![Galat tanpa koneksi](screenshot/galat-tanpa-koneksi.png)

Saat perangkat tanpa koneksi, layar menampilkan pesan dan tombol Coba lagi.

![Server tidak dapat dihubungi](screenshot/galat-server-mati.png)

Saat server tidak dapat dihubungi, layar menampilkan pesan dan tombol Coba lagi.

## Arsitektur state dan navigasi GetX

State halaman dikelola `GetxController`, diamati oleh `Obx`, dan dependensi dipasang melalui `Binding`. Alur data mengikuti View → Controller → Repository → ApiClient. Navigasi menggunakan named route `GetPage`; form edit menerima model melalui arguments. Rute Beranda, To-do, dan Transaksi dilindungi `AuthMiddleware`.

```text
View --aksi / Obx--> GetxController
                         |
                         v
                    Repository
                         |
                         v
                    ApiClient (Dio)
                         |
                         v
                   FastAPI / SQLite

GetMaterialApp -> GetPage + Binding -> AuthMiddleware -> halaman
```

## Alur autentikasi token

Login memperoleh JWT dari `/auth/login` dan menyimpannya melalui secure storage. Splash memeriksa bentuk JWT dan waktu `exp`, lalu memvalidasi token ke `/auth/me`. `AuthInterceptor` menambahkan header Bearer dan menangani 401 pada request terproteksi. `SessionService` menghapus sesi, mengarahkan ke Login, dan menampilkan pesan sesi berakhir. Logout membersihkan state pengguna dan token.

```text
Splash -> baca secure storage -> token ada dan exp valid? -> GET /auth/me
  | tidak / rusak / exp lewat                         | valid
  v                                                   v
Login <--- 401 / sesi berakhir                     Beranda
  ^                                                   |
  | POST /auth/login -> simpan JWT                    | request terlindungi
  +---------------------------------------------------+
                                                      |
                                      401 -> hapus token + user
                                           -> Login + pesan sesi berakhir
```

Implementasi yang diperiksa:

- `lib/modules/splash/controllers/splash_controller.dart:46-50` mengalihkan token yang tidak ada atau JWT/`exp` tidak valid ke Login dan membersihkan token.
- `lib/modules/splash/controllers/splash_controller.dart:55-64` menangani 401 dari pemeriksaan `/auth/me` dengan mengalihkan ke Login dan membersihkan token.
- `lib/core/network/auth_interceptor.dart:46-52` memetakan 401 dan memanggil callback sesi untuk request selain login.
- `lib/app/services/session_service.dart:25-40` mencegah pengalihan bersamaan, menghapus state/token, menjalankan `Get.offAllNamed(Routes.login)`, dan menampilkan “Sesi berakhir, silakan login lagi.”
- `lib/app/routes/app_pages.dart:29-52` memasang middleware pada rute terproteksi; `lib/app/routes/auth_middleware.dart:11-17` mengarahkan pengguna tanpa sesi ke Login.

## Hasil Pengujian Manual

Status **Lulus (bukti screenshot)** hanya diberikan untuk kondisi yang tampak langsung pada screenshot. Bukti screenshot tidak dengan sendirinya membuktikan request berhasil tersimpan di backend, pembaruan setelah submit, maupun perilaku navigasi internal.

| No. | Skenario | Langkah/bukti | Hasil aktual | Status |
|---|---|---|---|---|
| 1 | Tampilan login | `screenshot/login.png` | Form login terlihat dengan kolom username/email dan password serta tombol Masuk. | Lulus (bukti screenshot) |
| 2 | Login salah | `screenshot/galat-login-salah.png` | Pesan “Email/username atau password salah.” terlihat pada form. | Lulus (bukti screenshot) |
| 3 | Daftar To-do | `screenshot/to-do.png` | Daftar berisi beberapa item To-do ditampilkan. | Lulus (bukti screenshot) |
| 4 | Daftar transaksi | `screenshot/daftar-transaksi.png` | Daftar memperlihatkan transaksi pemasukan dan pengeluaran. | Lulus (bukti screenshot) |
| 5 | Form tambah To-do | `screenshot/tambah-to-do.png` | Form tambah To-do terlihat dengan field dan tombol Simpan. | Lulus (bukti screenshot) |
| 6 | Form tambah transaksi | `screenshot/tambah-transaksi.png` | Form tambah transaksi terlihat dengan field dan tombol Simpan. | Lulus (bukti screenshot) |
| 7 | Form ubah transaksi | `screenshot/ubah-transaksi.png` | Form berjudul Ubah Transaksi memperlihatkan data terisi. | Lulus (bukti screenshot) |
| 8 | Tanpa koneksi | `screenshot/galat-tanpa-koneksi.png` | Pesan “Tidak ada koneksi internet.” dan tombol Coba lagi terlihat. | Lulus (bukti screenshot) |
| 9 | Server tidak terjangkau | `screenshot/galat-server-mati.png` | Pesan “Server tidak dapat dihubungi.” dan tombol Coba lagi terlihat. | Lulus (bukti screenshot) |

Skenario lain yang tidak ditampilkan dalam tabel ini tidak memiliki bukti screenshot yang diberikan, sehingga tidak dinyatakan telah diuji manual. Implementasi pengalihan 401/token kedaluwarsa sudah diperiksa dari kode pada berkas dan baris yang tercantum di bagian alur autentikasi, bukan dibuktikan oleh screenshot.

## Validasi kode

`flutter analyze` dijalankan pada sesi dokumentasi ini; hasil aktual dicantumkan pada ringkasan perubahan. Pengujian emulator tidak dijalankan sesuai permintaan.