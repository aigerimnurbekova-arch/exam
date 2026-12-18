import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sneaker_store/providers/bookmark_provider.dart';

import 'helpers.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});
  });

  Finder badge(String count) {
    return find.descendant(of: find.byType(Badge), matching: find.text(count));
  }

  testWidgets('spinner, error with Retry, then the feed', (tester) async {
    bool online = false;
    await tester.pumpWidget(
      await buildTestApp(api: fakeApi(isOnline: () => online)),
    );
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    await tester.pumpAndSettle();
    expect(find.text('Retry'), findsOneWidget);

    online = true;
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(find.text(jordan.title), findsOneWidget);
  });

  testWidgets('adding on the product screen updates the home badge', (
    tester,
  ) async {
    await tester.pumpWidget(await buildTestApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text(jordan.title));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add to Cart'));
    await tester.tap(find.text('Add to Cart'));
    await tester.pumpAndSettle();

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(badge('2'), findsOneWidget);

    // "Kill and restart": a new widget tree reads the same disk.
    await tester.pumpWidget(await buildTestApp());
    await tester.pumpAndSettle();
    expect(badge('2'), findsOneWidget);
  });

  testWidgets('deep link opens the product, Back returns to the catalog', (
    tester,
  ) async {
    tester.platformDispatcher.defaultRouteNameTestValue =
        'narxoz://store/product/88';
    addTearDown(tester.platformDispatcher.clearDefaultRouteNameTestValue);

    await tester.pumpWidget(await buildTestApp());
    await tester.pumpAndSettle();
    expect(find.text('Product Details'), findsOneWidget);

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('Sneaker Store'), findsOneWidget);
  });

  testWidgets('a wrong product link does not crash', (tester) async {
    tester.platformDispatcher.defaultRouteNameTestValue =
        'narxoz://store/product/abc';
    addTearDown(tester.platformDispatcher.clearDefaultRouteNameTestValue);

    await tester.pumpWidget(await buildTestApp());
    await tester.pumpAndSettle();
    expect(find.text('Product not found'), findsOneWidget);
  });

  testWidgets('a saved product opens offline and stays after unbookmark', (
    tester,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    BookmarkProvider(prefs).toggle(jordan);

    await tester.pumpWidget(
      await buildTestApp(api: fakeApi(isOnline: () => false)),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Bookmarks'));
    await tester.pumpAndSettle();
    await tester.tap(find.text(jordan.title));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Remove bookmark').last);
    await tester.pumpAndSettle();
    expect(find.text('Product Details'), findsOneWidget);
  });

  // An overflow is an exception in tests, so these tests fail on it.
  const sizes = [
    Size(320, 568),
    Size(568, 320),
    Size(393, 852),
    Size(1032, 1376),
  ];
  for (final size in sizes) {
    for (final textScale in [1.0, 2.0]) {
      testWidgets('no overflow on $size, text x$textScale', (tester) async {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1;
        tester.platformDispatcher.textScaleFactorTestValue = textScale;
        addTearDown(tester.view.reset);
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

        await tester.pumpWidget(await buildTestApp());
        await tester.pumpAndSettle();

        await tester.tap(find.byTooltip('Settings'));
        await tester.pumpAndSettle();
        await tester.tap(find.byType(BackButton));
        await tester.pumpAndSettle();

        final title = find.text(jordan.title);
        await tester.ensureVisible(title);
        await tester.pumpAndSettle();
        await tester.tap(title);
        await tester.pumpAndSettle();
        await tester.tap(find.byTooltip('Add bookmark').last);
        await tester.tap(find.text('Add to Cart'));
        await tester.pumpAndSettle();

        await tester.tap(find.byTooltip('Cart').last);
        await tester.pumpAndSettle();
        expect(find.textContaining('Total:'), findsOneWidget);
        await tester.tap(find.byType(BackButton));
        await tester.pumpAndSettle();
        await tester.tap(find.byType(BackButton));
        await tester.pumpAndSettle();

        await tester.tap(find.byTooltip('Bookmarks'));
        await tester.pumpAndSettle();
        expect(find.text(jordan.title), findsOneWidget);
      });
    }
  }
}
