import 'package:flutter/material.dart';

import '../../core/theme/neuralbiz_colors.dart';

Future<T?> showNeuralBizActionSheet<T>({
  required BuildContext context,
  required List<Widget> actions,
  String? title,
}) {
  return showModalBottomSheet<T>(
    context: context,
    backgroundColor: NeuralBizColors.backgroundSurface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (context) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (title != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(title, style: const TextStyle(color: NeuralBizColors.textPrimary)),
              ),
            ...actions,
          ],
        ),
      ),
    ),
  );
}
