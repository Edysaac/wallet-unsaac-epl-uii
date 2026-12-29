import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:wallet_unsaac/app.dart';
import 'package:wallet_unsaac/app_dependencies.dart';
import 'package:wallet_unsaac/core/router/app_routes.dart';

void main() {
  Future<GoRouter> openDemo(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(WalletApp(dependencies: AppDependencies.demo()));
    await tester.pumpAndSettle();
    return tester.widget<MaterialApp>(find.byType(MaterialApp)).routerConfig!
        as GoRouter;
  }

  Future<void> signIn(WidgetTester tester) async {
    await tester.ensureVisible(find.text('Completar credenciales demo'));
    await tester.tap(find.text('Completar credenciales demo'));
    await tester.ensureVisible(find.byKey(const ValueKey('auth-submit')));
    await tester.tap(find.byKey(const ValueKey('auth-submit')));
    await tester.pumpAndSettle();
    expect(find.text('Saldo disponible'), findsOneWidget);
  }

  testWidgets(
    'el guardián protege rutas antes y después del cierre desde Perfil',
    (tester) async {
      final router = await openDemo(tester);
      router.go(AppRoutes.wallet);
      await tester.pumpAndSettle();
      expect(
        router.routerDelegate.currentConfiguration.uri.path,
        AppRoutes.login,
      );

      await signIn(tester);
      router.go(AppRoutes.login);
      await tester.pumpAndSettle();
      expect(
        router.routerDelegate.currentConfiguration.uri.path,
        AppRoutes.wallet,
      );

      await tester.tap(find.text('Perfil'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byKey(const ValueKey('sign-out')));
      await tester.tap(find.byKey(const ValueKey('sign-out')));
      await tester.pumpAndSettle();
      expect(
        router.routerDelegate.currentConfiguration.uri.path,
        AppRoutes.login,
      );

      router.go(AppRoutes.dashboard);
      await tester.pumpAndSettle();
      expect(
        router.routerDelegate.currentConfiguration.uri.path,
        AppRoutes.login,
      );
      expect(find.text('Saldo disponible'), findsNothing);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
    },
  );

  testWidgets(
    'alta, edición, eliminación y vaciado desde la UI mantienen el flujo',
    (tester) async {
      await openDemo(tester);
      await signIn(tester);
      await tester.tap(find.text('Nuevo movimiento'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const ValueKey('movement-title')),
        'Compra de prueba',
      );
      await tester.enterText(
        find.byKey(const ValueKey('movement-amount')),
        '123.45',
      );
      await tester.ensureVisible(find.byKey(const ValueKey('movement-save')));
      await tester.tap(find.byKey(const ValueKey('movement-save')));
      await tester.pumpAndSettle();
      expect(find.text('Compra de prueba'), findsOneWidget);

      await tester.tap(find.text('Compra de prueba'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const ValueKey('movement-amount')),
        '100',
      );
      await tester.ensureVisible(find.byKey(const ValueKey('movement-save')));
      await tester.tap(find.byKey(const ValueKey('movement-save')));
      await tester.pumpAndSettle();
      expect(find.text('-S/ 100.00'), findsOneWidget);

      await tester.tap(find.byTooltip('Acciones del movimiento').first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Eliminar'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Eliminar'));
      await tester.pumpAndSettle();
      expect(find.text('Compra de prueba'), findsNothing);

      await tester.tap(find.text('Vaciar'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Vaciar historial'));
      await tester.pumpAndSettle();
      expect(find.text('Aún no hay movimientos registrados.'), findsOneWidget);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
    },
  );
}
