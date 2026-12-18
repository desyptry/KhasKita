## 2026-12-18 | T06 - LocationService GPS

* Prompt Asli:
  "Baca doc/ARCHITECTURE.md bagian 6 dan 9, lalu AGENTS.md. Kerjakan T06 di doc/TASKS.md: ganti seluruh isi lib/services/location_service.dart dari dummy 'Buleleng' menjadi implementasi geolocator + geocoding sesuai kontrak LocationService.getCurrentRegency(). Validasi hasilnya harus salah satu AppConstants.regencies, lempar AppException jika GPS mati/izin ditolak/timeout/di luar daftar. Hanya ubah file location_service.dart dan catat ke doc/ai-log/2415051089.md."
* Tindakan Agen:
  Mengubah `lib/services/location_service.dart` (geolocator + geocoding), normalisasi nama kabupaten (Kabupaten/Kota/Regency/City), validasi ke `AppConstants.regencies`, lempar `AppException` untuk GPS mati, izin ditolak, timeout, dan lokasi di luar daftar. Menambah `geolocator` dan `geocoding` di `pubspec.yaml`.
* Verifikasi Mahasiswa:
  Alur dipahami: getCurrentRegency() → cek layanan/izin → getCurrentPosition → placemarkFromCoordinates → cocokkan AppConstants.regencies → AppException bila gagal. Di Chrome: geocoding tidak didukung, error muncul tanpa crash. GPS asli di emulator belum diuji.

## 2026-12-18 | T05 - Beranda: rekomendasi dan promo

* Prompt Asli:
  Lengkapi `HomeProvider` dan `HomeScreen` sesuai kontrak arsitektur: muat lokasi, rekomendasi UMKM, promo, state loading/error/empty, detail UMKM, dan pilihan kabupaten manual saat GPS gagal.
* Tindakan Agen: 
  Melengkapi pemuatan data dan pergantian kabupaten di provider; menampilkan rekomendasi, promo, status, dan dropdown lokasi di Beranda. File: `lib/providers/home_provider.dart`, `lib/screens/home/home_screen.dart`.
* Verifikasi Mahasiswa:
  Diuji di Chrome (USE_DUMMY=true): GPS gagal → ErrorView + dropdown kabupaten manual. Pilih Buleleng → Rekomendasi "Pie Susu Buleleng" + Promo "Pie Susu Original" tampil. Pilih Denpasar/Bangli → EmptyView. Tap kartu → Detail. GPS asli di emulator belum diuji.

* Verifikasi Mahasiswa (emulator):
  Cold boot emulator, set lokasi Buleleng (-8.122, 115.088), izin lokasi Allow → Beranda menampilkan rekomendasi "Pie Susu Buleleng" dan promo "Pie Susu Original". GPS asli terbaca otomatis, tidak stuck loading.

  
