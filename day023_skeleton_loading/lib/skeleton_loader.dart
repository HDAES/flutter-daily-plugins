import 'package:flutter/material.dart';

/// The caller owns the loading state and supplies a matching placeholder.
class SkeletonLoader extends StatelessWidget {
  const SkeletonLoader({
    super.key,
    required this.loading,
    required this.placeholder,
    required this.child,
    this.loadingLabel = 'Loading content',
  });

  final bool loading;
  final Widget placeholder;
  final Widget child;
  final String loadingLabel;

  @override
  Widget build(BuildContext context) {
    if (!loading) return child;
    return Semantics(
      container: true,
      liveRegion: true,
      label: loadingLabel,
      child: ExcludeSemantics(
        child: IgnorePointer(child: _Shimmer(child: placeholder)),
      ),
    );
  }
}

/// Opaque shapes are painted by a shared ShaderMask.
class SkeletonBlock extends StatelessWidget {
  const SkeletonBlock({
    super.key,
    this.width,
    required this.height,
    this.radius = 6,
  });

  final double? width;
  final double height;
  final double radius;

  @override
  Widget build(BuildContext context) => SizedBox(
        width: width,
        height: height,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(radius),
          ),
        ),
      );
}

class _Shimmer extends StatefulWidget {
  const _Shimmer({required this.child});
  final Widget child;

  @override
  State<_Shimmer> createState() => _ShimmerState();
}

class _ShimmerState extends State<_Shimmer>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.stop();
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final base = colors.surfaceContainerHighest;
    final highlight = Color.lerp(base, colors.surface, 0.8)!;
    if (MediaQuery.disableAnimationsOf(context)) {
      return ColorFiltered(
        colorFilter: ColorFilter.mode(base, BlendMode.srcIn),
        child: widget.child,
      );
    }

    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: _controller,
        child: widget.child,
        builder: (context, child) {
          final offset = _controller.value * 4;
          return ShaderMask(
            blendMode: BlendMode.srcIn,
            shaderCallback: (bounds) => LinearGradient(
              begin: Alignment(-3 + offset, 0),
              end: Alignment(-1 + offset, 0),
              colors: [base, highlight, base],
            ).createShader(bounds),
            child: child,
          );
        },
      ),
    );
  }
}
