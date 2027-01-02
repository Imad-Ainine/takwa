// Bottom-nav behaviour for the redesigned bar: the five tabs render
// SalahIcons 3D artwork (Settings keeps its TamCon gear, which has no
// SalahIcons counterpart), the active tab is marked by a scale-up and a
// label in the icon-matched action color (v2.1) — no cell carries a
// filled background and there is no sliding pill — and the cells lay
// out mirrored under Arabic.
//
// Harness is copied from test/widget_test.dart on purpose — same provider
// overrides, same phone-sized surface, same bounded pumps instead of
// pumpAndSettle (HomeScreen's next-prayer pulse repeats forever, so "settled"
// is never reached), and the same explicit tear-down so Drift's chained
// zero-duration cleanup timers don't trip flutter_test's pending-timer check.

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:takwa/app/main_shell.dart';
import 'package:takwa/core/database/app_database.dart';
import 'package:takwa/core/providers/auth_providers.dart';
import 'package:takwa/core/providers/database_providers.dart';
import 'package:takwa/core/theme/app_theme.dart';
import 'package:takwa/l10n/app_localizations.dart';

const _capsule = Key('bottomNavCapsule');

void main() {
  late AppDatabase db;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    db = AppDatabase.forTesting(NativeDatabase.memory());
  });

  tearDown(() async {
    await db.close();
  });

  Future<void> pumpShell(WidgetTester tester, {Locale? locale}) async {
    await tester.binding.setSurfaceSize(const Size(428, 926));
    tester.view.physicalSize = const Size(428, 926);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(() => tester.binding.setSurfaceSize(null));

    // See test/widget_test.dart: HomeScreen's section headers overflow by a
    // few pixels at some widths once async data lands. Real, pre-existing,
    // and unrelated to the bar — but it must not mask a genuine nav failure.
    final originalOnError = FlutterError.onError;
    FlutterError.onError = (details) {
      if (details.exception.toString().contains('A RenderFlex overflowed')) {
        return;
      }
      originalOnError?.call(details);
    };
    addTearDown(() => FlutterError.onError = originalOnError);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          onboardingDoneProvider.overrideWith((ref) async => true),
          authStatusProvider.overrideWithValue(AuthStatus.authenticated),
          ramadanModeProvider.overrideWith((ref) => Stream.value(false)),
          todayRecordProvider.overrideWith((ref) => Stream.value(null)),
          currentStreakProvider.overrideWith((ref) => Stream.value(0)),
        ],
        child: MaterialApp(
          theme: AppTheme.light(locale ?? const Locale('en')),
          locale: locale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const MainShell(),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
  }

  Future<void> settleBar(WidgetTester tester) async {
    // Pill slide is 280ms, per-tab bounce 300ms.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
  }

  Future<void> teardown(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 1));
    }
  }

  // One raster per tab, in tab order (see _MainShellState._getTabs).
  const tabAssets = [
    'assets/salah3d/mosque.png',
    'assets/salah3d/qiyam.png',
    'assets/salah3d/dua.png',
    'assets/salah3d/prayer-tracker.png',
    'assets/tamcon3d/settings.webp',
  ];

  Finder tabImage(String asset) => find.descendant(
    of: find.byKey(_capsule),
    matching: find.byWidgetPredicate(
      (w) =>
          w is Image &&
          w.image is AssetImage &&
          (w.image as AssetImage).assetName == asset,
    ),
  );

  // The bar scales the active tab's artwork to 1.18 (see _switchTab's
  // per-tab animation controllers); inactive tabs sit at 1.0.
  double tabScale(WidgetTester tester, String asset) {
    final transform = tester.widget<Transform>(
      find.ancestor(of: tabImage(asset), matching: find.byType(Transform)).first,
    );
    return transform.transform.getMaxScaleOnAxis();
  }

  TextStyle tabLabelStyle(WidgetTester tester, String label) {
    // Nearest AnimatedDefaultTextStyle above the label — the cell's own.
    // (A plain ancestor finder matched more than one in the pumped shell
    // and tester.widget() threw on the ambiguity.)
    final element = tester.element(
      find
          .descendant(
            of: find.byKey(_capsule),
            matching: find.text(label),
          )
          .first,
    );
    return element.findAncestorWidgetOfExactType<AnimatedDefaultTextStyle>()!.style;
  }

  testWidgets('worship tabs render SalahIcons 3D artwork', (tester) async {
    await pumpShell(tester);

    // One raster per tab. Home is selected on boot, so it is the scaled-up
    // one; 3D artwork has no outline/solid pair to swap to.
    for (final asset in tabAssets) {
      expect(tabImage(asset), findsOneWidget, reason: asset);
    }
    expect(tabScale(tester, tabAssets[0]), closeTo(1.18, 0.01));
    expect(tabScale(tester, tabAssets[1]), 1.0);

    await teardown(tester);
  });

  testWidgets('the active tab scales up and its label picks up the action tint', (
    tester,
  ) async {
    await pumpShell(tester);

    final colors =
        Theme.of(tester.element(find.byKey(_capsule)))
            .extension<AppColorsExtension>()!;

    expect(tabLabelStyle(tester, 'Home').color, colors.primaryAction);
    expect(tabLabelStyle(tester, 'Home').fontWeight, FontWeight.w700);
    expect(tabLabelStyle(tester, 'Qiyam').color, colors.textDim);

    await tester.tap(tabImage(tabAssets[1]));
    await settleBar(tester);

    expect(
      tabScale(tester, tabAssets[1]),
      closeTo(1.18, 0.01),
      reason: 'Qiyam is now the selected tab',
    );
    expect(tabScale(tester, tabAssets[0]), 1.0);
    expect(tabLabelStyle(tester, 'Qiyam').color, colors.primaryAction);
    expect(tabLabelStyle(tester, 'Home').color, colors.textDim);

    await teardown(tester);
  });

  testWidgets('no tab cell carries a filled background', (tester) async {
    await pumpShell(tester);

    final scope = find.byKey(_capsule);
    final capsule = tester.getRect(scope);

    expect(
      find.descendant(
        of: scope,
        matching: find.byType(AnimatedPositionedDirectional),
      ),
      findsNothing,
      reason: 'the sliding selection pill was removed from the bar',
    );
    expect(
      find.descendant(of: scope, matching: find.byType(DecoratedBox)),
      findsNothing,
      reason: 'only the bar capsule paints; nothing decorates a single cell',
    );

    // Selection still has to survive without the fill, so the scale-up and
    // the action-tinted label must both move with the tap.
    final colors =
        Theme.of(tester.element(find.byKey(_capsule)))
            .extension<AppColorsExtension>()!;

    await tester.tap(tabImage(tabAssets[1]));
    await settleBar(tester);
    expect(tabScale(tester, tabAssets[1]), closeTo(1.18, 0.01));
    expect(tabLabelStyle(tester, 'Qiyam').color, colors.primaryAction);

    await tester.tap(tabImage(tabAssets[2]));
    await settleBar(tester);
    expect(
      tabScale(tester, tabAssets[2]),
      closeTo(1.18, 0.01),
      reason: 'Muhasaba is now the selected tab',
    );
    expect(
      tabLabelStyle(tester, 'Accountability').color,
      colors.primaryAction,
      reason: 'Muhasaba label picks up the action tint',
    );
    expect(
      tabLabelStyle(tester, 'Qiyam').color,
      colors.textDim,
      reason: 'Qiyam drops back to the inactive tint',
    );

    // Nothing slides any more, so cell geometry is a static property: every
    // tab image — including the two end cells — sits inside the capsule.
    for (final asset in tabAssets) {
      final rect = tester.getRect(tabImage(asset));
      expect(
        rect.left >= capsule.left && rect.right <= capsule.right,
        isTrue,
        reason: 'image $rect must not escape capsule $capsule',
      );
      expect(rect.top >= capsule.top, isTrue);
      expect(rect.bottom <= capsule.bottom, isTrue);
    }

    await teardown(tester);
  });

  testWidgets('Arabic RTL puts the first tab at the right edge', (
    tester,
  ) async {
    await pumpShell(tester, locale: const Locale('ar'));

    final capsule = tester.getRect(find.byKey(_capsule));
    final home = tester.getRect(tabImage(tabAssets[0]));

    // Tab 0 is the right-most cell in RTL.
    expect(
      home.center.dx,
      greaterThan(capsule.center.dx),
      reason: 'first RTL tab should sit right of centre',
    );

    await tester.tap(tabImage(tabAssets[1]));
    await settleBar(tester);
    final qiyam = tester.getRect(tabImage(tabAssets[1]));
    expect(
      qiyam.center.dx,
      lessThan(home.center.dx),
      reason: 'RTL cell order goes right-to-left',
    );

    await teardown(tester);
  });
}
