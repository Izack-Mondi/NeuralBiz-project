import 'package:flutter/material.dart';

import '../../core/theme/neuralbiz_colors.dart';
import '../cards/neuralbiz_card.dart';

Future<T?> showNeuralBizFilterSheet<T>({
  required BuildContext context,
  required Widget child,
}) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) => DraggableScrollableSheet(
      initialChildSize: 0.72,
      minChildSize: 0.4,
      maxChildSize: 0.9,
      builder: (context, scrollController) => Container(
        decoration: const BoxDecoration(
          color: NeuralBizColors.backgroundSurface,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: SingleChildScrollView(
          controller: scrollController,
          padding: const EdgeInsets.all(16),
          child: NeuralBizCard(child: child),
        ),
      ),
    ),
  );
}
