import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/animations/app_animations.dart';
import '../../../../core/utils/responsive.dart';
import '../../../../core/widgets/shopzone_button.dart';
import '../../../catalog/presentation/widgets/product_image.dart';
import '../../domain/models/home_hero_slide.dart';

/// Whether the hero carousel advances on its own.
///
/// Enabled in the app and disabled in widget tests so periodic timers never
/// keep the test binding alive.
final heroAutoplayEnabledProvider = Provider<bool>((Ref ref) => true);

/// Full-width promotional carousel shown at the top of the storefront home.
///
/// Supports swipe, pointer drag, arrow buttons on wide screens, dot
/// indicators, auto-advance (paused on hover or when reduced motion is
/// requested) and keeps every CTA connected to a real route.
class HeroCarousel extends ConsumerStatefulWidget {
  const HeroCarousel({
    super.key,
    required this.slides,
    this.autoPlayInterval = const Duration(seconds: 6),
  });

  /// Slides to rotate through.
  final List<HomeHeroSlide> slides;

  /// Time each slide stays visible before auto-advancing.
  final Duration autoPlayInterval;

  @override
  ConsumerState<HeroCarousel> createState() => _HeroCarouselState();
}

class _HeroCarouselState extends ConsumerState<HeroCarousel> {
  final PageController _controller = PageController();
  Timer? _timer;
  int _index = 0;
  bool _hovered = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncAutoplay();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _syncAutoplay() {
    _timer?.cancel();
    _timer = null;
    if (widget.slides.length < 2) return;
    if (!ref.read(heroAutoplayEnabledProvider)) return;
    if (_hovered || MediaQuery.disableAnimationsOf(context)) return;
    _timer = Timer.periodic(widget.autoPlayInterval, (_) {
      if (!mounted || !_controller.hasClients) return;
      _goTo((_index + 1) % widget.slides.length);
    });
  }

  void _goTo(int index) {
    if (!_controller.hasClients) return;
    final bool reduceMotion = MediaQuery.disableAnimationsOf(context);
    if (reduceMotion) {
      _controller.jumpToPage(index);
      return;
    }
    unawaited(
      _controller.animateToPage(
        index,
        duration: const Duration(milliseconds: 480),
        curve: AppCurves.carousel,
      ),
    );
  }

  void _handleHover(bool hovering) {
    if (_hovered == hovering) return;
    _hovered = hovering;
    _syncAutoplay();
  }

  @override
  Widget build(BuildContext context) {
    final List<HomeHeroSlide> slides = widget.slides;
    if (slides.isEmpty) return const SizedBox.shrink();

    final ScreenSize size = Responsive.sizeOf(context);
    final bool compact = size == ScreenSize.mobile;
    final double height = switch (size) {
      ScreenSize.mobile => 440,
      ScreenSize.tablet => 420,
      ScreenSize.laptop => 372,
      ScreenSize.desktop => 392,
    };
    final bool showArrows = !compact && slides.length > 1;

    return MouseRegion(
      onEnter: (_) => _handleHover(true),
      onExit: (_) => _handleHover(false),
      child: Semantics(
        container: true,
        label: 'Featured promotions',
        child: ClipRRect(
          borderRadius: AppRadius.lgAll,
          child: SizedBox(
            height: height,
            child: Stack(
              fit: StackFit.expand,
              children: [
                NotificationListener<ScrollNotification>(
                  onNotification: (ScrollNotification notification) {
                    // Manual drags reset the auto-advance timer.
                    if (notification is ScrollEndNotification) {
                      _syncAutoplay();
                    }
                    return false;
                  },
                  child: PageView.builder(
                    controller: _controller,
                    itemCount: slides.length,
                    onPageChanged: (int value) {
                      if (value != _index) setState(() => _index = value);
                    },
                    itemBuilder: (BuildContext context, int index) {
                      return _HeroSlideView(
                        key: ValueKey<String>(slides[index].id),
                        slide: slides[index],
                        compact: compact,
                      );
                    },
                  ),
                ),
                if (showArrows) ...[
                  Positioned(
                    left: AppSpacing.md,
                    top: 0,
                    bottom: 0,
                    child: Center(
                      child: _HeroArrowButton(
                        icon: Icons.chevron_left_rounded,
                        tooltip: 'Previous slide',
                        onTap: () =>
                            _goTo((_index - 1 + slides.length) % slides.length),
                      ),
                    ),
                  ),
                  Positioned(
                    right: AppSpacing.md,
                    top: 0,
                    bottom: 0,
                    child: Center(
                      child: _HeroArrowButton(
                        icon: Icons.chevron_right_rounded,
                        tooltip: 'Next slide',
                        onTap: () => _goTo((_index + 1) % slides.length),
                      ),
                    ),
                  ),
                ],
                if (slides.length > 1)
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: AppSpacing.md,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        for (int i = 0; i < slides.length; i++)
                          _HeroDot(
                            index: i,
                            selected: i == _index,
                            onTap: () => _goTo(i),
                          ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _HeroSlideView extends StatelessWidget {
  const _HeroSlideView({super.key, required this.slide, required this.compact});

  final HomeHeroSlide slide;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    final Color navy = slide.gradient.first;
    final Color far = slide.gradient.last;
    final String? secondaryLabel = slide.secondaryLabel;
    final String? secondaryRoute = slide.secondaryRoute;
    final String? badge = slide.badge;

    return Stack(
      fit: StackFit.expand,
      children: [
        Positioned.fill(
          child: ProductImage(
            url: slide.imageUrl,
            seed: slide.id,
            icon: Icons.shopping_bag_outlined,
            semanticLabel: '${slide.eyebrow} promotion',
          ),
        ),
        // Brand wash that keeps the copy readable over any photo.
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              colors: <Color>[
                navy,
                navy.withValues(alpha: compact ? 0.93 : 0.9),
                far.withValues(alpha: compact ? 0.62 : 0.28),
              ],
              stops: compact
                  ? const <double>[0, 0.5, 1]
                  : const <double>[0, 0.5, 1],
            ),
          ),
        ),
        // Gentle top glow and bottom vignette for depth.
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: <Color>[
                Colors.white.withValues(alpha: 0.07),
                Colors.transparent,
                Colors.black.withValues(alpha: 0.38),
              ],
              stops: const <double>[0, 0.35, 1],
            ),
          ),
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(
            compact ? AppSpacing.xxl : AppSpacing.huge + AppSpacing.md,
            compact ? AppSpacing.xxl : AppSpacing.xxxl,
            compact ? AppSpacing.xxl : AppSpacing.huge,
            compact ? AppSpacing.xxxl + AppSpacing.xs : AppSpacing.xxxl,
          ),
          child: Align(
            alignment: Alignment.centerLeft,
            child: LayoutBuilder(
              builder: (BuildContext context, BoxConstraints constraints) {
                // Fixed text column width keeps the wrapping predictable; the
                // FittedBox scales the whole block down uniformly if larger
                // system text or fallback font metrics ever outgrow the slide,
                // so the hero can never overflow or clip its call to action.
                final double maxWidth = compact ? 520 : 560;
                final double width = constraints.maxWidth < maxWidth
                    ? constraints.maxWidth
                    : maxWidth;
                return FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: SizedBox(
                    width: width,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Wrap(
                          spacing: AppSpacing.sm,
                          runSpacing: AppSpacing.sm,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.md,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.14),
                                borderRadius: AppRadius.pillAll,
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.22),
                                ),
                              ),
                              child: Text(
                                slide.eyebrow.toUpperCase(),
                                style: AppTypography.badge.copyWith(
                                  color: AppColors.accentYellow,
                                  letterSpacing: 1.1,
                                ),
                              ),
                            ),
                            if (badge != null)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: AppSpacing.md,
                                  vertical: 5,
                                ),
                                decoration: const BoxDecoration(
                                  color: AppColors.dealRed,
                                  borderRadius: AppRadius.pillAll,
                                ),
                                child: Text(
                                  badge,
                                  style: AppTypography.badge.copyWith(
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                          ],
                        ),
                        SizedBox(
                          height: compact ? AppSpacing.md : AppSpacing.lg,
                        ),
                        Text(
                          slide.title,
                          style:
                              (compact
                                      ? textTheme.displaySmall
                                      : textTheme.displayMedium)
                                  ?.copyWith(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w800,
                                    height: 1.12,
                                    letterSpacing: -0.6,
                                  ),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        Text(
                          slide.subtitle,
                          maxLines: compact ? 3 : 2,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.inter(
                            fontSize: compact ? 14.5 : 16,
                            height: 1.5,
                            color: Colors.white.withValues(alpha: 0.86),
                          ),
                        ),
                        SizedBox(
                          height: compact ? AppSpacing.xl : AppSpacing.xxl,
                        ),
                        Wrap(
                          spacing: AppSpacing.md,
                          runSpacing: AppSpacing.sm,
                          children: [
                            ShopZoneButton(
                              label: slide.primaryLabel,
                              trailingIcon: Icons.arrow_forward_rounded,
                              dense: compact,
                              onPressed: () => context.go(slide.primaryRoute),
                            ),
                            if (secondaryLabel != null &&
                                secondaryRoute != null)
                              ShopZoneButton(
                                label: secondaryLabel,
                                variant: ShopZoneButtonVariant.outline,
                                dense: compact,
                                onPressed: () => context.go(secondaryRoute),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}

class _HeroArrowButton extends StatelessWidget {
  const _HeroArrowButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: Colors.black.withValues(alpha: 0.34),
        shape: CircleBorder(
          side: BorderSide(color: Colors.white.withValues(alpha: 0.28)),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          customBorder: const CircleBorder(),
          mouseCursor: SystemMouseCursors.click,
          hoverColor: Colors.white.withValues(alpha: 0.14),
          child: SizedBox(
            width: 40,
            height: 40,
            child: Icon(icon, size: 26, color: Colors.white),
          ),
        ),
      ),
    );
  }
}

class _HeroDot extends StatelessWidget {
  const _HeroDot({
    required this.index,
    required this.selected,
    required this.onTap,
  });

  final int index;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: 'Go to slide ${index + 1}',
      child: Semantics(
        button: true,
        selected: selected,
        label: 'Go to slide ${index + 1}',
        excludeSemantics: true,
        child: InkWell(
          onTap: onTap,
          borderRadius: AppRadius.pillAll,
          mouseCursor: SystemMouseCursors.click,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
            child: AnimatedContainer(
              duration: MediaQuery.disableAnimationsOf(context)
                  ? Duration.zero
                  : AppDurations.medium,
              curve: AppCurves.standard,
              width: selected ? 26 : 9,
              height: 9,
              decoration: BoxDecoration(
                color: selected
                    ? AppColors.accentOrange
                    : Colors.white.withValues(alpha: 0.6),
                borderRadius: AppRadius.pillAll,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
