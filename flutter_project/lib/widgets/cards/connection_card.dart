import 'package:flutter/material.dart';

import '../../core/theme/neuralbiz_colors.dart';
import '../../core/theme/neuralbiz_radius.dart';
import '../../core/theme/neuralbiz_typography.dart';
import '../common/neuralbiz_avatar.dart';
import 'neuralbiz_card.dart';

class ConnectionCard extends StatelessWidget {
  const ConnectionCard({
    super.key,
    required this.name,
    this.role,
    this.onTap,
  });

  final String name;
  final String? role;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return NeuralBizCard(
      onTap: onTap,
      borderRadius: BorderRadius.circular(NeuralBizRadius.lg),
      child: Row(
        children: [
          NeuralBizAvatar(label: name),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: NeuralBizTypography.titleMedium.copyWith(color: NeuralBizColors.textPrimary)),
                if (role != null && role!.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(role!, style: NeuralBizTypography.bodySmall.copyWith(color: NeuralBizColors.textSecondary)),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
