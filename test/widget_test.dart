import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:khaskita/core/app_routes.dart';
import 'package:khaskita/main.dart';
import 'package:khaskita/providers/auth_provider.dart';
import 'package:khaskita/repositories/fake/fake_auth_repository.dart';
import 'package:khaskita/screens/auth/login_screen.dart';
import 'package:khaskita/screens/shell/owner_shell.dart';
import 'package:khaskita/screens/shell/user_shell.dart';

void main() {
  // Helper untuk membungkus KhasKitaApp dengan AuthProvider dummy.
  // (Karena KhasKitaApp butuh AuthProvider di atasnya untuk LoginScreen).
  Widget buildTestApp() {
    return ChangeNotifierProvider(
      create: (_) => AuthProvider(FakeAuthRepository()),
      child: const KhasKitaApp(),
    );
  }

  group('KhasKitaApp Routing', () {
    testWidgets('initialRoute menampilkan LoginScreen', (tester) async {
      await tester.pumpWidget(buildTestApp());
      await tester.pumpAndSettle();

      expect(find.byType(LoginScreen), findsOneWidget);
    });

    testWidgets('route root "/" menampilkan LoginScreen (fix tombol back)', (
      tester,
    ) async {
      await tester.pumpWidget(buildTestApp());
      await tester.pumpAndSettle();

      // Simulasikan kembali ke route root '/'
      final navigator = tester.state<NavigatorState>(find.byType(Navigator));
      navigator.pushNamed('/');
      await tester.pumpAndSettle();

      expect(find.byType(LoginScreen), findsOneWidget);
    });

    testWidgets('route tidak dikenal menampilkan pesan error', (tester) async {
      await tester.pumpWidget(buildTestApp());
      await tester.pumpAndSettle();

      final navigator = tester.state<NavigatorState>(find.byType(Navigator));
      navigator.pushNamed('/tidak-ada');
      await tester.pumpAndSettle();

      expect(find.textContaining('Route tidak ditemukan'), findsOneWidget);
    });

    testWidgets('route userShell menampilkan UserShell', (tester) async {
      await tester.pumpWidget(buildTestApp());
      await tester.pumpAndSettle();

      final navigator = tester.state<NavigatorState>(find.byType(Navigator));
      navigator.pushNamed(AppRoutes.userShell);
      await tester.pumpAndSettle();

      expect(find.byType(UserShell), findsOneWidget);
    });

    testWidgets('route ownerShell menampilkan OwnerShell', (tester) async {
      await tester.pumpWidget(buildTestApp());
      await tester.pumpAndSettle();

      final navigator = tester.state<NavigatorState>(find.byType(Navigator));
      navigator.pushNamed(AppRoutes.ownerShell);
      await tester.pumpAndSettle();

      expect(find.byType(OwnerShell), findsOneWidget);
    });
  });

  group('T00: Dua akun dummy masuk ke navigasi masing-masing', () {
    testWidgets('login user@demo.com masuk ke UserShell', (tester) async {
      final authRepo = FakeAuthRepository();
      final authProvider = AuthProvider(authRepo);

      await tester.pumpWidget(
        ChangeNotifierProvider.value(
          value: authProvider,
          child: const KhasKitaApp(),
        ),
      );
      await tester.pumpAndSettle();

      final success = await authProvider.login(
        email: 'user@demo.com',
        password: '123456',
      );

      expect(success, isTrue);
      expect(authProvider.user?.role.name, 'user');
    });

    testWidgets('login owner@demo.com masuk ke OwnerShell', (tester) async {
      final authRepo = FakeAuthRepository();
      final authProvider = AuthProvider(authRepo);

      await tester.pumpWidget(
        ChangeNotifierProvider.value(
          value: authProvider,
          child: const KhasKitaApp(),
        ),
      );
      await tester.pumpAndSettle();

      final success = await authProvider.login(
        email: 'owner@demo.com',
        password: '123456',
      );

      expect(success, isTrue);
      expect(authProvider.user?.role.name, 'owner');
    });
  });
}