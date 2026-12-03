import 'package:flutter/material.dart';

import '../../core/theme/neuralbiz_colors.dart';
import '../../core/theme/neuralbiz_motion.dart';
import '../../core/theme/neuralbiz_radius.dart';
import '../../core/theme/neuralbiz_typography.dart';
import '../common/neuralbiz_pressable.dart';

class NeuralBizTabBar extends StatelessWidget {
  const NeuralBizTabBar({
    super.key,
    required this.tabs,
    required this.selectedIndex,
    this.onTap,
  });

  final List<String> tabs;
  final int selectedIndex;
  final ValueChanged<int>? onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: NeuralBizColors.backgroundElevated,
        borderRadius: BorderRadius.circular(NeuralBizRadius.md),
      ),
      child: Row(
        children: List.generate(tabs.length, (index) {
          final selected = selectedIndex == index;
          return Expanded(
            child: NeuralBizPressable(
              enabled: onTap != null,
              child: GestureDetector(
                onTap: () => onTap?.call(index),
                child: AnimatedContainer(
                  duration: NeuralBizMotion.duration(
                    context,
                    NeuralBizMotion.standard,
                  ),
                  curve: NeuralBizMotion.curveStandard,
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  decoration: BoxDecoration(
                    color: selected
                        ? NeuralBizColors.brandPrimary
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(NeuralBizRadius.sm),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    tabs[index],
                    style: NeuralBizTypography.labelLarge.copyWith(
                      color: selected
                          ? Colors.white
                          : NeuralBizColors.textSecondary,
                    ),
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}
