import 'package:flutter/material.dart';

import '../../core/theme/neuralbiz_colors.dart';
import '../../core/theme/neuralbiz_typography.dart';

class NeuralBizErrorState extends StatelessWidget {
  const NeuralBizErrorState({
    super.key,
    required this.title,
    this.message,
    this.technicalCode,
    this.onRetry,
    this.retryLabel = 'Retry',
  });

  final String title;
  final String? message;
  final String? technicalCode;
  final VoidCallback? onRetry;
  final String retryLabel;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline_rounded, size: 46, color: NeuralBizColors.danger),
            const SizedBox(height: 12),
            Text(
              title,
              textAlign: TextAlign.center,
              style: NeuralBizTypography.titleMedium.copyWith(
                color: NeuralBizColors.textPrimary,
              ),
            ),
            if (message != null && message!.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                message!,
                textAlign: TextAlign.center,
                style: NeuralBizTypography.bodyMedium.copyWith(
                  color: NeuralBizColors.textSecondary,
                ),
              ),
            ],
            if (technicalCode != null && technicalCode!.isNotEmpty) ...[
              const SizedBox(height: 5),
              Text(
                technicalCode!,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: NeuralBizColors.textMuted,
                  fontSize: 11,
                ),
              ),
            ],
            if (onRetry != null) ...[
              const SizedBox(height: 18),
              FilledButton.tonal(
                onPressed: onRetry,
                style: FilledButton.styleFrom(
                  backgroundColor: NeuralBizColors.brandPrimary,
                  foregroundColor: NeuralBizColors.textPrimary,
                  minimumSize: const Size(144, 44),
                ),
                child: Text(retryLabel),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
