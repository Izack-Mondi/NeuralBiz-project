import 'package:flutter/material.dart';

import '../../core/theme/neuralbiz_colors.dart';
import '../../core/theme/neuralbiz_motion.dart';

class NeuralBizShimmer extends StatefulWidget {
  const NeuralBizShimmer({
    super.key,
    this.width,
    this.height = 16,
    this.borderRadius = 8,
  });

  final double? width;
  final double height;
  final double borderRadius;

  @override
  State<NeuralBizShimmer> createState() => _NeuralBizShimmerState();
}

class _NeuralBizShimmerState extends State<NeuralBizShimmer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: NeuralBizMotion.emphasis,
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.of(context).disableAnimations) {
      _controller.stop();
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) => ShaderMask(
        blendMode: BlendMode.srcATop,
        shaderCallback: (bounds) {
          final offset = (_controller.value * 2) - 1;
          return LinearGradient(
            begin: Alignment(offset - 1, 0),
            end: Alignment(offset + 1, 0),
            colors: const [
              NeuralBizColors.backgroundElevated,
              NeuralBizColors.border,
              NeuralBizColors.backgroundElevated,
            ],
          ).createShader(bounds);
        },
        child: child,
      ),
      child: Container(
        width: widget.width,
        height: widget.height,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(widget.borderRadius),
          color: NeuralBizColors.backgroundElevated,
        ),
      ),
    );
  }
}
