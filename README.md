# SewaSkill - Platform Freelance Jasa Digital (Mobile App)

> Tugas Besar - Pemrograman Perangkat Bergerak  
> Kelompok 1

---

## Deskripsi Proyek

SewaSkill adalah aplikasi mobile untuk mencari dan memesan jasa freelance digital skala mikro, seperti edit video, desain grafis, bimbingan koding, dan penulisan konten.

Aplikasi ini dikembangkan menggunakan **Flutter** dan **Dart** dengan antarmuka modern berbasis **Material Design 3**, mendukung arsitektur modular multi-platform (Android, iOS, dsb).

---

## Tim Pengembang

| No  | Nama Anggota                  |      GitHub      |
| :-: | :---------------------------- | :--------------: |
|  1  | **Fadhil R.**                 |   `@fadhilr2`    |
|  2  | **I Putu Gede Deva Gundhala** |    `@theepar`    |
|  3  | **Adita R.**                  |   `@aditarhm`    |
|  4  | **Jeni**                      | `@ejeniamutiara` |
|  5  | **Abdurrahman Saleh**         |  `@JustAHermit`  |

---

## Tech Stack

- **Framework:** Flutter (Channel stable)
- **Language:** Dart (SDK ^3.13.2)
- **UI & Design System:** Material Design 3 (`ThemeData` ColorScheme from seed)
- **Networking:** `http: ^1.2.2` terhubung ke REST API [SewaSkill Backend](https://github.com/fadhilr2/TUBES_PENGWEB_KELOMPOK_1)
- **Linter & Code Style:** `flutter_lints: ^6.0.0`
- **Target Platform:** Android & iOS

---

## Koneksi API Backend

Aplikasi terhubung langsung ke REST API SewaSkill dari repository [`TUBES_PENGWEB_KELOMPOK_1`](https://github.com/fadhilr2/TUBES_PENGWEB_KELOMPOK_1) melalui [api_client.dart](lib/core/network/api_client.dart):

- **Default Base URL:** `https://sewaskill-kelompok-1.vercel.app/api/v1`
- **Autentikasi Mobile (Bearer + CSRF awal):** Sebelum login/register, klien mengambil token CSRF (`GET /auth/csrf`) beserta cookie sesi `sewaskill.sid`, lalu mengirim `X-Auth-Mode: bearer` pada `POST /auth/login` atau `POST /auth/register`. Request terautentikasi berikutnya memakai header `Authorization: Bearer <token>`.
- **Override ke Server Lokal (opsional):** Gunakan `--dart-define=API_BASE_URL=...`, misalnya:

```powershell
# Android Emulator ke backend lokal port 3001
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:3001/api/v1

# Chrome with a local backend. Use localhost, because cookies need the same site
flutter run -d chrome --web-port=5173 --dart-define=API_BASE_URL=http://localhost:3001/api/v1
```

### Jalankan aplikasi

Target aplikasi hanya Android, iOS, dan web.

```powershell
flutter run --no-pub
```

Server live menolak login dari origin localhost. Untuk mencoba login di Chrome, pakai backend lokal lewat `API_BASE_URL`. Emulator dan perangkat Android dapat langsung memakai server live.

Jika dependency belum tersedia, jalankan `flutter pub get` terlebih dahulu. Opsi `--no-pub` dapat dipakai setelah dependency berhasil diunduh.

## Halaman dan Fitur

Seluruh fitur sudah tersinkronisasi dengan API backend SewaSkill (PostgreSQL + Prisma). Pembayaran mendukung simulasi saldo serta checkout **Midtrans Sandbox** yang dibuka melalui browser eksternal (`url_launcher`).

| Halaman | Fitur |
|---|---|
| Login/Register | Validasi form, akun baru selalu pencari, tiga pilihan akun demo, autentikasi JWT Bearer |
| Beranda | Sapaan, statistik, rekomendasi kota, rekomendasi sesuai kebutuhan/kategori, jasa terakhir dilihat (`/users/me/recent`). Akun penyedia juga melihat statistik usahanya (`/dashboard/provider`) |
| Katalog | Pencarian nama jasa, talent, dan lokasi; favorit (`/users/me/favorites`), edit/hapus jasa milik penyedia sendiri |
| Detail Jasa | Paket layanan, portfolio, komentar dan bintang, tambah/edit/hapus ulasan milik sendiri (`/services/:id/reviews`, `/reviews/:id`) |
| Tambah/Edit Jasa | Nama jasa, kategori, lokasi profil, deskripsi, link portfolio, serta paket & harga (`POST/PATCH /services`) |
| Order | Data pemesan, brief, pilihan paket/metode (`bca`, `gopay`, `dana`), biaya layanan 5% (`POST /orders`) |
| Pembayaran | Simulasi pembayaran saldo berhasil/gagal (`POST /orders/:id/payment`), checkout Midtrans Sandbox (`POST /payments/orders/:id/checkout`), dan cek status/sync (`POST /payments/orders/:id/sync`) |
| Riwayat Order | Filter status, bayar ulang, batal, kirim hasil kerja, diterima/komplain, sembunyikan riwayat akhir (`/orders/:id/*`) |
| Favorit | Daftar favorit dari API, hapus favorit dengan konfirmasi |
| Profil | Edit nama/lokasi (`PATCH /users/me`), saldo, daftar menjadi penyedia, logout (`POST /auth/logout`), hapus akun |
| Daftar Penyedia | Pencari mengisi keahlian, pengalaman, dan lokasi (`POST /users/me/provider`) untuk mulai menawarkan jasa |
| Manajemen Pembelian | Detail order, approve ke saldo penyedia, reject/refund ke saldo pembeli (`POST /admin/orders/:id/review`) |
| Manajemen Akun | Cari akun, tambah akun baru, edit nama/lokasi, blokir/aktifkan, ubah role, hapus akun (`/admin/users`); akun admin dilindungi |
| Hapus Akun Sendiri | Pencari/penyedia menghapus akunnya dari Profil (`DELETE /users/me` dengan konfirmasi `HAPUS`); ditolak jika masih ada pesanan aktif |

`main.dart` menjalankan `SewaSkillApp` dari `app/app.dart`. `SewaSkillApp` membuka login atau `MainPage` sesuai sesi. `MainPage` memegang navbar dan tab. Beranda merupakan salah satu tab, bukan pengatur seluruh aplikasi.

Akun pencari dan penyedia memiliki lima tab: Beranda, Katalog, Riwayat, Favorit, Profil. Akun admin langsung masuk Panel Admin dengan tab Beranda, Akun, Postingan, dan Profil. Akun admin tidak memiliki beranda pelanggan, katalog, favorit, atau mode akun biasa. Peninjauan pesanan tersedia lewat **Tinjau pesanan** di Beranda admin.

### Akun demo

| Tombol Demo | Email | Password |
|---|---|---|
| Demo Pembeli (`pencari`) | `dinda@example.com` | `demo123` |
| Demo Penjual (`penyedia`) | `rizky@example.com` | `demo123` |
| Demo Admin (`admin`) | `admin@example.com` | `demo123` |

Registrasi selalu membuat akun pencari dengan saldo simulasi awal Rp 500.000. Untuk menjadi penyedia, buka Profil lalu pilih **Daftar menjadi penyedia** dan lengkapi data keahlian.

Gunakan tombol akun demo pada halaman login untuk masuk langsung. Logout lalu masuk dengan role berbeda untuk menguji alur transaksi lintas peran pada database yang sama.

### Alur transaksi lengkap

1. Masuk sebagai pencari. Pilih jasa, isi order, lalu selesaikan pembayaran (saldo atau Midtrans Sandbox).
2. Masuk sebagai penyedia. Buka Riwayat dan pilih **Tandai selesai** dengan catatan/tautan hasil pada pesanan yang dibayar.
3. Masuk kembali sebagai pencari. Pilih **Pekerjaan diterima** atau **Ajukan komplain**.
4. Masuk sebagai admin, lalu pilih **Tinjau pesanan** di Beranda admin.
5. Pilih **Approve** untuk meneruskan harga jasa ke saldo penyedia, atau **Reject / Refund** untuk mengembalikan total pembayaran termasuk biaya layanan ke saldo pembeli.

---

## Cara Menjalankan Proyek

### 1. Prasyarat

- [Flutter SDK](https://docs.flutter.dev/get-started/install) (dengan Dart SDK yang sesuai `pubspec.yaml`, saat ini `^3.13.2`)
- [Android Studio](https://developer.android.com/studio) / VS Code dengan ekstensi Flutter & Dart
- Emulator Android / iOS Simulator atau perangkat fisik dengan fitur *USB Debugging* aktif

### 2. Clone Repository

```bash
git clone https://github.com/theepar/TUBES_PPB_KELOMPOK-1.git
cd TUBES_PPB_KELOMPOK-1
```

### 3. Install Dependensi

Jalankan perintah berikut untuk mengunduh semua paket dependensi:

```bash
flutter pub get
```

### 4. Jalankan Aplikasi

Pastikan emulator atau perangkat target sudah terhubung:

```bash
flutter run
```

### 5. Perintah Lainnya

- Menjalankan analisis kode dan linter:
  ```bash
  flutter analyze
  ```
- Build APK Android (Release):
  ```bash
  flutter build apk --release
  ```

---

## Struktur Folder

Project memakai struktur **by feature** yang sederhana. Setiap fitur menyimpan halamannya sendiri. Model, state sinkronisasi API, network client, dan widget yang dipakai lintas fitur ada di `core`.

```text
lib/
  main.dart                         # Entry point
  app/
    app.dart                        # App, theme, and login gate
    main_page.dart                  # Main tabs and navigation
    app_route.dart                  # Instant page navigation
    widgets/
      navbar.dart
  core/
    network/
      api_client.dart               # HTTP client (CSRF, Bearer JWT, pagination, error handling)
    data/
      demo_store.dart               # Shared ChangeNotifier: API sync, session, state getters
      store_sesi.dart               # Login, register, logout, edit profile
      store_akun.dart               # Provider signup, admin account CRUD, delete own account
      store_jasa.dart               # Save and delete services
      store_katalog.dart            # Favorites, recent views, and admin post moderation
      store_ulasan.dart             # Review create, update, delete
      store_pesanan.dart            # Order, demo payment, Midtrans checkout/sync, delivery, decisions
      store_statistik.dart          # Provider business statistics
      talent_data.dart              # Service list populated from API
    models/
      paket_jasa.dart
      pengguna.dart
      talent.dart
      pesanan.dart
      ulasan.dart
      statistik_penyedia.dart
    utils/
      validators.dart               # Shared email and password validators
    theme/
      app_colors.dart
      app_spacing.dart
    widgets/
      demo_ui.dart                  # Shared dialogs, async action runner, and status badge
      talent_card.dart              # Catalog and favorites card
      choice_pill.dart              # Accessible horizontal filter controls
      app_select.dart               # Custom selection and action menus
      sewaskill_logo.dart
      danger_button.dart
  features/
    auth/pages/
      auth_page.dart
    beranda/
      pages/beranda_page.dart
      widgets/ringkasan_beranda.dart
      widgets/dashboard_penyedia.dart
    katalog/pages/
      katalog_page.dart
    jasa/pages/
      detail_jasa_page.dart
      jasa_saya_page.dart
      tambah_jasa_page.dart
    order/pages/
      order_page.dart
      pembayaran_page.dart
      riwayat_order_page.dart
    order/widgets/
      order_detail_sheet.dart
    favorit/pages/
      favorit_page.dart
    profil/pages/
      profil_page.dart
      daftar_penyedia_page.dart
    admin/pages/
      admin_shell_page.dart
      admin_dashboard_page.dart
      admin_postingan_page.dart
      admin_keamanan_page.dart
      admin_pembelian_page.dart
      admin_akun_page.dart
      admin_form_akun_page.dart
```

- Tambahkan halaman dan widget khusus fitur di dalam `features/<nama-fitur>/`.
- Gunakan `core/widgets/` untuk komponen yang benar-benar dipakai lintas fitur.
- Simpan state bersama di `core/data/demo_store.dart` dan panggil backend melalui `core/network/api_client.dart` agar akun, pesanan, favorit, ulasan, dan saldo tetap sinkron.
- `app/main_page.dart` mengatur tab; halaman fitur tidak memegang navbar utama.

Tidak ada tambahan layer MVVM atau paket state management eksternal (`ChangeNotifier` + `ApiClient`). Tautan portfolio dan checkout Midtrans dibuka melalui browser eksternal menggunakan `url_launcher`.

Jalankan `flutter analyze` untuk memeriksa kode sebelum commit.

### Filter provinsi

Beranda pembeli dan Katalog menggunakan satu filter selama sesi berjalan. Buka pemilih provinsi untuk mendeteksi lokasi perangkat atau memilih wilayah lain. Izin lokasi bersifat opsional. Aplikasi mencocokkan titik dengan batas provinsi secara lokal. Filter tidak memperbarui profil. Saat menyimpan profil atau mendaftar, aplikasi mengirim nama provinsi melalui kolom `location`.

Nama kota lama dipetakan dengan [data kabupaten dan kota](https://github.com/prodhokter/dataset-wilayah-indonesia). Batas wilayah memakai [Indonesia GeoJSON & TopoJSON Maps (38 Provinces)](https://github.com/denyherianto/indonesia-geojson-topojson-maps-with-38-provinces) berlisensi [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). Peta yang disederhanakan dapat meleset di pesisir atau perbatasan. Lisensi lengkap tersedia di `assets/region-licenses.txt`.
