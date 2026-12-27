import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shopzone/app/theme/app_colors.dart';
import 'package:shopzone/app/theme/app_theme.dart';
import 'package:shopzone/app/theme/app_typography.dart';
import 'package:shopzone/core/animations/fade_slide_in.dart';
import 'package:shopzone/core/widgets/shimmer_box.dart';
import 'package:shopzone/core/widgets/shopzone_button.dart';
import 'package:shopzone/shared/widgets/price_tag.dart';
import 'package:shopzone/shared/widgets/rating_stars.dart';
import 'package:shopzone/shared/widgets/section_header.dart';

Widget _host(Widget child) {
  return MaterialApp(
    theme: AppTheme.light,
    home: Scaffold(body: Center(child: child)),
  );
}

/// Lets bundled Google Fonts finish loading for real, so no font callback
/// outlives the test that triggered it.
Future<void> _flushFonts(WidgetTester tester) {
  return tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 150)),
  );
}

/// Flushes font loading and settles any finite animations.
Future<void> _settleFonts(WidgetTester tester) async {
  await _flushFonts(tester);
  await tester.pumpAndSettle();
}

void main() {
  group('RatingStars', () {
    testWidgets('shows value and compact review count', (
      WidgetTester tester,
    ) async {
      final SemanticsHandle semantics = tester.ensureSemantics();

      await tester.pumpWidget(
        _host(
          const RatingStars(
            rating: 4.6,
            size: 20,
            reviewCount: 1284,
            showValue: true,
          ),
        ),
      );

      await _settleFonts(tester);

      expect(find.text('4.6'), findsOneWidget);
      expect(find.text('(1.3K)'), findsOneWidget);
      expect(
        find.bySemanticsLabel('Rated 4.6 out of 5 from 1284 reviews'),
        findsOneWidget,
      );

      semantics.dispose();
    });

    testWidgets('clamps ratings outside 0–5', (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(const RatingStars(rating: 9, showValue: true)),
      );
      await _settleFonts(tester);
      expect(find.text('5.0'), findsOneWidget);

      await tester.pumpWidget(
        _host(const RatingStars(rating: -2, showValue: true)),
      );
      await _settleFonts(tester);
      expect(find.text('0.0'), findsOneWidget);
    });
  });

  group('PriceTag', () {
    testWidgets('renders price, strike-through original, badge and savings', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        _host(
          const PriceTag(
            price: 129.99,
            originalPrice: 179.99,
            showSavings: true,
          ),
        ),
      );

      await _settleFonts(tester);

      expect(find.text('\$129.99'), findsOneWidget);
      expect(find.text('\$179.99'), findsOneWidget);
      expect(find.text('-28%'), findsOneWidget);
      expect(find.text('You save \$50.00'), findsOneWidget);
    });

    testWidgets('omits discount chrome when there is no discount', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        _host(const PriceTag(price: 50, originalPrice: 40, showSavings: true)),
      );

      await _settleFonts(tester);

      expect(find.text('\$50.00'), findsOneWidget);
      expect(find.text('\$40.00'), findsNothing);
      expect(find.textContaining('%'), findsNothing);
      expect(find.textContaining('You save'), findsNothing);
    });
  });

  group('ShopZoneButton', () {
    testWidgets('invokes its callback when enabled', (
      WidgetTester tester,
    ) async {
      bool pressed = false;
      await tester.pumpWidget(
        _host(
          ShopZoneButton(
            label: 'Add to cart',
            leadingIcon: Icons.add_shopping_cart_rounded,
            onPressed: () => pressed = true,
          ),
        ),
      );

      await _settleFonts(tester);

      await tester.tap(find.text('Add to cart'));
      await tester.pump();
      expect(pressed, isTrue);
    });

    testWidgets('does not invoke its callback when disabled', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        _host(const ShopZoneButton(label: 'Disabled action')),
      );

      await _settleFonts(tester);

      await tester.tap(find.text('Disabled action'));
      await tester.pump();
      expect(tester.takeException(), isNull);
    });

    testWidgets('shows a spinner and hides the label while loading', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        _host(const ShopZoneButton(label: 'Placing order', isLoading: true)),
      );
      await _flushFonts(tester);
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.text('Placing order'), findsNothing);

      // Dispose the spinner's repeating animation before the test ends.
      await tester.pumpWidget(const SizedBox.shrink());
    });
  });

  group('SectionHeader', () {
    testWidgets('renders an action only when it has a handler', (
      WidgetTester tester,
    ) async {
      bool tapped = false;
      await tester.pumpWidget(
        _host(
          SectionHeader(
            title: "Today's deals",
            subtitle: 'Hand-picked offers',
            actionLabel: 'See all',
            onAction: () => tapped = true,
          ),
        ),
      );

      await _settleFonts(tester);

      expect(find.text("Today's deals"), findsOneWidget);
      expect(find.text('Hand-picked offers'), findsOneWidget);
      await tester.tap(find.text('See all'));
      await tester.pump();
      expect(tapped, isTrue);

      await tester.pumpWidget(
        _host(
          const SectionHeader(title: 'Best sellers', actionLabel: 'See all'),
        ),
      );
      await _settleFonts(tester);
      expect(find.text('Best sellers'), findsOneWidget);
      expect(find.text('See all'), findsNothing);
    });
  });

  group('ShimmerBox', () {
    testWidgets('renders a placeholder without exceptions', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(_host(const ShimmerBox(width: 160, height: 20)));
      await _flushFonts(tester);
      await tester.pump(const Duration(milliseconds: 300));
      expect(tester.takeException(), isNull);
      expect(find.byType(ShimmerBox), findsOneWidget);

      // Remove the repeating shimmer animation before the test ends.
      await tester.pumpWidget(const SizedBox.shrink());
    });
  });

  group('FadeSlideIn', () {
    testWidgets('reveals its child over time by default', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        _host(const FadeSlideIn(child: Text('Reveal me'))),
      );
      await _flushFonts(tester);
      await tester.pump();

      final Finder fade = find.descendant(
        of: find.byType(FadeSlideIn),
        matching: find.byType(FadeTransition),
      );
      FadeTransition transition = tester.widget<FadeTransition>(fade);
      expect(transition.opacity.value, lessThan(1));

      await tester.pumpAndSettle();
      transition = tester.widget<FadeTransition>(fade);
      expect(transition.opacity.value, 1);
      expect(find.text('Reveal me'), findsOneWidget);
    });

    testWidgets('renders immediately when animations are disabled', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: const MediaQuery(
            data: MediaQueryData(size: Size(800, 600), disableAnimations: true),
            child: Scaffold(
              body: Center(child: FadeSlideIn(child: Text('Reduced'))),
            ),
          ),
        ),
      );
      await _settleFonts(tester);

      final Finder fade = find.descendant(
        of: find.byType(FadeSlideIn),
        matching: find.byType(FadeTransition),
      );
      final FadeTransition transition = tester.widget<FadeTransition>(fade);
      expect(transition.opacity.value, 1);
      expect(find.text('Reduced'), findsOneWidget);
    });
  });

  group('AppTheme', () {
    test('uses the ShopZone palette and Material 3', () {
      final ThemeData theme = AppTheme.light;
      expect(theme.useMaterial3, isTrue);
      expect(theme.scaffoldBackgroundColor, AppColors.pageBackground);
      expect(theme.colorScheme.primary, AppColors.accentOrange);
      expect(theme.colorScheme.secondary, AppColors.secondaryNavy);
      expect(theme.colorScheme.error, AppColors.error);
      // Google Fonts names each weighted face `<family>_<weight>`, e.g.
      // `Inter_regular`, and resolves the bundled TTFs from assets/google_fonts.
      expect(
        theme.textTheme.bodyMedium?.fontFamily,
        startsWith(AppTypography.fontFamily),
      );
      expect(theme.textTheme.displayLarge?.fontWeight, FontWeight.w800);
    });
  });
}
