# [MOBILE] Serah terima SewaSkill: Ejenia Mutiara Karimuse

Dokumen ini ditulis agar bisa dibaca manusia dan asisten AI. Fakta di bawah berasal dari pemeriksaan daftar file langsung dan audit read-only pada 25 November 2026. Bagian 8 menandai apa yang diuji ulang dan apa yang hanya dikutip dari audit. Jangan menganggap pasti hal yang ditandai belum diuji.

## 0. Pastikan ini repo MOBILE

Dokumen dan zip ini hanya untuk repo mobile `TUBES_PPB_KELOMPOK-1` (Flutter). Sebelum mengekstrak, cek bahwa root repo punya `pubspec.yaml` dan folder `lib/`. Bila root repo berisi `frontend/` dan `backend/`, itu repo WEB: berhenti dan jangan ekstrak zip ini di sana.

## 1. Ringkasan proyek

SewaSkill versi mobile (Flutter) untuk tugas besar mata kuliah PPB. Aplikasi memakai data dummy di memori: tidak memanggil backend apa pun, tidak ada Midtrans, dan data hilang saat aplikasi ditutup. Peran: pencari, penyedia, admin. Ada 3 akun demo.

Struktur kode di `lib/`: `main.dart`, `app/` (shell, rute, navbar), `core/` (`data/` store, `models/`, `theme/`, `utils/`, `widgets/`), `features/` (admin, auth, beranda, favorit, jasa, katalog, order, profil). State memakai `DemoStore` (singleton `ChangeNotifier`) dengan `ListenableBuilder`, dipecah per fitur: `store_akun`, `store_jasa`, `store_katalog`, `store_pesanan`, `store_sesi`, `store_statistik`, `store_ulasan`. Navigasi memakai `Navigator.push` dan `pop` dengan `PageRouteBuilder` di `app/app_route.dart`.

## 2. Bagianmu: Katalog, favorit, kartu jasa, moderasi jasa

Hanya file ini yang boleh kamu ubah (8 file di zip ini, termasuk dokumen ini):

- `lib/core/data/store_katalog.dart`
- `lib/core/widgets/app_select.dart`
- `lib/core/widgets/choice_pill.dart`
- `lib/core/widgets/talent_card.dart`
- `lib/features/admin/pages/admin_postingan_page.dart`
- `lib/features/favorit/pages/favorit_page.dart`
- `lib/features/katalog/pages/katalog_page.dart`
- `docs/handoff/mobile-3-ejenia.md`

Catatan khusus bagianmu:

- Filter dan menu memakai `app_select.dart` dan `choice_pill.dart` buatan sendiri, bukan widget bawaan Flutter.

## 3. Pembagian semua anggota

Tabel ini memuat semua anggota. Barismu sama dengan bagian 2. Semua baris lain adalah milik orang lain dan tidak boleh kamu ubah.

| Anggota | Bagian (di dalam `lib/`) |
| --- | --- |
| Deva (fondasi) | `main.dart`, `app/*`, `core/theme/*`, `core/utils/validators.dart`, `core/data/demo_store.dart`, `store_sesi.dart`, `core/models/pengguna.dart`, `core/widgets/sewaskill_logo.dart`, `features/auth`, `features/beranda` (kecuali dashboard penyedia), `features/profil/pages/profil_page.dart`, semua folder platform, `pubspec.*`, `assets`, `scripts`, `test` |
| Fadiil | `features/order/*`, `core/models/pesanan.dart`, `core/data/store_pesanan.dart`, `core/widgets/demo_ui.dart` |
| Ejenia | `features/katalog`, `features/favorit`, `core/widgets/talent_card, app_select, choice_pill`, `features/admin/pages/admin_postingan_page.dart`, `core/data/store_katalog.dart` |
| Aditya | `features/jasa/pages/detail_jasa_page.dart`, `features/beranda/widgets/dashboard_penyedia.dart`, `core/models/ulasan, statistik_penyedia`, `core/data/store_ulasan, store_statistik`, admin shell, dashboard, keamanan, pembelian, `core/widgets/danger_button.dart` |
| Abdurrahman | `features/jasa/pages/tambah_jasa_page.dart, jasa_saya_page.dart`, `features/profil/pages/daftar_penyedia_page.dart`, admin akun dan form akun, `core/models/talent, paket_jasa`, `core/data/talent_data, store_jasa, store_akun` |

## 4. Cara menjalankan

1. Tarik repo mobile terbaru, lalu ekstrak zip ini di root repo (menimpa file bagianmu).
2. `flutter pub get`
3. `flutter run`

Akun demo (password `demo123`): `deva@example.com` (pencari), `rizky@example.com` (penyedia), `admin@example.com` (admin).

## 5. Perintah pemeriksaan

| Perintah | Fungsi |
| --- | --- |
| `flutter pub get` | Wajib dijalankan dulu setelah Flutter diperbarui |
| `flutter analyze` | Analisis statis |
| `flutter test` | 4 tes widget di `test/frontend_test.dart` |

## 6. Kontrak yang harus dijaga

Status pesanan (dari catatan proyek, bukan diuji ulang): `menunggu_pembayaran`, `dibayar`, `dikirim`, `menunggu_admin`, `selesai`, `direfund`, `dibatalkan`. Pesanan menambah biaya layanan 5%. Akun baru selalu berperan pencari. Akun diblokir ditolak saat login.

## 7. Aturan kerja

- Ubah hanya file di bagian 2. Perubahan di file orang lain dikabarkan ke pemiliknya.
- Jangan pernah membuat, menyalin, atau menampilkan rahasia (password database, `JWT_SECRET`, `SESSION_SECRET`, kunci Midtrans, `env.json`). File rahasia tidak ada di zip ini dan tidak boleh di-commit.
- Jangan `git push --force`. Commit dan push hanya bila pengguna memintanya.
- Aturan tim dari serah terima sebelumnya: kode sederhana tanpa komentar, warna hanya hitam, putih, dan biru, dan tombol hanya berubah warna saat hover (tidak bergerak).
- Jangan mengarang endpoint, nama file, atau perintah. Bila ragu, baca kodenya. Daftar di dokumen ini sudah dicocokkan dengan kode pada 25 November 2026.

## 8. Fakta terverifikasi dan batasan

| Hal | Status |
| --- | --- |
| Daftar file dan kepemilikan | Diperiksa langsung pada 25 November 2026 (179 file di repo, tanpa `env.json`, `build`, dan keystore) |
| Pemindaian rahasia pada isi file | Bersih pada 25 November 2026 |
| Rubrik MONEV 1 (Modul 8.3): tampilan, navigasi, model, aplikasi berjalan | Terpenuhi menurut audit read-only, belum diuji ulang oleh saya |
| `flutter test` | 4 dari 4 lulus di salinan sementara menurut audit; di repo asli gagal sampai `flutter pub get` dijalankan |
| `flutter analyze` | 0 error di salinan sementara menurut audit, 35 info `deprecated_member_use` |
| Modul 10 sampai 15 (kamera, SQLite, HTTP, chatbot, Firebase, maps) | Tidak ada di kode |
| Image, GridView, CustomScrollView, TabBar, DropdownButton, BottomNavigationBar bawaan | Tidak dipakai |
| APK release | Tidak ada di path lama; build lama dari 7 November tidak sinkron dengan kode |
| Git | Banyak file belum di-commit (termasuk `test/` dan logo) |

## 9. Instruksi untuk asisten AI

1. Baca dokumen ini sampai habis sebelum mengubah apa pun.
2. Ubah hanya file di bagian 2. Bila tugas membutuhkan file milik anggota lain di bagian 3, berhenti dan beri tahu pengguna siapa pemiliknya (lihat bagian 3).
3. Jangan menulis atau menampilkan rahasia. Jangan membuat atau membaca `env.json`.
4. Setelah mengubah kode, jalankan `flutter analyze` dan `flutter test` dan laporkan hasilnya apa adanya.
5. Jangan mengklaim sesuatu sudah berjalan bila tidak dijalankan. Katakan "belum diuji" untuk hal yang belum diuji.
6. Jawab dalam bahasa Indonesia.
