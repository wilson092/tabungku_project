# TabungKu Mobile

Aplikasi Flutter untuk mengelola to-do dan transaksi keuangan pribadi, terhubung ke REST API FastAPI dengan autentikasi token JWT. Data tersimpan di server dan dipisahkan per pengguna.

**Nama:** Wilson Fabian · **NIM:** 20240801098 ·

 **[Laporan singkat dan demo (screenshot)](LAPORAN.md)**

## Daftar Isi

1. [Fitur](#fitur)
2. [Capaian Sub-CPMK](#capaian-sub-cpmk)
3. [Tampilan Aplikasi](#tampilan-aplikasi)
4. [Teknologi dan Struktur](#teknologi-dan-struktur)
5. [Cara Menjalankan](#cara-menjalankan)
6. [Endpoint API](#endpoint-api)
7. [Cara Menguji Skenario Galat](#cara-menguji-skenario-galat)

## Fitur

- Login dengan token JWT dan logout
- Daftar, tambah, dan ubah to-do
- Daftar, tambah, dan ubah transaksi (pemasukan dan pengeluaran)
- Ringkasan saldo, pemasukan, pengeluaran, dan to-do belum selesai di Beranda
- Indikator memuat, pesan galat dengan tombol **Coba lagi**, dan pengalihan ke login saat sesi tidak valid

## Capaian Sub-CPMK

| Sub-CPMK | Bobot | Penerapan |
|---|---|---|
| 1.1 Layout antarmuka | 20 | Widget dasar Flutter, tema terpusat, halaman dapat digulir untuk menyesuaikan ukuran layar |
| 1.2 State dan navigasi | 20 | GetX: controller, binding, named routes, middleware, dan argumen antarhalaman pada form ubah |
| 2.1 Integrasi data | 30 | Daftar, tambah, dan ubah data melalui REST API; tampilan diperbarui setelah data berubah |
| 2.2 Token dan galat | 30 | Token di `flutter_secure_storage`, header `Bearer` otomatis, penanganan galat terpusat |

## Tampilan Aplikasi

| Login | Beranda |
|:---:|:---:|
| <img src="docs/screenshot/login.png" width="220"> | <img src="docs/screenshot/beranda.png" width="220"> |

| Login salah | Tanpa koneksi | Server mati |
|:---:|:---:|:---:|
| <img src="docs/screenshot/galat-login-salah.png" width="220"> | <img src="docs/screenshot/galat-tanpa-koneksi.png" width="220"> | <img src="docs/screenshot/galat-server-mati.png" width="220"> |

Tampilan lengkap ada di [laporan](LAPORAN.md).

## Teknologi dan Struktur

| Bagian | Teknologi |
|---|---|
| Aplikasi | Flutter 3.24.3, GetX, Dio, flutter_secure_storage, connectivity_plus, intl |
| Backend | FastAPI, SQLAlchemy, SQLite, JWT |

```
lib/
├── app/        rute, middleware, tema, binding
├── core/       jaringan, galat, penyimpanan token, widget bersama
├── data/       model dan repository
└── modules/    splash, auth, home, todo, transaction
backend/        REST API FastAPI, seed, dan pengujian
docs/           laporan dan screenshot
```

Alur data: **View → Controller → Repository → API**

## Cara Menjalankan

### Prasyarat

- Flutter SDK dan Android toolchain
- Python 3.10 atau lebih baru
- Emulator Android atau perangkat fisik (minimal Android 6.0 / API 23)

### 1. Backend

```bash
cd backend
python3 -m venv .venv
source .venv/bin/activate        # Windows: .venv\Scripts\activate
pip install -r requirements.txt
cp .env.example .env             # Windows: copy .env.example .env
```

Isi `SECRET_KEY` di `.env` dengan teks acak yang panjang, lalu:

```bash
python seed.py
uvicorn app.main:app --host 0.0.0.0 --port 8000
```

Dokumentasi interaktif API: `http://127.0.0.1:8000/docs`

**Akun uji**

| Username | Password |
|---|---|
| `alya` | `TabungKu123!` |
| `bima` | `TabungKu123!` |

### 2. Aplikasi

Buka terminal baru di folder utama proyek:

```bash
flutter pub get
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8000
```

`10.0.2.2` adalah alamat komputer dilihat dari emulator Android. Untuk perangkat fisik, gunakan IP LAN komputer (misalnya `http://192.168.1.10:8000`) dan sambungkan ke jaringan yang sama.

## Endpoint API

| Metode | Path | Fungsi |
|---|---|---|
| POST | `/auth/login` | Login (form `username`, `password`), menghasilkan `access_token` |
| GET | `/auth/me` | Validasi token dan profil pengguna |
| GET | `/todos` | Daftar to-do |
| POST | `/todos` | Tambah to-do |
| PUT | `/todos/{todo_id}` | Ubah to-do |
| GET | `/transactions` | Daftar transaksi |
| POST | `/transactions` | Tambah transaksi |
| PUT | `/transactions/{transaction_id}` | Ubah transaksi |

Semua endpoint selain login memerlukan header `Authorization: Bearer <token>`.

| Data | Field |
|---|---|
| To-do | `title` (wajib), `description`, `due_date` (`YYYY-MM-DD` atau null), `completed` |
| Transaksi | `title`, `category`, `amount` (rupiah, lebih dari 0), `type` (`pemasukan`/`pengeluaran`), `date` (`YYYY-MM-DD`) |

## Cara Menguji Skenario Galat

| Skenario | Langkah | Hasil yang diharapkan | Hasil uji |
|---|---|---|---|
| Login salah | Masukkan password yang salah | Pesan username atau kata sandi salah, tetap di halaman login | ✅ [Berhasil](docs/screenshot/galat-login-salah.png) |
| Tanpa koneksi | Aktifkan mode pesawat, tarik daftar ke bawah | "Tidak ada koneksi internet." dan tombol Coba lagi | ✅ [Berhasil](docs/screenshot/galat-tanpa-koneksi.png) |
| Server mati | Hentikan `uvicorn` (`Ctrl+C`), tarik daftar ke bawah | Pesan galat server dan tombol Coba lagi | ✅ [Berhasil](docs/screenshot/galat-server-mati.png) |
| Timeout | Tambahkan jeda sementara di backend, lebih dari 18 detik | Pesan server terlalu lama merespons | ✅ Lulus tes otomatis |
| Galat 500 | Picu exception sementara di backend | Pesan server bermasalah | ✅ Lulus tes otomatis |
| Token kedaluwarsa | Set `ACCESS_TOKEN_EXPIRE_MINUTES=1`, restart backend, login, tunggu 2 menit, muat ulang | Kembali ke login dengan pesan sesi berakhir | ✅ Lulus tes otomatis |
| Token tidak valid | Ganti `SECRET_KEY`, restart backend, muat ulang | Kembali ke login dengan pesan sesi berakhir | ✅ Lulus tes otomatis |

Setelah pengujian, kembalikan perubahan sementara pada backend. Hasil pengujian yang sudah dilakukan tercatat di [laporan](LAPORAN.md#hasil-pengujian-manual).

**Berhasil** berarti dicoba di emulator (ada screenshot). **Lulus tes otomatis** berarti logikanya diuji dengan `flutter test` (`test/auth_failure_handling_test.dart` dan tes pemetaan galat), bukan dicoba di emulator.