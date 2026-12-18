# Sneaker Store

Flutter final project by **Aigerim Nurbekova**, Narxoz University.

The app started as the product page from my Lab 5. Now it is a small store:
products come from a real API, and the cart, bookmarks and theme are saved on
the device.

| Catalog | Product | Cart | Dark theme |
| --- | --- | --- | --- |
| ![Catalog](docs/catalog.png) | ![Product](docs/product.png) | ![Cart](docs/cart.png) | ![Dark theme](docs/dark.png) |

## Features

- Catalog from [DummyJSON](https://dummyjson.com/docs/products) with loading, error + Retry and success states
- Category chips, search with a 400 ms debounce, pull-to-refresh
- Product page with a photo carousel and a Hero animation
- Cart with a live badge on every store screen
- Bookmarks that open without internet
- Dark / light theme, loaded before the first frame
- Member card number in encrypted storage (Keychain / KeyStore)
- Deep link `narxoz://store/product/88`
- Custom app icon and splash screen

## Project structure

```
lib/
  models/      Product, CartItem
  services/    HTTP requests, secure storage
  providers/   ChangeNotifier stores: products, cart, bookmarks, theme
  screens/     home, product, cart, bookmarks, settings
  widgets/     reusable parts of the screens
  router.dart  GoRouter routes
  main.dart    loads saved data and starts the app
```

## Run

```bash
flutter pub get
flutter run
```

Tested with Flutter 3.47.7.

## Tests

```bash
flutter analyze
flutter test
```

The tests cover JSON parsing, the cart, restoring data after a restart, the
Retry button, deep links and overflow on small and large screens.

## Deep link

```bash
# iOS Simulator
xcrun simctl openurl booted "narxoz://store/product/88"

# Android
adb shell am start -a android.intent.action.VIEW -d "narxoz://store/product/88"
```
