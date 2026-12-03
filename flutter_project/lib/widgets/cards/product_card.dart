import 'package:flutter/material.dart';

import '../../core/theme/neuralbiz_colors.dart';
import '../../core/theme/neuralbiz_radius.dart';
import '../../core/theme/neuralbiz_typography.dart';
import '../../models/listing.dart';
import 'neuralbiz_card.dart';

class ProductCard extends StatelessWidget {
  const ProductCard({super.key, required this.listing, this.onTap});

  final Listing listing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return NeuralBizCard(
      onTap: onTap,
      padding: EdgeInsets.zero,
      borderRadius: BorderRadius.circular(NeuralBizRadius.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 120,
            width: double.infinity,
            decoration: BoxDecoration(
              color: NeuralBizColors.backgroundElevated,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(NeuralBizRadius.lg),
              ),
              image: listing.imageUrls.isNotEmpty
                  ? DecorationImage(
                      image: NetworkImage(listing.imageUrls.first),
                      fit: BoxFit.cover,
                    )
                  : null,
            ),
            child: listing.imageUrls.isEmpty
                ? const Center(
                    child: Icon(
                      Icons.image_outlined,
                      size: 28,
                      color: NeuralBizColors.textMuted,
                    ),
                  )
                : null,
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (listing.category.isNotEmpty)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: NeuralBizColors.successSoft,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      listing.category,
                      style: NeuralBizTypography.labelMedium.copyWith(
                        color: NeuralBizColors.brandPrimary,
                      ),
                    ),
                  ),
                const SizedBox(height: 10),
                Text(
                  listing.title,
                  style: NeuralBizTypography.titleMedium.copyWith(
                    color: NeuralBizColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  listing.owner.displayName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: NeuralBizTypography.bodySmall.copyWith(
                    color: NeuralBizColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 6),
                if (listing.location.isNotEmpty)
                  Text(
                    listing.location,
                    style: NeuralBizTypography.bodySmall.copyWith(
                      color: NeuralBizColors.textSecondary,
                    ),
                  ),
                const SizedBox(height: 10),
                Text(
                  listing.price == null
                      ? 'Price negotiable'
                      : 'KSh ${listing.price}${listing.priceUnit ?? ''}',
                  style: NeuralBizTypography.titleMedium.copyWith(
                    color: NeuralBizColors.brandPrimary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
