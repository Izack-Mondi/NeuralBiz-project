import 'package:flutter/material.dart';

import '../../core/theme/neuralbiz_colors.dart';
import '../../core/theme/neuralbiz_motion.dart';
import '../../core/theme/neuralbiz_radius.dart';
import 'neuralbiz_pressable.dart';

class NeuralBizIconButton extends StatelessWidget {
  const NeuralBizIconButton({
    super.key,
    required this.icon,
    this.onPressed,
    this.size = 40,
    this.color,
  });

  final IconData icon;
  final VoidCallback? onPressed;
  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return NeuralBizPressable(
      enabled: onPressed != null,
      child: AnimatedContainer(
        duration: NeuralBizMotion.duration(context, NeuralBizMotion.fast),
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: color ?? NeuralBizColors.backgroundElevated,
          borderRadius: BorderRadius.circular(NeuralBizRadius.md),
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(NeuralBizRadius.md),
            onTap: onPressed,
            child: Center(child: Icon(icon, color: NeuralBizColors.textPrimary)),
          ),
        ),
      ),
    );
  }
}
