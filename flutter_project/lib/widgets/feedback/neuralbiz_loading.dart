import 'package:flutter/material.dart';

import '../../core/theme/neuralbiz_colors.dart';

class NeuralBizLoading extends StatelessWidget {
  const NeuralBizLoading({super.key, this.size = 28, this.strokeWidth = 3});

  final double size;
  final double strokeWidth;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SizedBox(
        width: size,
        height: size,
        child: CircularProgressIndicator(
          strokeWidth: strokeWidth,
          valueColor: const AlwaysStoppedAnimation<Color>(NeuralBizColors.brandPrimary),
        ),
      ),
    );
  }
}

class NeuralBizServerWakingState extends StatelessWidget {
  const NeuralBizServerWakingState({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          NeuralBizLoading(),
          SizedBox(height: 12),
          Text(
            'Waking up the server...',
            style: TextStyle(color: NeuralBizColors.textSecondary),
          ),
        ],
      ),
    );
  }
}
