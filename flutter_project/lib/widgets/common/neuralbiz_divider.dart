import 'package:flutter/material.dart';

import '../../core/theme/neuralbiz_colors.dart';

class NeuralBizDivider extends StatelessWidget {
  const NeuralBizDivider({super.key, this.height = 1, this.color = NeuralBizColors.border});

  final double height;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Divider(height: height, thickness: height, color: color);
  }
}
