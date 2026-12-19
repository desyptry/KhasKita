import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'core/app_routes.dart';
import 'providers/auth_provider.dart';
import 'providers/dashboard_provider.dart';
import 'providers/detail_provider.dart';
import 'providers/favorite_provider.dart';
import 'providers/home_provider.dart';
import 'providers/my_review_provider.dart';
import 'providers/product_provider.dart';
import 'providers/review_form_provider.dart';
import 'providers/search_provider.dart';
import 'repositories/auth_repository.dart';
import 'repositories/fake/fake_auth_repository.dart';
import 'repositories/fake/fake_favorite_repository.dart';
import 'repositories/fake/fake_product_repository.dart';
import 'repositories/fake/fake_review_repository.dart';
import 'repositories/fake/fake_umkm_repository.dart';
import 'repositories/favorite_repository.dart';
import 'repositories/product_repository.dart';
import 'repositories/review_repository.dart';
import 'repositories/umkm_repository.dart';
import 'repositories/supabase/supabase_auth_repository.dart';
import 'repositories/supabase/supabase_umkm_repository.dart';
import 'repositories/supabase/supabase_product_repository.dart';
import 'repositories/supabase/supabase_review_repository.dart';
import 'repositories/supabase/supabase_favorite_repository.dart';
import 'screens/auth/login_screen.dart';
import 'screens/auth/register_screen.dart';
import 'screens/dashboard/umkm_form_screen.dart';
import 'screens/detail/detail_screen.dart';
import 'screens/favorite/favorite_screen.dart';
import 'screens/product/product_form_screen.dart';
import 'screens/profile/about_screen.dart';
import 'screens/review_form/review_form_screen.dart';
import 'screens/search/filter_screen.dart';
import 'screens/shell/owner_shell.dart';
import 'screens/shell/user_shell.dart';
import 'services/location_service.dart';
import 'screens/auth/auth_gate.dart';

const bool useDummy = bool.fromEnvironment('USE_DUMMY');
const String supabaseUrl = String.fromEnvironment('SUPABASE_URL');
const String supabaseAnonKey = String.fromEnvironment('SUPABASE_ANON_KEY');

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (!useDummy) {
    await Supabase.initialize(url: supabaseUrl, anonKey: supabaseAnonKey);
    debugPrint("URL=$supabaseUrl");
    debugPrint("DUMMY=$useDummy");
    debugPrint("Supabase berhasil diinisialisasi");
  }

  final AuthRepository authRepo = useDummy
      ? FakeAuthRepository()
      : SupabaseAuthRepository();
  final UmkmRepository umkmRepo = useDummy
      ? FakeUmkmRepository()
      : SupabaseUmkmRepository();
  final ProductRepository productRepo = useDummy
      ? FakeProductRepository()
      : SupabaseProductRepository();
  final ReviewRepository reviewRepo = useDummy
      ? FakeReviewRepository()
      : SupabaseReviewRepository();
  final FavoriteRepository favoriteRepo = useDummy
      ? FakeFavoriteRepository()
      : SupabaseFavoriteRepository();
  final LocationService locationService = LocationService();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider(authRepo)),
        ChangeNotifierProvider(
          create: (_) => HomeProvider(umkmRepo, productRepo, locationService),
        ),
        ChangeNotifierProvider(create: (_) => MyReviewProvider(reviewRepo)),
        ChangeNotifierProvider(create: (_) => SearchProvider(umkmRepo)),
        ChangeNotifierProvider(create: (_) => FavoriteProvider(favoriteRepo)),
        ChangeNotifierProvider(
          create: (_) => DetailProvider(umkmRepo, reviewRepo),
        ),
        ChangeNotifierProvider(
          create: (_) => DashboardProvider(umkmRepo, reviewRepo),
        ),
        ChangeNotifierProvider(
          create: (_) => ProductProvider(umkmRepo, productRepo),
        ),
        ChangeNotifierProvider(create: (_) => ReviewFormProvider(reviewRepo)),
      ],
      child: const KhasKitaApp(),
    ),
  );
}

class KhasKitaApp extends StatelessWidget {
  const KhasKitaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'KhasKita',
      theme: ThemeData(colorSchemeSeed: Colors.teal, useMaterial3: true),
      // TODO(T02): cek sesi via AuthProvider.checkSession() sebelum tentukan route awal
      // initialRoute: AppRoutes.login,
      home: const AuthGate(),
      onGenerateRoute: (settings) {
        switch (settings.name) {
          case AppRoutes.login:
            return MaterialPageRoute(builder: (_) => const LoginScreen());
          case AppRoutes.register:
            return MaterialPageRoute(builder: (_) => const RegisterScreen());
          case AppRoutes.userShell:
            return MaterialPageRoute(builder: (_) => const UserShell());
          case AppRoutes.ownerShell:
            return MaterialPageRoute(builder: (_) => const OwnerShell());
          case AppRoutes.umkmDetail:
            final umkmId = settings.arguments as String? ?? '';
            return MaterialPageRoute(
              builder: (_) => DetailScreen(umkmId: umkmId),
            );
          case AppRoutes.searchFilter:
            // TODO(T10): teruskan argumen SearchFilter setelah FilterScreen siap.
            // Kontrak saat ini: FilterScreen({super.key}) — belum menerima initialFilter.
            return MaterialPageRoute(builder: (_) => const FilterScreen());
          case AppRoutes.favorites:
            return MaterialPageRoute(builder: (_) => const FavoriteScreen());
          case AppRoutes.reviewForm:
            final umkmId = settings.arguments as String? ?? '';
            return MaterialPageRoute(
              builder: (_) => ReviewFormScreen(umkmId: umkmId),
            );
          case AppRoutes.about:
            return MaterialPageRoute(builder: (_) => const AboutScreen());
          case AppRoutes.umkmForm:
            // TODO(T14): teruskan argumen Umkm? setelah UmkmFormScreen siap.
            // Kontrak saat ini: UmkmFormScreen({super.key}) — belum menerima umkm.
            return MaterialPageRoute(builder: (_) => const UmkmFormScreen());
          case AppRoutes.productForm:
            // TODO(T16): teruskan argumen Product? setelah ProductFormScreen siap.
            // Kontrak saat ini: ProductFormScreen({super.key}) — belum menerima product.
            return MaterialPageRoute(builder: (_) => const ProductFormScreen());
          case '/':
            return MaterialPageRoute(builder: (_) => const LoginScreen());
          default:
            return MaterialPageRoute(
              builder: (_) => Scaffold(
                body: Center(
                  child: Text('Route tidak ditemukan: ${settings.name}'),
                ),
              ),
            );
        }
      },
    );
  }
}
