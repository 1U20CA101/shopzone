import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/widgets/hover_tappable.dart';
import '../../../../features/search/presentation/providers/recent_searches_provider.dart';
import '../../domain/models/nav_department.dart';
import '../providers/navigation_providers.dart';

/// Storefront search bar with a department picker, text field and submit
/// button.
///
/// Submitting a query records it in recent searches and navigates to the
/// search results route. Submitting with an empty query and a chosen
/// department browses that department instead, while an empty query with no
/// department keeps focus on the field and explains what to do.
class NavSearchBar extends ConsumerStatefulWidget {
  const NavSearchBar({super.key, this.compact = false});

  /// Uses shorter hints and tighter segments for phone and tablet layouts.
  final bool compact;

  @override
  ConsumerState<NavSearchBar> createState() => _NavSearchBarState();
}

class _NavSearchBarState extends ConsumerState<NavSearchBar> {
  static const Color _segmentColor = Color(0xFFE9ECEC);
  static const Color _hintColor = Color(0xFF6B7070);

  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode(debugLabel: 'storefront-search');

  String? _departmentId;
  bool _hasText = false;
  bool _isFocused = false;
  String _lastRouteQuery = '';
  String _lastRouteCategory = '';

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(_handleFocusChanged);
    _controller.addListener(_handleTextChanged);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    // Mirror the active search so landing on `/search?q=...&category=...`,
    // following a recent-search chip or moving between departments keeps the
    // bar in sync. Only re-apply when the route values actually changed so
    // in-progress typing is never overwritten.
    final GoRouterState routerState = GoRouterState.of(context);
    final String? rawCategory =
        routerState.uri.queryParameters['category'] ??
        routerState.pathParameters['categoryId'];
    final String category =
        rawCategory != null && navDepartmentById(rawCategory) != null
        ? rawCategory
        : '';
    final String query = routerState.uri.queryParameters['q']?.trim() ?? '';
    if (query == _lastRouteQuery && category == _lastRouteCategory) return;
    _lastRouteQuery = query;
    _lastRouteCategory = category;

    _departmentId = category.isEmpty ? null : category;
    // Update the text-filled flag before touching the controller so its
    // listener does not call setState during dependency resolution.
    _hasText = query.isNotEmpty;
    if (query.isEmpty) {
      _controller.clear();
    } else {
      _controller.text = query;
    }
  }

  @override
  void dispose() {
    _controller.removeListener(_handleTextChanged);
    _focusNode.removeListener(_handleFocusChanged);
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _handleFocusChanged() {
    final bool focused = _focusNode.hasFocus;
    if (focused != _isFocused && mounted) {
      setState(() => _isFocused = focused);
    }
  }

  void _handleTextChanged() {
    final bool hasText = _controller.text.isNotEmpty;
    if (hasText != _hasText && mounted) {
      setState(() => _hasText = hasText);
    }
  }

  NavDepartment? _departmentIn(List<NavDepartment> departments) {
    for (final NavDepartment department in departments) {
      if (department.id == _departmentId) return department;
    }
    return null;
  }

  void _selectDepartment(String value) {
    setState(() => _departmentId = value.isEmpty ? null : value);
  }

  void _clearQuery() {
    _controller.clear();
    _focusNode.requestFocus();
  }

  void _submit() {
    final String query = _controller.text.trim();
    final NavDepartment? department = _departmentIn(
      ref.read(navDepartmentsProvider),
    );

    if (query.isEmpty) {
      if (department != null) {
        context.go(AppRoutes.category(department.id));
        return;
      }
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('Type a product, brand or category to search.'),
            duration: Duration(milliseconds: 2200),
          ),
        );
      _focusNode.requestFocus();
      return;
    }

    ref.read(recentSearchesProvider.notifier).add(query);
    context.go(
      AppRoutes.searchResults(query: query, categoryId: department?.id),
    );
  }

  @override
  Widget build(BuildContext context) {
    final List<NavDepartment> departments = ref.watch(navDepartmentsProvider);
    final NavDepartment? selected = _departmentIn(departments);

    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final double maxWidth = constraints.maxWidth;
        final bool showLongHint = maxWidth >= 520;
        final double segmentMaxWidth = widget.compact
            ? (maxWidth < 340 ? 92 : (maxWidth < 420 ? 122 : 136))
            : 152;

        return Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: _isFocused ? AppColors.accentOrange : Colors.transparent,
              width: 2,
            ),
          ),
          padding: const EdgeInsets.all(2),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: Row(
              children: [
                Material(
                  color: _segmentColor,
                  child: PopupMenuButton<String>(
                    key: const Key('nav-search-department'),
                    tooltip: 'Search in department',
                    padding: EdgeInsets.zero,
                    position: PopupMenuPosition.under,
                    offset: const Offset(0, 6),
                    color: AppColors.surface,
                    elevation: 8,
                    shape: const RoundedRectangleBorder(
                      borderRadius: AppRadius.mdAll,
                      side: BorderSide(color: AppColors.border),
                    ),
                    constraints: const BoxConstraints(
                      minWidth: 232,
                      maxWidth: 280,
                    ),
                    onSelected: _selectDepartment,
                    itemBuilder: (BuildContext context) =>
                        <PopupMenuEntry<String>>[
                          _departmentItem(
                            value: '',
                            label: 'All departments',
                            icon: Icons.apps_rounded,
                            selected: _departmentId == null,
                          ),
                          for (final NavDepartment department in departments)
                            _departmentItem(
                              value: department.id,
                              label: department.label,
                              icon: department.icon,
                              selected: department.id == _departmentId,
                            ),
                        ],
                    child: ConstrainedBox(
                      constraints: BoxConstraints(maxWidth: segmentMaxWidth),
                      child: SizedBox(
                        height: 40,
                        child: Padding(
                          padding: const EdgeInsets.only(left: 12, right: 4),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Flexible(
                                child: Text(
                                  selected?.label ?? 'All',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTypography.inter(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w500,
                                    height: 1.2,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 2),
                              const Icon(
                                Icons.arrow_drop_down_rounded,
                                size: 20,
                                color: AppColors.textPrimary,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(
                  width: 1,
                  height: 40,
                  child: ColoredBox(color: AppColors.border),
                ),
                Expanded(
                  child: ColoredBox(
                    color: AppColors.surface,
                    child: SizedBox(
                      height: 40,
                      child: TextField(
                        key: const Key('nav-search-field'),
                        controller: _controller,
                        focusNode: _focusNode,
                        textInputAction: TextInputAction.search,
                        onSubmitted: (_) => _submit(),
                        cursorColor: AppColors.textPrimary,
                        style: AppTypography.inter(fontSize: 15, height: 1.2),
                        decoration: InputDecoration(
                          filled: false,
                          isDense: true,
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          disabledBorder: InputBorder.none,
                          errorBorder: InputBorder.none,
                          focusedErrorBorder: InputBorder.none,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.md,
                            vertical: 10,
                          ),
                          hintText: showLongHint
                              ? 'Search ShopZone for products, brands and more'
                              : 'Search ShopZone',
                          hintMaxLines: 1,
                          hintStyle: AppTypography.inter(
                            fontSize: 14.5,
                            height: 1.2,
                            color: _hintColor,
                          ),
                          suffixIcon: _hasText
                              ? _ClearQueryButton(onPressed: _clearQuery)
                              : null,
                          suffixIconConstraints: const BoxConstraints(
                            minWidth: 38,
                            minHeight: 38,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                _SubmitButton(onPressed: _submit, compact: widget.compact),
              ],
            ),
          ),
        );
      },
    );
  }

  PopupMenuItem<String> _departmentItem({
    required String value,
    required String label,
    required IconData icon,
    required bool selected,
  }) {
    return PopupMenuItem<String>(
      value: value,
      height: 42,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      child: Row(
        children: [
          Icon(
            icon,
            size: 18,
            color: selected ? AppColors.accentText : AppColors.textSecondary,
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.inter(
                fontSize: 13.5,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                color: AppColors.textPrimary,
              ),
            ),
          ),
          if (selected)
            const Icon(
              Icons.check_rounded,
              size: 18,
              color: AppColors.accentText,
            ),
        ],
      ),
    );
  }
}

class _ClearQueryButton extends StatelessWidget {
  const _ClearQueryButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: 'Clear search',
      child: Padding(
        padding: const EdgeInsets.only(right: 4),
        child: HoverTappable(
          onTap: onPressed,
          borderRadius: AppRadius.pillAll,
          hoverColor: const Color(0xFFEDF0F0),
          splashColor: const Color(0x1F0F1111),
          semanticLabel: 'Clear search',
          child: const SizedBox(
            width: 28,
            height: 28,
            child: Icon(
              Icons.close_rounded,
              size: 18,
              color: AppColors.textSecondary,
            ),
          ),
        ),
      ),
    );
  }
}

class _SubmitButton extends StatelessWidget {
  const _SubmitButton({required this.onPressed, required this.compact});

  final VoidCallback onPressed;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: 'Search',
      child: HoverTappable(
        onTap: onPressed,
        color: AppColors.accentOrange,
        hoverColor: const Color(0xFFFFAD33),
        splashColor: const Color(0x260F1111),
        semanticLabel: 'Search',
        child: SizedBox(
          width: compact ? 46 : 50,
          height: 40,
          child: const Icon(
            Icons.search_rounded,
            size: 24,
            color: AppColors.textPrimary,
          ),
        ),
      ),
    );
  }
}
