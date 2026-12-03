import 'package:flutter/material.dart';

import '../models/listing.dart';

class ServiceCard extends StatelessWidget {
  const ServiceCard({
    super.key,
    required this.listing,
    required this.onTap,
    required this.onRespond,
    required this.isPending,
    required this.isConnected,
    required this.isSending,
    this.isOwner = false,
    this.onRetryVideo,
  });

  final Listing listing;
  final VoidCallback onTap;
  final VoidCallback onRespond;
  final bool isPending;
  final bool isConnected;
  final bool isSending;
  final bool isOwner;
  final VoidCallback? onRetryVideo;

  @override
  Widget build(BuildContext context) {
    final hasMedia =
        listing.imageUrls.isNotEmpty ||
        (listing.videoThumbnailUrl?.isNotEmpty ?? false);
    final providerName = listing.owner.displayName.isEmpty
        ? 'Service provider'
        : listing.owner.displayName;
    final price = listing.price == null
        ? 'Price negotiable'
        : 'KSh ${listing.price}${listing.priceUnit ?? ''}';
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFF0A0F1C),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: Colors.white.withValues(alpha: 0.07)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: const BoxDecoration(
                  borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
                  gradient: LinearGradient(
                    colors: [Color(0xFF112E1F), Color(0xFF08150E)],
                  ),
                ),
                child: !hasMedia
                    ? const Icon(
                        Icons.handyman_outlined,
                        color: Color(0xFF22C55E),
                        size: 52,
                      )
                    : ClipRRect(
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(18),
                        ),
                        child: Image.network(
                          listing.imageUrls.isNotEmpty
                              ? listing.imageUrls.first
                              : listing.videoThumbnailUrl!,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => const Icon(
                            Icons.handyman_outlined,
                            color: Color(0xFF22C55E),
                            size: 52,
                          ),
                        ),
                      ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    providerName,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    listing.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    listing.location,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: Colors.white54, fontSize: 10),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    price,
                    style: const TextStyle(
                      color: Color(0xFF22C55E),
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  if (listing.quantityAvailable != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      listing.quantityAvailable!,
                      style: const TextStyle(
                        color: Colors.white60,
                        fontSize: 10,
                      ),
                    ),
                  ],
                  if (listing.type == ListingType.service &&
                      listing.videoStatus?.toUpperCase() == 'PROCESSING') ...[
                    const SizedBox(height: 8),
                    const _VideoStatus(
                      label: 'Video processing',
                      color: Color(0xFFFFC857),
                    ),
                  ],
                  if (listing.type == ListingType.service &&
                      listing.videoStatus?.toUpperCase() == 'FAILED' &&
                      isOwner) ...[
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        const Expanded(
                          child: _VideoStatus(
                            label: 'Video upload failed',
                            color: Color(0xFFEF4444),
                          ),
                        ),
                        TextButton(
                          onPressed: onRetryVideo,
                          style: TextButton.styleFrom(
                            foregroundColor: const Color(0xFF22C55E),
                            visualDensity: VisualDensity.compact,
                            padding: const EdgeInsets.symmetric(horizontal: 6),
                          ),
                          child: const Text('Re-upload'),
                        ),
                      ],
                    ),
                  ],
                  if (isPending || isConnected || isSending) ...[
                    const SizedBox(height: 8),
                    Text(
                      isConnected
                          ? 'Connected'
                          : isSending
                          ? 'Sending...'
                          : 'Request sent',
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 10,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _VideoStatus extends StatelessWidget {
  const _VideoStatus({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Icon(Icons.circle, size: 7, color: color),
      const SizedBox(width: 6),
      Expanded(
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.w600),
        ),
      ),
    ],
  );
}
