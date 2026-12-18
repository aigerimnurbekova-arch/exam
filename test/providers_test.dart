import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sneaker_store/providers/bookmark_provider.dart';
import 'package:sneaker_store/providers/cart_provider.dart';
import 'package:sneaker_store/providers/product_provider.dart';
import 'package:sneaker_store/providers/theme_provider.dart';

import 'helpers.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late SharedPreferences prefs;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
  });

  test('cart counts pieces and the total price', () {
    final cart = CartProvider(prefs)
      ..add(jordan)
      ..add(jordan)
      ..add(heels);

    expect(cart.totalCount, 3);
    expect(cart.totalPrice, closeTo(379.98, 0.001));

    cart
      ..removeOne(heels.id)
      ..removeOne(jordan.id);
    expect(cart.items.single.quantity, 1);
  });

  test('cart, bookmarks and theme are restored after a restart', () async {
    CartProvider(prefs)
      ..add(jordan)
      ..add(jordan);
    BookmarkProvider(prefs).toggle(heels);
    await ThemeProvider(prefs).setDark(true);

    // New objects read the same disk, like after a restart.
    expect(CartProvider(prefs).quantityOf(jordan.id), 2);
    expect(BookmarkProvider(prefs).isBookmarked(heels.id), isTrue);
    expect(ThemeProvider(prefs).isDark, isTrue);
  });

  test('broken saved data does not crash the app', () async {
    await prefs.setString(CartProvider.storageKey, '{broken');
    await prefs.setString(BookmarkProvider.storageKey, '[1, 2]');

    expect(CartProvider(prefs).isEmpty, isTrue);
    expect(BookmarkProvider(prefs).products, isEmpty);
  });

  testWidgets('search waits until the user stops typing', (tester) async {
    final provider = ProductProvider(fakeApi());
    addTearDown(provider.dispose);
    await provider.loadProducts();

    provider.search('cal');
    await tester.pump(const Duration(milliseconds: 200));
    provider.search('calvin');
    await tester.pump(const Duration(milliseconds: 300));
    expect(provider.visibleProducts, hasLength(2));

    await tester.pump(const Duration(milliseconds: 100));
    expect(provider.visibleProducts.single.id, heels.id);
  });
}
