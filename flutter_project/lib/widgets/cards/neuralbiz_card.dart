import 'package:flutter/material.dart';

import '../../core/theme/neuralbiz_colors.dart';
import '../../core/theme/neuralbiz_radius.dart';
import '../../core/theme/neuralbiz_shadows.dart';
import '../../core/theme/neuralbiz_spacing.dart';
import '../common/neuralbiz_pressable.dart';

class NeuralBizCard extends StatelessWidget {
  const NeuralBizCard({
    super.key,
    required this.child,
    this.padding,
    this.margin,
    this.borderRadius,
    this.backgroundColor,
    this.border,
    this.elevation,
    this.onTap,
    this.borderColor,
  });

  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final BorderRadius? borderRadius;
  final Color? backgroundColor;
  final BoxBorder? border;
  final double? elevation;
  final VoidCallback? onTap;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    final radius = borderRadius ?? BorderRadius.circular(NeuralBizRadius.md);
    final cardPadding = padding ?? const EdgeInsets.all(NeuralBizSpacing.md);
    final cardBorder =
        border ??
        Border.all(
          color: (borderColor ?? NeuralBizColors.border).withValues(alpha: 0.8),
        );

    final body = Container(
      margin: margin,
      padding: cardPadding,
      decoration: BoxDecoration(
        color: backgroundColor ?? NeuralBizColors.backgroundSurface,
        borderRadius: radius,
        border: cardBorder,
        boxShadow: elevation != null && elevation! > 0
            ? NeuralBizShadows.card
            : null,
      ),
      child: child,
    );

    if (onTap == null) {
      return body;
    }

    return NeuralBizPressable(
      child: Material(
        color: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: radius),
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          splashColor: NeuralBizColors.brandPrimary.withValues(alpha: 0.12),
          highlightColor: NeuralBizColors.brandPrimary.withValues(alpha: 0.08),
          child: body,
        ),
      ),
    );
  }
}
