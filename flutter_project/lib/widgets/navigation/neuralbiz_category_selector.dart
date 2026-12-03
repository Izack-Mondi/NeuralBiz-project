import 'package:flutter/material.dart';

import '../../core/theme/neuralbiz_colors.dart';
import '../../core/theme/neuralbiz_motion.dart';
import '../../core/theme/neuralbiz_radius.dart';
import '../../core/theme/neuralbiz_typography.dart';
import '../common/neuralbiz_pressable.dart';

class NeuralBizCategorySelector extends StatelessWidget {
  const NeuralBizCategorySelector({
    super.key,
    required this.items,
    required this.selected,
    this.onSelected,
  });

  final List<String> items;
  final String selected;
  final ValueChanged<String>? onSelected;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: items.map((item) {
          final isSelected = item == selected;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: NeuralBizPressable(
              enabled: onSelected != null,
              child: GestureDetector(
                onTap: () => onSelected?.call(item),
                child: AnimatedContainer(
                  duration: NeuralBizMotion.duration(
                    context,
                    NeuralBizMotion.standard,
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? NeuralBizColors.brandPrimary
                        : NeuralBizColors.backgroundElevated,
                    borderRadius: BorderRadius.circular(NeuralBizRadius.pill),
                    border: Border.all(
                      color: isSelected
                          ? Colors.transparent
                          : NeuralBizColors.border,
                    ),
                  ),
                  child: Text(
                    item,
                    style: NeuralBizTypography.labelLarge.copyWith(
                      color: isSelected
                          ? Colors.white
                          : NeuralBizColors.textSecondary,
                    ),
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
