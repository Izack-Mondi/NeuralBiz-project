import 'package:flutter/material.dart';

import '../../core/theme/neuralbiz_colors.dart';
import '../../core/theme/neuralbiz_typography.dart';

class NeuralBizAppBar extends StatelessWidget implements PreferredSizeWidget {
  const NeuralBizAppBar({
    super.key,
    this.title,
    this.leading,
    this.actions,
    this.centerTitle = true,
  });

  final String? title;
  final Widget? leading;
  final List<Widget>? actions;
  final bool centerTitle;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: NeuralBizColors.background,
      surfaceTintColor: Colors.transparent,
      leading: leading,
      title: title != null ? Text(title!, style: NeuralBizTypography.titleMedium.copyWith(color: NeuralBizColors.textPrimary)) : null,
      centerTitle: centerTitle,
      actions: actions,
      elevation: 0,
    );
  }
}
