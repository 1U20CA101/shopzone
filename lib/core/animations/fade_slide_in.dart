import 'package:material_ui/material_ui.dart';

import 'app_animations.dart';

/// Fades and slides [child] into place on first build.
///
/// The delay is folded into a single animation with an [Interval] instead of a
/// [Timer], so the widget settles predictably in tests and disposes cleanly.
/// When the platform asks for reduced motion, the child renders immediately.
class FadeSlideIn extends StatefulWidget {
  const FadeSlideIn({
    super.key,
    required this.child,
    this.delay = Duration.zero,
    this.duration = AppDurations.slow,
    this.offset = const Offset(0, 24),
    this.curve = AppCurves.entrance,
  });

  /// Widget revealed by the animation.
  final Widget child;

  /// Time to wait before the reveal starts.
  final Duration delay;

  /// Length of the reveal once it starts.
  final Duration duration;

  /// Starting offset, expressed as a fraction of the child's size.
  final Offset offset;

  /// Easing curve applied to the slide.
  final Curve curve;

  @override
  State<FadeSlideIn> createState() => _FadeSlideInState();
}

class _FadeSlideInState extends State<FadeSlideIn>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _opacity;
  late final Animation<Offset> _slide;
  bool _started = false;

  @override
  void initState() {
    super.initState();
    final int totalMicros =
        widget.delay.inMicroseconds + widget.duration.inMicroseconds;
    _controller = AnimationController(
      vsync: this,
      duration: Duration(microseconds: totalMicros),
    );

    final double begin = totalMicros == 0
        ? 0
        : widget.delay.inMicroseconds / totalMicros;
    final double span = 1 - begin;

    _opacity = CurvedAnimation(
      parent: _controller,
      curve: Interval(begin, begin + span * 0.85, curve: Curves.easeOut),
    );
    _slide = Tween<Offset>(begin: widget.offset, end: Offset.zero).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Interval(begin, 1, curve: widget.curve),
      ),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;

    if (MediaQuery.disableAnimationsOf(context) ||
        _controller.duration == Duration.zero) {
      _controller.value = 1;
    } else {
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _opacity,
      child: SlideTransition(position: _slide, child: widget.child),
    );
  }
}
