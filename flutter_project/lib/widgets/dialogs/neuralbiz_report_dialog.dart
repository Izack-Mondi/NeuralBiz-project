import 'package:flutter/material.dart';

import '../../core/theme/neuralbiz_colors.dart';
import '../../core/theme/neuralbiz_typography.dart';
import '../buttons/neuralbiz_danger_button.dart';

Future<bool?> showNeuralBizReportDialog({
  required BuildContext context,
  required String title,
  String? message,
}) {
  return showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      backgroundColor: NeuralBizColors.backgroundSurface,
      title: Text(title, style: NeuralBizTypography.titleMedium.copyWith(color: NeuralBizColors.textPrimary)),
      content: message != null ? Text(message, style: NeuralBizTypography.bodyMedium.copyWith(color: NeuralBizColors.textSecondary)) : null,
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text('Cancel', style: NeuralBizTypography.labelLarge.copyWith(color: NeuralBizColors.textSecondary)),
        ),
        NeuralBizDangerButton(
          label: 'Report',
          onPressed: () => Navigator.of(context).pop(true),
        ),
      ],
    ),
  );
}
