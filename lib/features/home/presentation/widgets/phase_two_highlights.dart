import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../shared/widgets/section_header.dart';

class _Highlight {
  const _Highlight({
    required this.icon,
    required this.title,
    required this.body,
  });

  final IconData icon;
  final String title;
  final String body;
}

/// Summary of what the Phase 2 storefront shell adds, shown on the temporary
/// home preview so reviewers can see the new surface area at a glance.
class PhaseTwoHighlights extends StatelessWidget {
  const PhaseTwoHighlights({super.key});

  static const List<_Highlight> _items = <_Highlight>[
    _Highlight(
      icon: Icons.search_rounded,
      title: 'Find it fast',
      body:
          'Search by keyword from any page and narrow the hunt to a single '
          'department when you want to focus.',
    ),
    _Highlight(
      icon: Icons.grid_view_rounded,
      title: 'Shop by department',
      body:
          'Open the slide-out menu or pick a category from the search bar to '
          'browse every aisle, from electronics to grocery.',
    ),
    _Highlight(
      icon: Icons.location_on_outlined,
      title: 'Deliver where you are',
      body:
          'Pick a delivery location from the header. ShopZone remembers it on '
          'this device for your next visit.',
    ),
    _Highlight(
      icon: Icons.arrow_upward_rounded,
      title: 'Never lose your place',
      body:
          'Every header, drawer and footer link is live, and "Back to top" '
          'returns you to the start of the page in one click.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeader(
          title: 'Storefront shell, Phase 2',
          subtitle:
              'The two-level header, search, department drawer and footer are '
              'live on every screen. Try them from the top of the page.',
        ),
        const SizedBox(height: AppSpacing.lg),
        LayoutBuilder(
          builder: (BuildContext context, BoxConstraints constraints) {
            final double width = constraints.maxWidth;
            final int columns = width >= 1060 ? 4 : (width >= 620 ? 2 : 1);
            return _HighlightGrid(items: _items, columns: columns);
          },
        ),
      ],
    );
  }
}

class _HighlightGrid extends StatelessWidget {
  const _HighlightGrid({required this.items, required this.columns});

  final List<_Highlight> items;
  final int columns;

  @override
  Widget build(BuildContext context) {
    final List<Widget> rows = <Widget>[];
    for (int start = 0; start < items.length; start += columns) {
      final int end = (start + columns).clamp(0, items.length);
      final List<_Highlight> slice = items.sublist(start, end);
      rows.add(
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              for (int column = 0; column < columns; column++) ...<Widget>[
                if (column > 0) const SizedBox(width: AppSpacing.lg),
                Expanded(
                  child: column < slice.length
                      ? _HighlightCard(item: slice[column])
                      : const SizedBox.shrink(),
                ),
              ],
            ],
          ),
        ),
      );
    }

    return Column(
      children: <Widget>[
        for (int row = 0; row < rows.length; row++) ...<Widget>[
          if (row > 0) const SizedBox(height: AppSpacing.lg),
          rows[row],
        ],
      ],
    );
  }
}

class _HighlightCard extends StatelessWidget {
  const _HighlightCard({required this.item});

  final _Highlight item;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.xl),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.mdAll,
        border: Border.all(color: AppColors.border),
        boxShadow: AppShadows.card,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: const BoxDecoration(
              color: AppColors.accentSoft,
              borderRadius: AppRadius.mdAll,
            ),
            child: Icon(item.icon, size: 21, color: AppColors.accentText),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(item.title, style: AppTypography.textTheme.titleMedium),
          const SizedBox(height: AppSpacing.xs),
          Text(
            item.body,
            style: AppTypography.bodySecondary.copyWith(fontSize: 13.5),
          ),
        ],
      ),
    );
  }
}
