## 2026-12-18 | T00 - Fondasi Proyek Flutter
* Prompt Asli: baca file doc/AGENTS.md sebagai aturanmu, lalu PRD.md sebagai konteks project. ARCHITECHTURE.md sebagai landaan arsitektur. Sekarang kerjakan T00. Btw ini di WSL. Cari flutter di "~/development/flutter/bin:". Laporkan hasilnya dan beritahu hasil flutter test dan analyzenya.
* Tindakan Agen: Menyiapkan fondasi T00: konfigurasi `pubspec.yaml`, `.gitignore`, `android/gradle.properties`, `AndroidManifest.xml`; membuat `core/`, `models/`, 5 kontrak repository + `fake/` + `LocationService`, 9 provider, `widgets/`, `screens/` (login, shell, placeholder), `lib/main.dart`.
* Verifikasi Mahasiswa: [diisi mahasiswa setelah cek di HP & paham kodenya]

## 2026-12-18 | T01 - Schema Supabase, RLS, Trigger Profil, Bucket Foto
* Prompt Asli: buatkan t001 nya
* Tindakan Agen: Menyusun SQL T01 di SQL Editor Supabase: 5 tabel (`profiles`, `umkm`, `products`, `reviews`, `favorites`) dengan `on delete cascade` dan check constraint; mengaktifkan RLS + policy select/insert/update/delete sesuai ARCHITECTURE.md §11; membuat trigger `handle_new_user` dari metadata `name` dan `role`; membuat bucket `product-images` (public read, upload authenticated); mematikan Confirm email; menambahkan `grant` tabel ke role `authenticated` untuk mengatasi `permission denied for table profiles`; menyimpan schema ke `docs/supabase/schema.sql`.
* Verifikasi Mahasiswa: [diisi mahasiswa setelah cek di HP & paham kodenya]

## 2026-12-19 | T02 - Cek Sesi (AuthGate), Logout, dan Perbaikan Routing
* Prompt Asli: saya suruh agent, tapi belum diimplementsikan. minta tolong bantunnya
* Tindakan Agen: Menambahkan `AuthGate` (`lib/screens/auth/auth_gate.dart`) untuk `checkSession()` dan routing awal sesuai peran; memakai `home: AuthGate()` di `main.dart` dan menghapus `case '/'` (Login dobel); melengkapi `AuthProvider.checkSession()` dan `logout()` (set `user = null`); memastikan `getCurrentUser()` pakai `.maybeSingle()` dan `logout()` memanggil `signOut()` di `SupabaseAuthRepository`; `FakeAuthRepository` mengosongkan `_currentUser` saat logout. Menambahkan `LogoutFab` (`lib/widgets/logout_fab.dart`) dengan dialog konfirmasi dan navigasi ke Login.
* Verifikasi Mahasiswa: [diisi mahasiswa setelah cek di HP & paham kodenya]


## 2026-12-19 | T03-T04 - Supabase Repository (UMKM, Product, Review, Favorite)
* Prompt Asli: bisakah kamu membuatkan repository supabase untuk masing" ini? berdasarkan abstract class repo nya
* Tindakan Agen: Membuat `SupabaseUmkmRepository`, `SupabaseProductRepository`, `SupabaseReviewRepository`, `SupabaseFavoriteRepository` di `lib/repositories/supabase/` sesuai kontrak §6 (join `products`/`reviews`/`profiles`, mapping snake_case→camelCase, `avgRating`/`reviewCount` dihitung dari relasi, `uploadProductImage` ke bucket `product-images`, error diterjemahkan ke `AppException` Bahasa Indonesia); mengganti cabang `else` di `main.dart` dari `Fake*` ke `Supabase*`. Menambahkan `grant` + policy `favorites_update_own` untuk `upsert` favorite.
* Verifikasi Mahasiswa: [diisi mahasiswa setelah cek di HP & paham kodenya]
