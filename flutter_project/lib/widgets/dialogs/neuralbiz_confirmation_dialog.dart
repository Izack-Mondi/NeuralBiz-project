import 'package:flutter/material.dart';

import '../../core/theme/NeuralBiz_colors.dart';
import '../../core/theme/NeuralBiz_typography.dart';
import '../buttons/NeuralBiz_danger_button.dart';

Future<bool?> showNeuralBizConfirmationDialog({
  required BuildContext context,
  required String title,
  String? message,
  String confirmLabel = 'Confirm',
  String cancelLabel = 'Cancel',
  VoidCallback? onConfirm,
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
          child: Text(cancelLabel, style: NeuralBizTypography.labelLarge.copyWith(color: NeuralBizColors.textSecondary)),
        ),
        NeuralBizDangerButton(
          label: confirmLabel,
          onPressed: () {
            onConfirm?.call();
            Navigator.of(context).pop(true);
          },
        ),
      ],
    ),
  );
}
