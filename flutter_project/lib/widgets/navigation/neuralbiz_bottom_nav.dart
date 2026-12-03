import 'package:flutter/material.dart';

import '../../core/theme/neuralbiz_colors.dart';
import '../../core/theme/neuralbiz_motion.dart';
import '../../core/theme/neuralbiz_typography.dart';

class NeuralBizBottomNavItem {
  const NeuralBizBottomNavItem({
    required this.icon,
    required this.label,
    this.activeIcon,
  });

  final IconData icon;
  final IconData? activeIcon;
  final String label;
}

class NeuralBizBottomNav extends StatelessWidget {
  const NeuralBizBottomNav({
    super.key,
    required this.items,
    required this.currentIndex,
    this.onTap,
  });

  final List<NeuralBizBottomNavItem> items;
  final int currentIndex;
  final ValueChanged<int>? onTap;

  @override
  Widget build(BuildContext context) {
    return BottomNavigationBar(
      currentIndex: currentIndex,
      onTap: onTap,
      backgroundColor: NeuralBizColors.backgroundSurface,
      selectedItemColor: NeuralBizColors.brandPrimary,
      unselectedItemColor: NeuralBizColors.textSecondary,
      type: BottomNavigationBarType.fixed,
      selectedLabelStyle: NeuralBizTypography.labelMedium,
      unselectedLabelStyle: NeuralBizTypography.labelMedium,
      items: items
          .map(
            (item) => BottomNavigationBarItem(
              icon: AnimatedSwitcher(
                duration: NeuralBizMotion.duration(context, NeuralBizMotion.fast),
                switchInCurve: NeuralBizMotion.curveStandard,
                switchOutCurve: NeuralBizMotion.curveReverse,
                child: Icon(
                  currentIndex == items.indexOf(item)
                      ? (item.activeIcon ?? item.icon)
                      : item.icon,
                  key: ValueKey<bool>(currentIndex == items.indexOf(item)),
                ),
              ),
              label: item.label,
            ),
          )
          .toList(),
    );
  }
}
