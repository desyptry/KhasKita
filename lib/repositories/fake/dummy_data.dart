import '../../models/app_user.dart';
import '../../models/product.dart';
import '../../models/review.dart';
import '../../models/umkm.dart';

class DummyData {
  static AppUser? currentUser;

  static const AppUser demoUser = AppUser(
    id: 'user-1',
    name: 'Dina (Pengguna)',
    email: 'user@gmail.com',
    role: UserRole.user,
  );

  static const AppUser demoOwner = AppUser(
    id: 'owner-1',
    name: 'Pak Made (Pemilik)',
    email: 'owner@gmail.com',
    role: UserRole.owner,
  );

  static final List<Product> products = [
    const Product(
      id: 'prod-1',
      umkmId: 'umkm-1',
      umkmName: 'Pie Susu Buleleng',
      name: 'Pie Susu Original',
      price: 35000,
      promoPrice: 28000,
      isKhas: true,
    ),
    const Product(
      id: 'prod-2',
      umkmId: 'umkm-1',
      umkmName: 'Pie Susu Buleleng',
      name: 'Kopi Banyuatis',
      price: 25000,
      isKhas: true,
    ),
    const Product(
      id: 'prod-3',
      umkmId: 'umkm-2',
      umkmName: 'Kerajinan Ubud',
      name: 'Tas Rotan Bali',
      price: 120000,
      promoPrice: 95000,
      isKhas: true,
    ),
  ];

  static final List<Umkm> umkms = [
    Umkm(
      id: 'umkm-1',
      ownerId: 'owner-1',
      name: 'Pie Susu Buleleng',
      category: 'Makanan',
      description: 'Oleh-oleh khas Singaraja sejak 2015.',
      address: 'Jl. Ahmad Yani No. 12, Singaraja',
      regency: 'Buleleng',
      avgRating: 4.8,
      reviewCount: 2,
      products: products.where((p) => p.umkmId == 'umkm-1').toList(),
    ),
    Umkm(
      id: 'umkm-2',
      ownerId: 'owner-2',
      name: 'Kerajinan Ubud',
      category: 'Kerajinan',
      description: 'Kerajinan tangan rotan dan bambu khas Gianyar.',
      address: 'Jl. Raya Ubud No. 45',
      regency: 'Gianyar',
      avgRating: 4.5,
      reviewCount: 1,
      products: products.where((p) => p.umkmId == 'umkm-2').toList(),
    ),
  ];

  static final List<Review> reviews = [
    Review(
      id: 'rev-1',
      umkmId: 'umkm-1',
      umkmName: 'Pie Susu Buleleng',
      userName: 'Dina (Pengguna)',
      comment:
          'Pie susunya renyah dan tidak terlalu manis, cocok untuk oleh-oleh.',
      rating: 5,
      createdAt: DateTime(2026, 12, 15),
    ),
    Review(
      id: 'rev-2',
      umkmId: 'umkm-2',
      umkmName: 'Kerajinan Ubud',
      userName: 'Budi',
      comment: 'Tas rotannya rapi dan harganya terjangkau.',
      rating: 4,
      createdAt: DateTime(2026, 12, 16),
    ),
  ];

  static final Set<String> favoriteUmkmIds = {'umkm-1'};
}
