# ShopZone

ShopZone is an Amazon-inspired, multi-category e-commerce storefront built with
Flutter Web. It is an original brand: no third-party logos, names or assets are
used, and the shopping flow (search, departments, delivery location, cart,
wishlist, checkout and orders) is designed around practical storefront UX.

## Status

The app is being built in 8 phases:

| Phase | Scope | Status |
| --- | --- | --- |
| 1 | Project setup, theme, routing, shared widgets | Done |
| 2 | Storefront shell: two-level header, search bar, department drawer, responsive layouts, footer | Done |
| 3 | Catalog models, mock data, home page, hero carousel, product cards | Next |
| 4 | Listing, filters, search results, sorting, product details | Pending |
| 5 | Cart, wishlist and persistence | Pending |
| 6 | Authentication, profile and addresses | Pending |
| 7 | Checkout, mock payments, orders and tracking | Pending |
| 8 | Polish, animations, responsive QA, tests and production build | Pending |

Routes that are linked from the storefront chrome but belong to a later phase
render a branded section preview so every link already works. The home page is
currently a Phase 2 preview of the design system inside the real storefront
shell and will be replaced in Phase 3.

## Tech stack

- Flutter Web (stable channel) with Dart null safety
- Material 3 via `package:material_ui/material_ui.dart`
- Riverpod for state management
- GoRouter for routing
- Dio for HTTP, with a mock-data-first approach
- SharedPreferences for local persistence
- Google Fonts (bundled Inter) and supporting UI packages

## Getting started

Dependencies and config:

```powershell
flutter pub get
```

Run in debug mode using the development config:

```powershell
flutter run -d chrome --dart-define-from-file=config/dev.json
```

Build a release bundle:

```powershell
flutter build web --release --dart-define-from-file=config/dev.json
```

Configuration lives in `config/dev.json` and `config/prod.json`. Values are
injected at build time (`API_BASE_URL`, `USE_MOCK_DATA`, `PRODUCTION`); no
secrets are stored in source.

## Quality checks

```powershell
dart format lib test
flutter analyze --no-pub
flutter test --no-pub
```

## Project structure

```
lib/
  app/            app shell, theme tokens, router and route previews
  core/           API client, storage, animations, responsive helpers, shared widgets
  features/
    home/         landing page (Phase 2 preview, replaced in Phase 3)
    navigation/   delivery location, departments, header, drawer, footer, layout
    search/       recent searches and search preview page
  shared/         reusable content and commerce widgets
test/             unit and widget tests
config/           environment configuration files
assets/           bundled fonts (Inter) and their licence
tool/             helper scripts
```

## Notes

- Inter is bundled under `assets/google_fonts/` with its OFL licence, so the
  app never fetches fonts at runtime.
- Local preferences are stored through `StorageService`; delivery location,
  recent searches, cart and wishlist keys are defined in `StorageKeys`.
