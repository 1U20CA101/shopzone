import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../core/animations/app_animations.dart';
import '../../domain/models/delivery_location.dart';
import '../providers/navigation_providers.dart';
import 'category_drawer.dart';
import 'location_picker_dialog.dart';
import 'storefront_footer.dart';
import 'storefront_header.dart';

/// Page chrome shared by every storefront screen: the two-level header, the
/// page content, the footer and the slide-out department menu.
///
/// Content scrolls as one page (header included) and "Back to top" in the
/// footer smoothly returns to the start. Navigation callbacks are centralised
/// here so the header, drawer and footer never need direct router access.
class StorefrontLayout extends ConsumerStatefulWidget {
  const StorefrontLayout({super.key, required this.child});

  /// Page content placed between the header and the footer.
  final Widget child;

  @override
  ConsumerState<StorefrontLayout> createState() => _StorefrontLayoutState();
}

class _StorefrontLayoutState extends ConsumerState<StorefrontLayout> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _openMenu() {
    _scaffoldKey.currentState?.openDrawer();
  }

  void _closeMenu() {
    _scaffoldKey.currentState?.closeDrawer();
  }

  void _navigate(String location) {
    _closeMenu();
    context.go(location);
  }

  Future<void> _pickLocation() async {
    _closeMenu();
    final DeliveryLocation? selected = await LocationPickerDialog.show(context);
    if (selected == null || !mounted) return;
    ref.read(deliveryLocationProvider.notifier).select(selected);
  }

  void _scrollToTop() {
    if (!_scrollController.hasClients) return;
    final bool reduceMotion = MediaQuery.disableAnimationsOf(context);
    unawaited(
      _scrollController.animateTo(
        0,
        duration: reduceMotion ? Duration.zero : AppDurations.slow,
        curve: AppCurves.standard,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: AppColors.pageBackground,
      drawerScrimColor: const Color(0x8A000000),
      drawer: CategoryDrawer(
        onClose: _closeMenu,
        onNavigate: _navigate,
        onChangeLocation: _pickLocation,
      ),
      body: SingleChildScrollView(
        controller: _scrollController,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            StorefrontHeader(
              onOpenMenu: _openMenu,
              onNavigate: _navigate,
              onPickLocation: _pickLocation,
            ),
            widget.child,
            StorefrontFooter(onBackToTop: _scrollToTop, onNavigate: _navigate),
          ],
        ),
      ),
    );
  }
}
