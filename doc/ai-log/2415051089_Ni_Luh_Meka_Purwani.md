## 2026-12-18 | T06 - LocationService GPS

* Prompt Asli:
  "Baca doc/ARCHITECTURE.md bagian 6 dan 9, lalu AGENTS.md. Kerjakan T06 di doc/TASKS.md: ganti seluruh isi lib/services/location_service.dart dari dummy 'Buleleng' menjadi implementasi geolocator + geocoding sesuai kontrak LocationService.getCurrentRegency(). Validasi hasilnya harus salah satu AppConstants.regencies, lempar AppException jika GPS mati/izin ditolak/timeout/di luar daftar. Hanya ubah file location_service.dart dan catat ke doc/ai-log/2415051089.md."

* Tindakan Agen:
  Mengubah `lib/services/location_service.dart` (geolocator + geocoding), normalisasi nama kabupaten (Kabupaten/Kota/Regency/City), validasi ke `AppConstants.regencies`, lempar `AppException` untuk GPS mati, izin ditolak, timeout, dan lokasi di luar daftar. Menambah `geolocator` dan `geocoding` di `pubspec.yaml`.

* Verifikasi Mahasiswa:

