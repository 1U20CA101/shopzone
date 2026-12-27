import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../shared/widgets/section_header.dart';

/// Phase 1 showcase of the ShopZone colour palette and typography scale.
class DesignTokenGallery extends StatelessWidget {
  const DesignTokenGallery({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeader(
          title: 'Design tokens',
          subtitle: 'Colour and typography choices that keep every screen consistent.',
        ),
        const SizedBox(height: AppSpacing.lg),
        LayoutBuilder(
          builder: (BuildContext context, BoxConstraints constraints) {
            if (constraints.maxWidth >= 860) {
              return const Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: _PaletteCard()),
                  SizedBox(width: AppSpacing.xxl),
                  Expanded(child: _TypographyCard()),
                ],
              );
            }
            return const Column(
              children: [
                _PaletteCard(),
                SizedBox(height: AppSpacing.lg),
                _TypographyCard(),
              ],
            );
          },
        ),
      ],
    );
  }
}

class _PaletteCard extends StatelessWidget {
  const _PaletteCard();

  static const List<_Swatch> _swatches = <_Swatch>[
    _Swatch('Primary navy', AppColors.primaryNavy, '#131921'),
    _Swatch('Secondary navy', AppColors.secondaryNavy, '#232F3E'),
    _Swatch('Accent orange', AppColors.accentOrange, '#FF9900'),
    _Swatch('Accent yellow', AppColors.accentYellow, '#FFD814'),
    _Swatch('Background', AppColors.pageBackground, '#EAEDED'),
    _Swatch('Text primary', AppColors.textPrimary, '#0F1111'),
    _Swatch('Text secondary', AppColors.textSecondary, '#565959'),
    _Swatch('Success', AppColors.success, '#007600'),
    _Swatch('Error', AppColors.error, '#B12704'),
    _Swatch('Link', AppColors.link, '#007185'),
  ];

  @override
  Widget build(BuildContext context) {
    return _GalleryPanel(
      title: 'Brand palette',
      child: Wrap(
        spacing: AppSpacing.md,
        runSpacing: AppSpacing.lg,
        children: [
          for (final _Swatch swatch in _swatches)
            SizedBox(width: 96, child: _SwatchTile(swatch: swatch)),
        ],
      ),
    );
  }
}

class _Swatch {
  const _Swatch(this.name, this.color, this.hex);

  final String name;
  final Color color;
  final String hex;
}

class _SwatchTile extends StatelessWidget {
  const _SwatchTile({required this.swatch});

  final _Swatch swatch;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          height: 44,
          decoration: BoxDecoration(
            color: swatch.color,
            borderRadius: AppRadius.smAll,
            border: Border.all(color: const Color(0x1F0F1111)),
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          swatch.name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTypography.caption.copyWith(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 1),
        Text(swatch.hex, style: AppTypography.caption.copyWith(fontSize: 11)),
      ],
    );
  }
}

class _TypographyCard extends StatelessWidget {
  const _TypographyCard();

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;

    return _GalleryPanel(
      title: 'Type scale',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _TypeSample(
            label: 'Display · Inter ExtraBold',
            child: Text(
              'Shop smarter, every day.',
              style: textTheme.displaySmall,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          _TypeSample(
            label: 'Section heading · Inter Bold',
            child: Text("Today's deals", style: textTheme.headlineSmall),
          ),
          const SizedBox(height: AppSpacing.lg),
          _TypeSample(
            label: 'Body · Inter Regular',
            child: Text(
              'Thoughtful essentials across electronics, fashion, home and '
              'more — all in one practical storefront.',
              style: textTheme.bodyMedium?.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          _TypeSample(
            label: 'Label · Inter SemiBold',
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.lg,
                vertical: AppSpacing.sm + 2,
              ),
              decoration: const BoxDecoration(
                color: AppColors.accentYellow,
                borderRadius: AppRadius.mdAll,
              ),
              child: Text(
                'Add to cart',
                style: AppTypography.button.copyWith(
                  color: AppColors.textPrimary,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TypeSample extends StatelessWidget {
  const _TypeSample({required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTypography.caption.copyWith(
            fontWeight: FontWeight.w600,
            letterSpacing: 0.2,
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        child,
      ],
    );
  }
}

class _GalleryPanel extends StatelessWidget {
  const _GalleryPanel({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.xl),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.lgAll,
        border: Border.all(color: const Color(0x140F1111)),
        boxShadow: AppShadows.card,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: AppSpacing.lg),
          child,
        ],
      ),
    );
  }
}
