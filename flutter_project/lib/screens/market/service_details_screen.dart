import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/auth_controller.dart';
import '../../data/connection_request_repository.dart';
import '../../models/listing.dart';

class ServiceDetailsScreen extends StatefulWidget {
  const ServiceDetailsScreen({super.key, required this.listing});

  final Listing listing;

  @override
  State<ServiceDetailsScreen> createState() => _ServiceDetailsScreenState();
}

class _ServiceDetailsScreenState extends State<ServiceDetailsScreen> {
  final TextEditingController _messageController = TextEditingController();
  bool _isSending = false;

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _handleRespond() async {
    if (_isSending) return;
    setState(() => _isSending = true);
    try {
      final currentUserId = context.read<AuthController>().currentUserId ?? '';
      await context.read<ConnectionRequestRepository>().sendConnectionRequest(
        requesterUserId: currentUserId,
        recipientUserId: widget.listing.owner.id,
        listingId: widget.listing.id,
        listingOwnerId: widget.listing.owner.id,
        listingName: widget.listing.title,
        recipientName: widget.listing.owner.displayName,
        serviceTitle: widget.listing.title,
        message: _messageController.text.trim().isEmpty
            ? 'Hi, I am interested in your ${widget.listing.title}.'
            : _messageController.text.trim(),
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Response sent.')));
    } finally {
      if (mounted) setState(() => _isSending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final listing = widget.listing;
    final price = listing.price == null
        ? 'Price negotiable'
        : 'KSh ${listing.price}${listing.priceUnit ?? ''}';
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        title: const Text('Service'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            height: 220,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(22),
              gradient: const LinearGradient(
                colors: [Color(0xFF112E1F), Color(0xFF08150E)],
              ),
              image: listing.imageUrls.isEmpty
                  ? null
                  : DecorationImage(
                      image: NetworkImage(listing.imageUrls.first),
                      fit: BoxFit.cover,
                    ),
            ),
            child: listing.imageUrls.isEmpty
                ? const Icon(
                    Icons.handyman_outlined,
                    color: Color(0xFF22C55E),
                    size: 64,
                  )
                : null,
          ),
          const SizedBox(height: 20),
          Text(
            listing.category.toUpperCase(),
            style: const TextStyle(color: Color(0xFF22C55E)),
          ),
          const SizedBox(height: 10),
          Text(
            listing.title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 27,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 10),
          Text(listing.location, style: const TextStyle(color: Colors.white54)),
          const SizedBox(height: 18),
          Text(
            price,
            style: const TextStyle(
              color: Color(0xFF22C55E),
              fontSize: 20,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 18),
          Text(
            'By ${listing.owner.displayName}',
            style: const TextStyle(color: Colors.white),
          ),
          const SizedBox(height: 18),
          Text(
            listing.description,
            style: const TextStyle(color: Colors.white70, height: 1.5),
          ),
          const SizedBox(height: 24),
          TextField(
            controller: _messageController,
            minLines: 2,
            maxLines: 4,
            style: const TextStyle(color: Colors.white),
            decoration: const InputDecoration(
              hintText: 'Add a message',
              hintStyle: TextStyle(color: Colors.white54),
              filled: true,
              fillColor: Color(0xFF0A0F1C),
            ),
          ),
          const SizedBox(height: 14),
          FilledButton(
            onPressed: _isSending ? null : _handleRespond,
            child: Text(_isSending ? 'Sending...' : 'Respond'),
          ),
        ],
      ),
    );
  }
}
