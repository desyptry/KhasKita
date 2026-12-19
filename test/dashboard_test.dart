import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khaskita/core/app_routes.dart';
import 'package:khaskita/models/app_user.dart';
import 'package:khaskita/models/review.dart';
import 'package:khaskita/models/umkm.dart';
import 'package:khaskita/providers/auth_provider.dart';
import 'package:khaskita/providers/dashboard_provider.dart';
import 'package:khaskita/repositories/fake/dummy_data.dart';
import 'package:khaskita/repositories/fake/fake_auth_repository.dart';
import 'package:khaskita/repositories/fake/fake_review_repository.dart';
import 'package:khaskita/repositories/fake/fake_umkm_repository.dart';
import 'package:khaskita/screens/auth/login_screen.dart';
import 'package:khaskita/screens/dashboard/dashboard_screen.dart';
import 'package:khaskita/screens/dashboard/umkm_form_screen.dart';
import 'package:khaskita/screens/shell/owner_shell.dart';
import 'package:provider/provider.dart';

void main() {
  late List<Umkm> initialUmkms;
  late List<Review> initialReviews;

  setUp(() {
    initialUmkms = List<Umkm>.from(DummyData.umkms);
    initialReviews = List<Review>.from(DummyData.reviews);
    DummyData.currentUser = null;
  });

  tearDown(() {
    DummyData.umkms
      ..clear()
      ..addAll(initialUmkms);
    DummyData.reviews
      ..clear()
      ..addAll(initialReviews);
    DummyData.currentUser = null;
  });

  Widget buildHarness({
    required Widget home,
    AuthProvider? authProvider,
    DashboardProvider? dashboardProvider,
  }) {
    final umkmRepo = FakeUmkmRepository();
    final reviewRepo = FakeReviewRepository();
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => authProvider ?? AuthProvider(FakeAuthRepository()),
        ),
        ChangeNotifierProvider(
          create: (_) =>
              dashboardProvider ?? DashboardProvider(umkmRepo, reviewRepo),
        ),
      ],
      child: MaterialApp(
        home: home,
        onGenerateRoute: (settings) {
          if (settings.name == AppRoutes.ownerShell) {
            return MaterialPageRoute(
              builder: (_) => const OwnerShell(),
            );
          }
          if (settings.name == AppRoutes.umkmForm) {
            return MaterialPageRoute(
              builder: (_) => const UmkmFormScreen(),
            );
          }
          return null;
        },
      ),
    );
  }

  group('T13 & T14 - DashboardScreen & UmkmFormScreen', () {
    testWidgets('pemilik yang sudah punya UMKM melihat rating rata-rata dan review', (tester) async {
      final auth = AuthProvider(FakeAuthRepository());
      await tester.runAsync(
        () => auth.login(email: 'owner@demo.com', password: '123456'),
      );

      await tester.pumpWidget(
        buildHarness(
          home: const DashboardScreen(),
          authProvider: auth,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Pie Susu Buleleng'), findsOneWidget);
      expect(find.textContaining('4.8'), findsOneWidget);
      expect(find.text('Dina (Pengguna)'), findsOneWidget);
    });

    testWidgets('pemilik baru melihat Buat UMKM, validasi field wajib, tambah, ubah, dan hapus dengan konfirmasi', (tester) async {
      final auth = AuthProvider(FakeAuthRepository());
      await tester.runAsync(
        () => auth.register(
          name: 'Pemilik Baru',
          email: 'baru@demo.com',
          password: '123456',
          role: UserRole.owner,
        ),
      );

      await tester.pumpWidget(
        buildHarness(
          home: const DashboardScreen(),
          authProvider: auth,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Buat UMKM'), findsOneWidget);

      await tester.tap(find.text('Buat UMKM'));
      await tester.pumpAndSettle();

      // Validasi field wajib
      await tester.tap(find.text('Simpan UMKM'));
      await tester.pumpAndSettle();
      expect(find.text('Nama UMKM wajib diisi'), findsOneWidget);
      expect(find.text('Kategori wajib dipilih'), findsOneWidget);
      expect(find.text('Kabupaten/kota wajib dipilih'), findsOneWidget);
      expect(find.text('Alamat wajib diisi'), findsOneWidget);
      expect(find.text('Deskripsi wajib diisi'), findsOneWidget);

      // Isi form untuk buat UMKM baru
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Nama UMKM'),
        'Warung Bali',
      );
      await tester.tap(find.byType(DropdownButtonFormField<String>).at(0));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Makanan').last);
      await tester.pumpAndSettle();

      await tester.tap(find.byType(DropdownButtonFormField<String>).at(1));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Gianyar').last);
      await tester.pumpAndSettle();

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Alamat'),
        'Jl. Monkey Forest No. 1',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Deskripsi'),
        'Kuliner tradisional khas Gianyar',
      );

      await tester.ensureVisible(find.text('Simpan UMKM'));
      await tester.tap(find.text('Simpan UMKM'));
      await tester.pumpAndSettle();

      expect(find.text('Warung Bali'), findsOneWidget);
      final created = DummyData.umkms.firstWhere((u) => u.name == 'Warung Bali');
      expect(created.id, isNotEmpty);
      expect(created.ownerId, equals(auth.user!.id));

      // Ubah UMKM
      await tester.tap(find.text('Kelola UMKM'));
      await tester.pumpAndSettle();

      expect(find.text('Ubah UMKM'), findsOneWidget);
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Nama UMKM'),
        'Warung Bali Updated',
      );
      await tester.ensureVisible(find.text('Simpan Perubahan'));
      await tester.tap(find.text('Simpan Perubahan'));
      await tester.pumpAndSettle();

      expect(find.text('Warung Bali Updated'), findsOneWidget);

      // Hapus UMKM dengan konfirmasi
      await tester.tap(find.text('Kelola UMKM'));
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('Hapus UMKM'));
      await tester.tap(find.text('Hapus UMKM'));
      await tester.pumpAndSettle();
      expect(find.text('Hapus UMKM'), findsWidgets);
      expect(find.text('Batal'), findsOneWidget);

      await tester.tap(find.widgetWithText(TextButton, 'Hapus'));
      await tester.pumpAndSettle();

      expect(find.text('Buat UMKM'), findsOneWidget);
    });

    test('pembuatan dua UMKM baru menghasilkan ID unik non-kosong tanpa konflik', () async {
      final repo = FakeUmkmRepository();
      final provider = DashboardProvider(repo, FakeReviewRepository());

      await provider.saveUmkm(
        const Umkm(
          id: '',
          ownerId: 'owner-a',
          name: 'UMKM A',
          category: 'Makanan',
          description: 'Deskripsi A',
          address: 'Alamat A',
          regency: 'Buleleng',
        ),
      );
      await provider.saveUmkm(
        const Umkm(
          id: '',
          ownerId: 'owner-b',
          name: 'UMKM B',
          category: 'Minuman',
          description: 'Deskripsi B',
          address: 'Alamat B',
          regency: 'Gianyar',
        ),
      );

      final umkmA = DummyData.umkms.firstWhere((u) => u.name == 'UMKM A');
      final umkmB = DummyData.umkms.firstWhere((u) => u.name == 'UMKM B');

      expect(umkmA.id, isNotEmpty);
      expect(umkmB.id, isNotEmpty);
      expect(umkmA.id, isNot(equals(umkmB.id)));
      expect(umkmA.ownerId, equals('owner-a'));
      expect(umkmB.ownerId, equals('owner-b'));
    });

    testWidgets('login dengan owner@demo.com masuk ke OwnerShell dan menampilkan DashboardScreen', (tester) async {
      await tester.pumpWidget(
        buildHarness(home: const LoginScreen()),
      );
      await tester.pumpAndSettle();

      // Default login screen terisi user@demo.com, ganti ke owner@demo.com
      expect(find.text('user@demo.com'), findsOneWidget);
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Email'),
        'owner@demo.com',
      );
      await tester.tap(find.text('Masuk'));
      await tester.pumpAndSettle();

      expect(find.byType(OwnerShell), findsOneWidget);
      expect(find.byType(DashboardScreen), findsOneWidget);
      expect(find.text('Pie Susu Buleleng'), findsOneWidget);
    });
  });
}
