# AGENTS.md: TabungKu Mobile (Flutter + FastAPI + JWT)

## 0. Peran dan aturan kerja
Kamu mengerjakan proyek kuliah Pertemuan 14 (35% nilai akhir). Target: **Level 4 (100) di keempat rubrik**.

1. Proyek Flutter sudah dibuat dengan `flutter create`. Jangan buat ulang, jangan ganti nama paket.
2. Baca seluruh file ini sebelum menulis kode.
3. Kerjakan per fase (bagian 9). Di akhir tiap fase jalankan `flutter analyze` dan `flutter test`, perbaiki semuanya, commit, lalu laporkan hasilnya.
4. **Jangan mengarang** endpoint, nama field, format respons, atau hasil pengujian. Kalau tidak tahu, periksa backend atau tanya.
5. Jangan menambah fitur di luar ruang lingkup.
6. Buat backend sesederhana mungkin; fokus penilaian ada pada aplikasi Flutter.
7. Teks antarmuka, README, dan laporan dalam Bahasa Indonesia.
8. Setelah tiap fase, jelaskan singkat keputusan teknisnya supaya saya paham dan bisa mempertanggungjawabkannya.

## 1. Kondisi awal: kode lama tidak tersedia
Kode TabungKu Pertemuan 7 dan backend FastAPI Pertemuan 8 sampai 11 **tidak ada**. Bangun keduanya dari nol: aplikasi di folder proyek ini, backend di `backend/`. Di README dan laporan, jangan menyebut kode ini sebagai lanjutan kode lama.

### 1.1 Rancangan aplikasi
Halaman: Splash, Login, Beranda (saldo, total pemasukan, total pengeluaran, jumlah to-do belum selesai), Daftar To-do, Form To-do (tambah/ubah), Daftar Transaksi, Form Transaksi (tambah/ubah).

### 1.2 Backend (FastAPI, sederhana)
- SQLite dengan SQLModel atau SQLAlchemy, password di-hash, token JWT.
- `SECRET_KEY` dan `ACCESS_TOKEN_EXPIRE_MINUTES` dibaca dari `.env` (sediakan `.env.example`).
- Endpoint:
  - `POST /auth/login`, `GET /auth/me`
  - `GET /todos`, `POST /todos`, `PUT /todos/{id}`
  - `GET /transactions`, `POST /transactions`, `PUT /transactions/{id}`
- To-do: judul, deskripsi, tenggat, selesai.
- Transaksi: judul, nominal (bilangan bulat rupiah, lebih dari 0), jenis (pemasukan/pengeluaran), kategori, tanggal.
- Data difilter berdasarkan pengguna dari token. Akses ke data milik orang lain dibalas 404.
- Skrip seed dengan **dua akun uji** dan contoh data.
- `requirements.txt` dan uji `pytest` untuk login, token kedaluwarsa, dan isolasi data.

Setelah backend berjalan, tulis `docs/API_CONTRACT.md` dari `/openapi.json` sebagai acuan aplikasi.

## 2. Ruang lingkup
**Wajib:**
- Login dengan token JWT.
- To-do milik pengguna login: daftar, tambah, ubah.
- Transaksi keuangan milik pengguna login: daftar, tambah, ubah.
- Navigasi antarhalaman dengan GetX.
- Indikator memuat, pesan tanpa koneksi, pesan server gagal, pengalihan ke login saat token tidak valid atau kedaluwarsa.

**Di luar lingkup:** Dashboard Admin dan deploy produksi.

## 3. Teknologi
Tambahkan dengan `flutter pub add` (jangan tulis versi dari ingatan):
`get`, `dio`, `flutter_secure_storage`, `connectivity_plus`, `intl`

Target utama: Android (emulator atau perangkat fisik).

## 4. Struktur folder
```
lib/
  main.dart
  app/
    routes/        app_routes.dart, app_pages.dart, auth_middleware.dart
    theme/         app_theme.dart
    bindings/      initial_binding.dart
  core/
    config.dart            # API_BASE_URL dari --dart-define
    network/               api_client.dart, auth_interceptor.dart
    errors/                app_exception.dart, error_mapper.dart
    storage/               token_storage.dart
    widgets/               loading_view, error_view, empty_view
  data/
    models/                user, todo, transaction
    repositories/          auth, todo, transaction
  modules/
    splash/  auth/  home/  todo/  transaction/
      (masing-masing: binding, controller, views)
test/
docs/
```

Alur ketergantungan: **View → Controller → Repository → ApiClient**. View tidak boleh memanggil API atau berisi logika bisnis.

## 5. Rubrik: kriteria selesai

### 5.1 Integrasi data (Sub-CPMK-2.1, bobot 30)
- [ ] Semua data to-do dan transaksi berasal dari API, tanpa data dummy atau penyimpanan lokal lama.
- [ ] Daftar, tambah, dan ubah berfungsi untuk **keduanya**.
- [ ] Setelah tambah atau ubah, daftar dan ringkasan saldo **langsung diperbarui** tanpa restart.
- [ ] Ada pull-to-refresh, tampilan data kosong, dan validasi form.
- [ ] Tombol simpan nonaktif selama permintaan berjalan (cegah data ganda).
- [ ] Field dan tipe model sesuai `docs/API_CONTRACT.md`.
- [ ] Data akun A tidak terlihat di akun B, termasuk setelah logout lalu login.
- [ ] Tampilan sesuai rancangan di bagian 1.1.

### 5.2 Autentikasi dan galat (Sub-CPMK-2.2, bobot 30)
- [ ] Token disimpan di `flutter_secure_storage`, tidak pernah dicetak ke log.
- [ ] Interceptor mengirim `Authorization: Bearer <token>` pada **setiap** permintaan terproteksi.
- [ ] Splash memeriksa token: tidak ada, rusak, atau `exp` lewat → login.
- [ ] Middleware GetX melindungi semua rute selain splash dan login.
- [ ] Logout menghapus token dan state pengguna.
- [ ] Indikator memuat tampil di setiap pengambilan dan penyimpanan data.
- [ ] Timeout diatur untuk connect, send, dan receive.
- [ ] Tidak ada galat yang membuat aplikasi crash atau loading berputar selamanya (pakai `finally`).

Semua pemetaan galat berada di satu tempat (`error_mapper.dart`):

| Kondisi | Perilaku |
|---|---|
| Perangkat tanpa jaringan | "Tidak ada koneksi internet." + tombol Coba lagi |
| Ada jaringan, server tak terjangkau | "Server tidak dapat dihubungi." + Coba lagi |
| Timeout | "Server terlalu lama merespons." + Coba lagi |
| 5xx | "Server sedang bermasalah." + Coba lagi |
| 401 saat login | "Email/username atau password salah." Tetap di login |
| 401 di halaman lain | Hapus token, `Get.offAllNamed(login)`, "Sesi berakhir, silakan login lagi." |
| 403 | "Anda tidak memiliki akses." |
| 404 | "Data tidak ditemukan." |
| 400 / 422 | Tampilkan pesan validasi; `detail` FastAPI bisa berupa string atau list |
| Respons tak terduga | Pesan umum, tanpa stack trace |

Tambahan:
- Beberapa 401 bersamaan hanya boleh memicu **satu** pengalihan dan satu pesan.
- Gagal simpan tidak boleh menghapus isian form.
- Jangan mengulang POST secara otomatis.

### 5.3 Layout (Sub-CPMK-1.1, bobot 20)
- [ ] Memakai widget dasar Flutter (Scaffold, AppBar, Column, Row, Container, ListView, Card, TextFormField, dan sejenisnya).
- [ ] Warna, tipografi, dan jarak terpusat di `app_theme.dart`; komponen berulang dijadikan widget bersama.
- [ ] Konsisten di semua halaman.
- [ ] **Nol overflow** pada layar 320x568, layar besar, landscape, teks diperbesar 1.3x, dan keyboard terbuka.
- [ ] Gunakan `SafeArea`, `SingleChildScrollView`, `Expanded`/`Flexible`, `TextOverflow.ellipsis`.
- [ ] Uji dengan judul panjang dan nominal besar.

### 5.4 State dan navigasi GetX (Sub-CPMK-1.2, bobot 20)
- [ ] `GetMaterialApp` dengan named routes (`GetPage`) dan `Bindings`.
- [ ] State di `GetxController`, ditampilkan dengan `Obx`; sesi pengguna di satu service terpusat.
- [ ] Tidak memakai `setState` untuk data aplikasi dan tidak memakai `Navigator.push`.
- [ ] Perpindahan **dengan parameter** nyata, mis. `Get.toNamed(Routes.todoForm, arguments: todo)` untuk ubah data.
- [ ] Hasil form memperbarui daftar saat kembali.
- [ ] `TextEditingController` di-dispose pada `onClose`.
- [ ] Tombol back setelah login atau logout tidak kembali ke halaman yang salah.

## 6. Konfigurasi jaringan
- Emulator Android: `http://10.0.2.2:8000` (bukan `localhost`).
- Perangkat fisik: IP LAN komputer; jalankan `uvicorn <modul>:app --host 0.0.0.0 --port 8000`.
- Jalankan: `flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8000`
- Pastikan izin `INTERNET` ada di `android/app/src/main/AndroidManifest.xml`.
- Izinkan HTTP cleartext **hanya untuk debug**.
- Jangan commit `.env`, password, secret key, atau token.

## 7. Pengujian
Otomatis (`test/`):
- Pemetaan galat untuk setiap baris tabel 5.2.
- Parsing model dari contoh respons asli.
- Controller: loading, sukses, gagal, daftar terbarui setelah tambah/ubah (repository palsu).
- Widget: halaman utama pada 320x568 tanpa overflow.

Manual, catat di `docs/PENGUJIAN.md` (No, Skenario, Langkah, Hasil diharapkan, Hasil aktual, Status):

| Skenario | Cara memicu |
|---|---|
| Login benar dan salah | Akun uji |
| Tambah dan ubah to-do serta transaksi | Lewat form |
| Isolasi data | Dua akun berbeda |
| Tanpa koneksi | Mode pesawat |
| Server mati | Hentikan uvicorn |
| Timeout | Jeda sementara di backend (jangan di-commit) |
| Galat 500 | Exception sementara di backend (jangan di-commit) |
| Token kedaluwarsa | Perpendek masa berlaku token, tunggu, lalu muat ulang |
| Token tidak valid | Ganti secret key backend saat aplikasi masih login |

Kolom "Hasil aktual" diisi **hanya dari pengujian yang benar-benar dijalankan**. Yang belum diuji ditulis "Belum diuji".

## 8. Deliverable
- **D1:** kode Flutter yang berjalan di emulator atau perangkat fisik dari hasil clone bersih.
- Folder `backend/` ikut di repositori supaya dosen bisa menjalankannya.
- **D2 `README.md`:** prasyarat, cara menjalankan backend dan aplikasi, daftar endpoint yang dipakai, cara menguji tiap skenario galat.
- **D3 `docs/LAPORAN.md`:** ringkas, berisi rancangan layout, arsitektur state dan navigasi (dengan diagram), alur autentikasi token (dengan diagram), dan hasil pengujian manual.
- **D4 `docs/demo/`:** tangkapan layar atau video. Saya yang merekam; kamu siapkan `docs/SKRIP_DEMO.md` dengan urutan: login → daftar data → tambah → ubah → tanpa koneksi → server mati → token kedaluwarsa → kembali ke login.

Pengumpulan lewat LMS: tautan repositori (D1, D2) dan tautan dokumen atau berkas (D3, D4). Tenggat: Minggu 14 sesuai jadwal resmi dosen.

## 9. Fase kerja
1. **Fase 0:** rencana singkat dan sketsa halaman, lalu tunggu persetujuan saya. Setelah disetujui: backend, seed, `pytest`, dan `docs/API_CONTRACT.md`.
2. **Fase 1:** struktur, tema, rute GetX, layout semua halaman.
3. **Fase 2:** ApiClient, model, repository, login, token, middleware.
4. **Fase 3:** to-do dan transaksi (daftar, tambah, ubah).
5. **Fase 4:** penanganan galat lengkap.
6. **Fase 5:** pengujian otomatis dan manual, perbaikan.
7. **Fase 6:** README, laporan, skrip demo, audit akhir.

## 10. Audit akhir
Periksa ulang tiap checklist di bagian 5 terhadap kode, serta kelengkapan D1 sampai D4 di bagian 8, lalu buat tabel: kriteria, bukti (file atau nomor uji), status (Lulus / Gagal / Belum diuji). Jangan menyatakan selesai selama masih ada yang Gagal atau Belum diuji. Terakhir, ingatkan saya memastikan repositori bisa diakses dosen.
