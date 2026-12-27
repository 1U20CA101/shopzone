import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/widgets/shopzone_logo.dart';
import '../../domain/models/footer_section.dart';

const Color _footerText = Color(0xFFD5DBDB);
const Color _footerHoverBand = Color(0x14FFFFFF);

/// Brand block shown at the start of the footer.
class FooterBrand extends StatelessWidget {
  const FooterBrand({super.key, required this.locationLabel});

  /// Short label of the current delivery destination.
  final String locationLabel;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const ShopZoneLogo(size: 30, onDark: true),
        const SizedBox(height: AppSpacing.md),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 320),
          child: Text(
            'Fast search, fair prices and delivery you can track, across '
            'every department.',
            style: AppTypography.inter(
              fontSize: 13.5,
              height: 1.55,
              color: _footerText,
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.only(top: 1),
              child: Icon(
                Icons.location_on_outlined,
                size: 16,
                color: AppColors.accentYellow,
              ),
            ),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                'Delivering to $locationLabel',
                style: AppTypography.inter(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  height: 1.35,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// Text link used in the footer columns and the bottom bar.
class FooterLinkButton extends StatefulWidget {
  const FooterLinkButton({super.key, required this.label, required this.onTap});

  /// Visible link text.
  final String label;

  /// Navigation callback.
  final VoidCallback onTap;

  @override
  State<FooterLinkButton> createState() => _FooterLinkButtonState();
}

class _FooterLinkButtonState extends State<FooterLinkButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      link: true,
      child: InkWell(
        onTap: widget.onTap,
        onHover: (bool hovering) {
          if (hovering != _hovered) {
            setState(() => _hovered = hovering);
          }
        },
        mouseCursor: SystemMouseCursors.click,
        hoverColor: Colors.transparent,
        focusColor: _footerHoverBand,
        splashColor: const Color(0x33FFFFFF),
        highlightColor: Colors.transparent,
        borderRadius: const BorderRadius.all(Radius.circular(3)),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 5, horizontal: 2),
          child: Text(
            widget.label,
            style:
                AppTypography.inter(
                  fontSize: 13.5,
                  height: 1.35,
                  color: _hovered ? Colors.white : _footerText,
                ).copyWith(
                  decoration: _hovered
                      ? TextDecoration.underline
                      : TextDecoration.none,
                  decorationColor: Colors.white,
                ),
          ),
        ),
      ),
    );
  }
}

/// Footer link group laid out as a column for tablet and desktop footers.
class FooterLinkColumn extends StatelessWidget {
  const FooterLinkColumn({
    super.key,
    required this.section,
    required this.onNavigate,
  });

  /// Group to render.
  final FooterSection section;

  /// Navigation callback receiving the selected link path.
  final ValueChanged<String> onNavigate;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          section.title,
          style: AppTypography.inter(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            height: 1.3,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        for (final FooterLink link in section.links)
          FooterLinkButton(
            label: link.label,
            onTap: () => onNavigate(link.path),
          ),
      ],
    );
  }
}

/// Collapsible footer link group used on phones to keep the footer compact.
class FooterAccordionSection extends StatefulWidget {
  const FooterAccordionSection({
    super.key,
    required this.section,
    required this.onNavigate,
  });

  /// Group to render.
  final FooterSection section;

  /// Navigation callback receiving the selected link path.
  final ValueChanged<String> onNavigate;

  @override
  State<FooterAccordionSection> createState() => _FooterAccordionSectionState();
}

class _FooterAccordionSectionState extends State<FooterAccordionSection> {
  bool _expanded = false;

  void _toggle() {
    setState(() => _expanded = !_expanded);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          button: true,
          label: '${widget.section.title} links',
          excludeSemantics: true,
          child: InkWell(
            onTap: _toggle,
            mouseCursor: SystemMouseCursors.click,
            hoverColor: _footerHoverBand,
            focusColor: _footerHoverBand,
            splashColor: const Color(0x26FFFFFF),
            highlightColor: Colors.transparent,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 14),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      widget.section.title,
                      style: AppTypography.inter(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        height: 1.3,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  AnimatedRotation(
                    turns: _expanded ? 0.125 : 0,
                    duration: const Duration(milliseconds: 180),
                    curve: Curves.easeOut,
                    child: const Icon(
                      Icons.add_rounded,
                      size: 22,
                      color: Colors.white70,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        AnimatedCrossFade(
          firstChild: const SizedBox(width: double.infinity, height: 0),
          secondChild: Padding(
            padding: const EdgeInsets.only(left: AppSpacing.xs),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final FooterLink link in widget.section.links)
                  FooterLinkButton(
                    label: link.label,
                    onTap: () => widget.onNavigate(link.path),
                  ),
                const SizedBox(height: AppSpacing.sm),
              ],
            ),
          ),
          crossFadeState: _expanded
              ? CrossFadeState.showSecond
              : CrossFadeState.showFirst,
          duration: const Duration(milliseconds: 180),
          sizeCurve: Curves.easeOutCubic,
          alignment: Alignment.topLeft,
        ),
        const Divider(height: 1, thickness: 1, color: Color(0x1FFFFFFF)),
      ],
    );
  }
}
