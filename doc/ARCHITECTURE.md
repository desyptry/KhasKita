# Arsitektur: KhasKita

## 1. Teknologi

Flutter, Provider, Supabase (Auth, Postgres, Storage), geolocator + geocoding (GPS), `image_picker` (kamera/galeri).

```bash
flutter pub add provider supabase_flutter geolocator geocoding image_picker
```

## 2. Lapisan

```mermaid
flowchart LR
  S[Screen] --> P[Provider]
  P --> R["Repository (kontrak)"]
  R --> F["Fake: data dummy"]
  R --> D["Supabase: data asli"]
```

* Screen hanya memanggil Provider.
* Provider hanya memanggil kontrak repository (dan LocationService).
* Query Supabase hanya ada di `repositories/supabase/`.
* Dummy ada di repository, **bukan di screen**. Pindah ke data asli tidak mengubah screen.

## 3. Folder dan pemilik file

```text
lib/
├── main.dart              A  (semua provider didaftarkan sejak T00)
├── core/                  A  app_routes, app_constants, app_exception
├── models/                A
├── repositories/          A  5 kontrak (abstract class)
│   ├── fake/              A  + dummy_data.dart
│   └── supabase/          A
├── services/              B  location_service.dart
├── providers/             satu file per provider (lihat bagian 8)
├── widgets/
│   ├── state_views.dart   A
│   └── umkm_card.dart     C
└── screens/
    ├── shell/  auth/                 A
    ├── home/  my_review/  profile/   B
    ├── search/  favorite/            C
    ├── detail/  dashboard/           D
    └── product/  review_form/        E
```

Setelah T00, jangan ubah file milik orang lain. Perlu mengubah kontrak, model, atau route? Minta ke A, lalu umumkan di grup.

## 4. Navigasi

* Shell pengguna: Beranda, Pencarian, Review, Profil.
* Shell pemilik: Dashboard, Barang, Profil.
* Shell hanya merender tab aktif (`pages[index]`, bukan `IndexedStack`), sehingga data dimuat ulang saat tab dibuka.

| `AppRoutes` | Argumen | Hasil balik | Dipanggil oleh |
| --- | --- | --- | --- |
| `login`, `register` | - | - | A, B (logout) |
| `userShell`, `ownerShell` | - | - | A |
| `umkmDetail` | `String umkmId` | - | B, C |
| `searchFilter` | `SearchFilter` | `SearchFilter?` | C |
| `favorites` | - | - | C |
| `reviewForm` | `String umkmId` | `true` bila terkirim | D |
| `about` | - | - | B |
| `umkmForm` | `Umkm?` (null = baru) | `true` bila berubah | D |
| `productForm` | `Product?` (null = baru) | `true` bila tersimpan | E |

## 5. Model

| Model | Field |
| --- | --- |
| `AppUser` | `String id, name, email` · `UserRole role` (`user`, `owner`) |
| `Umkm` | `String id, ownerId, name, category, description, address, regency` · `double avgRating` · `int reviewCount` · `List<Product> products` |
| `Product` | `String id, umkmId, umkmName, name` · `int price` · `int? promoPrice` · `String? imageUrl` · `bool isKhas` |
| `Review` | `String id, umkmId, umkmName, userName, comment` · `int rating` · `DateTime createdAt` |
| `SearchFilter` | `String? address, menu` · `double? minRating` · `int? minPrice, maxPrice` |

* `id == ''` berarti data baru.
* `ownerId`, `avgRating`, `reviewCount`, dan `umkmName` diisi repository.

Konstanta di `app_constants.dart`:

* `regencies`: Badung, Bangli, Buleleng, Denpasar, Gianyar, Jembrana, Karangasem, Klungkung, Tabanan
* `categories`: Makanan, Minuman, Kerajinan, Fashion, Lainnya

## 6. Kontrak method (nama ini final)

```dart
abstract class AuthRepository {
  Future<AppUser?> getCurrentUser();
  Future<AppUser> login({required String email, required String password});
  Future<AppUser> register({
    required String name,
    required String email,
    required String password,
    required UserRole role,
  });
  Future<void> logout();
}

abstract class UmkmRepository {
  /// UMKM di kabupaten ini yang punya barang khas, urut rating tertinggi.
  Future<List<Umkm>> getRecommendedUmkm(String regency);

  /// Seperti di atas, lalu disaring dengan filter.
  Future<List<Umkm>> searchUmkm({
    required String regency,
    required SearchFilter filter,
  });

  Future<Umkm> getUmkmById(String umkmId);

  /// UMKM milik user yang login; null jika belum dibuat.
  Future<Umkm?> getMyUmkm();

  Future<void> createUmkm(Umkm umkm);
  Future<void> updateUmkm(Umkm umkm);
  Future<void> deleteUmkm(String umkmId);
}

abstract class ProductRepository {
  /// Barang ber-promoPrice di kabupaten ini.
  Future<List<Product>> getPromoProducts(String regency);
  Future<List<Product>> getProductsByUmkm(String umkmId);
  Future<void> createProduct(Product product);
  Future<void> updateProduct(Product product);
  Future<void> deleteProduct(String productId);

  /// Mengunggah foto dan mengembalikan URL-nya.
  Future<String> uploadProductImage(String localPath);
}

abstract class ReviewRepository {
  Future<List<Review>> getReviewsByUmkm(String umkmId);
  Future<List<Review>> getMyReviews();
  Future<void> addReview({
    required String umkmId,
    required int rating,
    required String comment,
  });
}

abstract class FavoriteRepository {
  Future<List<Umkm>> getFavorites();
  Future<void> addFavorite(String umkmId); // aman dipanggil dua kali
  Future<void> removeFavorite(String umkmId);
}
```

```dart
class LocationService {
  // Versi T00 masih dummy; B menggantinya dengan GPS asli.
  // Hasil: salah satu AppConstants.regencies.
  // Lempar AppException jika GPS mati, izin ditolak, atau di luar daftar.
  Future<String> getCurrentRegency() async => 'Buleleng';
}
```

Semua kegagalan dilempar sebagai `AppException(message)` dengan pesan berbahasa Indonesia.

## 7. Widget bersama

* `LoadingView()`
* `EmptyView(message: ...)`
* `ErrorView(message: ..., onRetry: ...)`
* `UmkmCard(umkm: ..., onTap: ...)`

## 8. Provider (yang dipanggil screen)

Semua provider punya `isLoading` dan `errorMessage`. Method aksi (login, simpan, hapus, kirim) mengembalikan `Future<bool>`.

| Provider | PIC | Data | Method |
| --- | --- | --- | --- |
| `AuthProvider` | A | `user` | `checkSession()`, `login({email, password})`, `register({name, email, password, role})`, `logout()` |
| `HomeProvider` | B | `regency`, `recommended`, `promos` | `loadHome()`, `changeRegency(regency)` |
| `MyReviewProvider` | B | `reviews` | `loadMyReviews()` |
| `SearchProvider` | C | `regency`, `filter`, `results` | `loadInitial()`, `search(regency)`, `applyFilter(filter)` |
| `FavoriteProvider` | C | `favorites` | `loadFavorites()`, `isFavorite(umkmId)`, `toggleFavorite(umkmId)` |
| `DetailProvider` | D | `umkm`, `reviews` | `loadDetail(umkmId)` |
| `DashboardProvider` | D | `myUmkm`, `reviews` | `loadDashboard()`, `saveUmkm(umkm)`, `deleteUmkm()` |
| `ProductProvider` | E | `myUmkm`, `products` | `loadProducts()`, `saveProduct(product, {imagePath})`, `deleteProduct(productId)` |
| `ReviewFormProvider` | E | - | `submitReview({umkmId, rating, comment})` |

Dipakai lintas orang: `AuthProvider.user` dan `FavoriteProvider` (tombol love di Detail milik D). Shell pengguna memanggil `loadFavorites()` saat dibuka.

## 9. Pola standar (ikuti di semua provider dan screen)

```dart
class MyReviewProvider extends ChangeNotifier {
  MyReviewProvider(this._repo);
  final ReviewRepository _repo;

  bool isLoading = false;
  String? errorMessage;
  List<Review> reviews = [];

  Future<void> loadMyReviews() async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();
    try {
      reviews = await _repo.getMyReviews();
    } catch (e) {
      errorMessage = e is AppException ? e.message : 'Terjadi kesalahan';
    }
    isLoading = false;
    notifyListeners();
  }
}
```

```dart
// di dalam State milik screen
@override
void initState() {
  super.initState();
  WidgetsBinding.instance.addPostFrameCallback(
    (_) => context.read<MyReviewProvider>().loadMyReviews(),
  );
}

@override
Widget build(BuildContext context) {
  final p = context.watch<MyReviewProvider>();
  if (p.isLoading) return const LoadingView();
  if (p.errorMessage != null) {
    return ErrorView(message: p.errorMessage!, onRetry: p.loadMyReviews);
  }
  if (p.reviews.isEmpty) return const EmptyView(message: 'Belum ada review');
  return ListView(
    children: [
      for (final r in p.reviews)
        ListTile(title: Text(r.umkmName), subtitle: Text(r.comment)),
    ],
  );
}
```

## 10. Dummy dan data asli

```dart
// main.dart
const useDummy = bool.fromEnvironment('USE_DUMMY', defaultValue: true);

final AuthRepository authRepo =
    useDummy ? FakeAuthRepository() : SupabaseAuthRepository();
// sama untuk empat repository lainnya
```

* `flutter run` biasa otomatis memakai dummy, tanpa perlu Supabase.
* `Supabase.initialize` hanya dipanggil jika `useDummy` bernilai false.
* Semua fake memakai `dummy_data.dart` yang sama, agar ID cocok antar halaman.
* Fake diberi jeda 500 ms supaya loading terlihat.
* Akun dummy: `user@demo.com` dan `owner@demo.com`, password `123456`.

## 11. Database Supabase

| Tabel | Kolom | Akses (RLS) |
| --- | --- | --- |
| `profiles` | `id` (= auth.users.id), `name`, `role` | Baca: user login; tidak bisa diubah dari aplikasi |
| `umkm` | `id`, `owner_id` (unik), `name`, `category`, `description`, `address`, `regency`, `created_at` | Baca: user login; tulis: hanya pemiliknya (role owner) |
| `products` | `id`, `umkm_id`, `name`, `price`, `promo_price`, `image_url`, `is_khas` | Baca: user login; tulis: hanya pemilik UMKM |
| `reviews` | `id`, `umkm_id`, `user_id`, `rating` (1–5), `comment`, `created_at` | Baca: user login; tambah: atas nama sendiri |
| `favorites` | `user_id`, `umkm_id` (primary key gabungan) | Hanya milik sendiri |

* Storage: bucket `product-images`, baca publik, unggah hanya oleh user login.
* Menghapus UMKM ikut menghapus barang, review, dan favoritnya (`on delete cascade`).
* Baris `profiles` dibuat lewat trigger di `auth.users`, dari metadata `name` dan `role` saat daftar.
* Untuk demo, matikan "Confirm email" di pengaturan Auth.

## 12. Konfigurasi dan keamanan

`env.json` masuk `.gitignore`. Yang di-commit hanya `env.example.json`:

```json
{ "SUPABASE_URL": "", "SUPABASE_ANON_KEY": "", "USE_DUMMY": "false" }
```

```bash
flutter run --dart-define-from-file=env.json
```

* Jangan pernah memakai `service_role` key di aplikasi.
* Di `android/app/src/main/AndroidManifest.xml`, tambahkan izin `INTERNET`, `ACCESS_FINE_LOCATION`, dan `ACCESS_COARSE_LOCATION`. Tanpa `INTERNET` di manifest **main**, APK release tidak bisa terhubung.

## 13. Konvensi nama

* File `snake_case`, class `PascalCase`, variabel dan method `camelCase`.
* Awalan method: `get`, `search`, `create`, `update`, `delete`, `add`, `remove`, `upload`; di provider `load`.
* Kolom database `snake_case`, dipetakan ke `camelCase` di `fromJson`.
* Teks tampilan berbahasa Indonesia.
