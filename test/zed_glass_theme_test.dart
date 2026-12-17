import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:zedvpn/connection/connection_store.dart';
import 'package:zedvpn/connection/engine.dart';
import 'package:zedvpn/connection/settings_persistence.dart';
import 'package:zedvpn/features/settings/appearance_page.dart';

ConnectionStore _newStore() =>
    ConnectionStore(engine: EngineNotWiredAdapter());

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
  });

  test('glass preferences default to classic and clamp refraction', () {
    final store = _newStore();

    expect(store.surfaceTheme, SurfaceTheme.classic);
    expect(store.glassRefraction, 45);
    expect(store.glassAnimationsEnabled, isTrue);

    store.setGlassRefraction(-20);
    expect(store.glassRefraction, 0);
    store.setGlassRefraction(140);
    expect(store.glassRefraction, 100);
  });

  test('glass preferences persist and restore independently', () async {
    final store = _newStore();
    store.setSurfaceTheme(SurfaceTheme.glass);
    store.setGlassRefraction(73);
    store.setGlassAnimationsEnabled(false);

    final persistence = SettingsPersistence();
    await persistence.save(store);

    final restored = _newStore();
    await persistence.restore(restored);

    expect(restored.surfaceTheme, SurfaceTheme.glass);
    expect(restored.glassRefraction, 73);
    expect(restored.glassAnimationsEnabled, isFalse);

    // Reset remains a UI-only operation and returns the appearance pick to
    // the same default as a fresh install.
    restored.resetToDefaults();
    expect(restored.surfaceTheme, SurfaceTheme.classic);
  });

  testWidgets('refraction and glass-motion controls appear only in glass mode',
      (tester) async {
    tester.view.physicalSize = const Size(402 * 3, 874 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    final store = _newStore();
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('fa'),
        supportedLocales: const [Locale('fa'), Locale('en')],
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: AppearanceSettingsPage(store: store),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('ظاهر و تم'), findsOneWidget);
    expect(find.byKey(const ValueKey('zed-glass-refraction')), findsNothing);
    expect(find.byKey(const ValueKey('toggle-glass-animations')), findsNothing);

    store.setSurfaceTheme(SurfaceTheme.glass);
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('zed-glass-refraction')), findsOneWidget);
    expect(find.byKey(const ValueKey('toggle-glass-animations')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
