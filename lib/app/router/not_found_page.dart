import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/widgets/shopzone_button.dart';
import '../../core/widgets/shopzone_logo.dart';
import '../../shared/widgets/content_container.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import 'app_routes.dart';

/// Friendly fallback screen shown for unknown URLs.
class NotFoundPage extends StatelessWidget {
  const NotFoundPage({super.key, this.location});

  /// The path that could not be matched, when available.
  final String? location;

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    final String? requestedPath = location;

    return Scaffold(
      backgroundColor: AppColors.pageBackground,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.huge),
            child: ContentContainer(
              maxWidth: 720,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const ShopZoneLogo(size: 34),
                  const SizedBox(height: AppSpacing.xxxl),
                  Text('ERROR 404', style: AppTypography.eyebrow),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    'We could not find that page.',
                    textAlign: TextAlign.center,
                    style: textTheme.displaySmall,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    'The link may be broken, or the page may have moved. '
                    'Let us get you back to something worth shopping for.',
                    textAlign: TextAlign.center,
                    style: AppTypography.bodySecondary,
                  ),
                  if (requestedPath != null && requestedPath.isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.xl),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.md,
                        vertical: AppSpacing.sm,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: AppRadius.smAll,
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Text(
                        'Requested path: $requestedPath',
                        style: AppTypography.caption.copyWith(
                          fontFamily: 'monospace',
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: AppSpacing.xxl),
                  ShopZoneButton(
                    label: 'Back to ShopZone',
                    leadingIcon: Icons.home_outlined,
                    onPressed: () => context.go(AppRoutes.home),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
