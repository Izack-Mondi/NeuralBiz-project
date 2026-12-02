import 'dart:async';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:video_compress/video_compress.dart';

import '../../data/api_client.dart';
import '../../data/feed_controller.dart';
import '../../data/market_repository.dart';
import '../../models/listing.dart';
import '../../widgets/media_picker.dart';

class OfferServiceScreen extends StatefulWidget {
  const OfferServiceScreen({super.key, this.existingListing});

  final Listing? existingListing;

  @override
  State<OfferServiceScreen> createState() => _OfferServiceScreenState();
}

class _OfferServiceScreenState extends State<OfferServiceScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _serviceNameController = TextEditingController();
  final TextEditingController _priceController = TextEditingController();
  final TextEditingController _experienceController = TextEditingController();
  final TextEditingController _availabilityController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _customCategoryController =
      TextEditingController();

  String _selectedService = 'Veterinary Services';
  bool _showCustomCategory = false;
  String? _imageFilePath;
  String? _videoFilePath;
  String _selectedVertical = 'AGRICULTURE';
  String _selectedCounty = 'Nairobi';
  bool _isSubmitting = false;
  bool _isUploadingMedia = false;
  bool _isCompressingVideo = false;
  double _uploadProgress = 0;
  String? _uploadLabel;
  String? _uploadError;
  String? _videoThumbnailPath;
  CancelToken? _uploadCancelToken;

  static const List<String> _kenyaCounties = [
    'Baringo',
    'Bomet',
    'Bungoma',
    'Busia',
    'Elgeyo-Marakwet',
    'Embu',
    'Garissa',
    'Homa Bay',
    'Isiolo',
    'Kajiado',
    'Kakamega',
    'Kericho',
    'Kiambu',
    'Kilifi',
    'Kirinyaga',
    'Kisii',
    'Kisumu',
    'Kitui',
    'Kwale',
    'Laikipia',
    'Lamu',
    'Machakos',
    'Makueni',
    'Mandera',
    'Marsabit',
    'Meru',
    'Migori',
    'Mombasa',
    'Murang’a',
    'Nairobi',
    'Nakuru',
    'Nandi',
    'Narok',
    'Nyamira',
    'Nyandarua',
    'Nyeri',
    'Samburu',
    'Siaya',
    'Taita-Taveta',
    'Tana River',
    'Tharaka-Nithi',
    'Trans Nzoia',
    'Turkana',
    'Uasin Gishu',
    'Vihiga',
    'Wajir',
    'West Pokot',
  ];

  final List<String> _serviceTypes = [
    'Veterinary Services',
    'Stock Management',
    'Inventory Management',
    'Farm Machinery Services',
    'Agricultural Training',
    'Agri-Tech Consulting',
    'Farm Equipment Rental',
    'Agricultural Marketing',
    'Supply Chain Solutions',
    'Accounting and Bookkeeping',
    'Farm Advisory',
    'Business Advisory',
    'Other',
  ];

  @override
  void initState() {
    super.initState();
    final listing = widget.existingListing;
    if (listing == null) return;
    _serviceNameController.text = listing.title;
    _descriptionController.text = listing.description;
    _priceController.text = listing.price?.toString() ?? '';
    _availabilityController.text = listing.quantityAvailable ?? '';
    _experienceController.text = '0';
    _selectedVertical = listing.sector.name.toUpperCase();
    _selectedCounty = listing.county.isEmpty ? 'Nairobi' : listing.county;
    if (_serviceTypes.contains(listing.category)) {
      _selectedService = listing.category;
    } else {
      _selectedService = 'Other';
      _showCustomCategory = true;
      _customCategoryController.text = listing.category;
    }
  }

  @override
  void dispose() {
    _uploadCancelToken?.cancel('Service form closed');
    if (_isCompressingVideo) {
      unawaited(VideoCompress.cancelCompression());
    }
    _serviceNameController.dispose();
    _priceController.dispose();
    _experienceController.dispose();
    _availabilityController.dispose();
    _descriptionController.dispose();
    _customCategoryController.dispose();
    super.dispose();
  }

  Future<void> _submitService() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    if (_isSubmitting) return;

    final name = _serviceNameController.text.trim();
    final price = _priceController.text.trim();
    final yearsExperience = int.tryParse(_experienceController.text.trim());
    final description = _descriptionController.text.trim();
    final bool isOtherCategory = _selectedService == 'Other';
    final String categoryValue = isOtherCategory
        ? _customCategoryController.text.trim()
        : _selectedService;
    if (yearsExperience == null || yearsExperience < 0) return;

    late final Listing publishedListing;
    final cancelToken = CancelToken();
    _uploadCancelToken = cancelToken;
    setState(() {
      _isSubmitting = true;
      _uploadProgress = 0;
      _uploadError = null;
      _uploadLabel = null;
    });
    try {
      final apiClient = context.read<ApiClient>();
      final uploadedAssetIds = <String>[];
      String? preparedVideoPath;
      if (_videoFilePath case final videoPath?) {
        setState(() {
          _isCompressingVideo = true;
          _uploadLabel = 'Compressing video...';
        });
        try {
          preparedVideoPath = await MediaPicker.compressVideoForUpload(
            videoPath,
          );
        } finally {
          if (mounted) setState(() => _isCompressingVideo = false);
        }
        if (!mounted) return;
      }

      if (_imageFilePath case final imagePath?) {
        setState(() {
          _isUploadingMedia = true;
          _uploadProgress = 0;
          _uploadLabel = 'Uploading service photo';
        });
        final uploaded = await apiClient.uploadMedia(
          path: imagePath,
          kind: 'IMAGE',
          cancelToken: cancelToken,
          onSendProgress: (sent, total) {
            if (mounted && total > 0) {
              setState(() => _uploadProgress = sent / total);
            }
          },
        );
        if (mounted) setState(() => _isUploadingMedia = false);
        final assetId = uploaded['assetId']?.toString();
        if (assetId == null || assetId.isEmpty) {
          throw const ApiException(
            'The media service did not return an asset ID for the service image.',
          );
        }
        uploadedAssetIds.add(assetId);
      }

      String? uploadedVideoAssetId;
      if (preparedVideoPath case final videoPath?) {
        setState(() {
          _isUploadingMedia = true;
          _uploadProgress = 0;
          _uploadLabel = 'Uploading service video';
        });
        final uploaded = await apiClient.uploadMedia(
          path: videoPath,
          kind: 'VIDEO',
          thumbnailPath: _videoThumbnailPath,
          cancelToken: cancelToken,
          onSendProgress: (sent, total) {
            if (mounted && total > 0) {
              setState(() => _uploadProgress = sent / total);
            }
          },
        );
        if (mounted) setState(() => _isUploadingMedia = false);
        uploadedVideoAssetId = uploaded['assetId']?.toString();
        if (uploadedVideoAssetId == null || uploadedVideoAssetId.isEmpty) {
          throw const ApiException(
            'The media service did not return an asset ID for the service video.',
            code: 'INVALID_RESPONSE',
          );
        }
      }

      final existing = widget.existingListing;
      if (existing != null) {
        uploadedAssetIds.insertAll(
          0,
          existing.mediaAssetIds.where(
            (assetId) => assetId != existing.videoAssetId,
          ),
        );
        if (uploadedVideoAssetId == null) {
          throw const ApiException(
            'Select a replacement video to retry this service.',
          );
        }
        uploadedAssetIds.add(uploadedVideoAssetId);
        final updated = await apiClient.updateMarketPost(
          id: existing.id,
          mediaAssetIds: uploadedAssetIds,
        );
        if (!mounted) return;
        publishedListing = updated.toListing();
      } else {
        if (uploadedVideoAssetId != null) {
          uploadedAssetIds.add(uploadedVideoAssetId);
        }
        final created = await apiClient.createMarketPost(
          type: 'SERVICE',
          sector: _selectedVertical,
          category: categoryValue,
          title: name,
          description: description,
          price: double.tryParse(price),
          priceNegotiable: price.isEmpty,
          quantityAvailable: _availabilityController.text.trim().isEmpty
              ? null
              : _availabilityController.text.trim(),
          availability: _availabilityController.text.trim(),
          yearsExperience: yearsExperience,
          county: _selectedCounty,
          mediaAssetIds: uploadedAssetIds,
        );
        if (!mounted) return;
        publishedListing = created.toListing();
      }
      context.read<MarketRepository>().insert(
        publishedListing,
        filter: ListingFilter(
          type: ListingType.service,
          sector: publishedListing.sector,
        ),
      );
      await Future.wait([
        context.read<FeedController>().refreshFeed(),
        context.read<BusinessFeedController>().refreshFeed(),
        context.read<AgricultureFeedController>().refreshFeed(),
      ]);
      if (!mounted) return;
    } catch (error) {
      if (mounted) {
        final message = error is AppException
            ? '${error.friendlyMessage} (${error.technicalCode})'
            : error.toString();
        setState(() {
          _uploadError = message;
          _isUploadingMedia = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not publish service: $message')),
        );
      }
      return;
    } finally {
      _uploadCancelToken = null;
      if (mounted) {
        setState(() {
          _isSubmitting = false;
          _isUploadingMedia = false;
          _isCompressingVideo = false;
        });
      }
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          widget.existingListing == null
              ? 'Service published. Video processing will appear in Market > Services.'
              : 'Service video re-uploaded. Processing will update in Market > Services.',
        ),
        backgroundColor: Color(0xFF22C55E),
        behavior: SnackBarBehavior.floating,
      ),
    );

    Navigator.pop(context, publishedListing);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF000000),
      appBar: AppBar(
        backgroundColor: const Color(0xFF000000),
        elevation: 0,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(
            Icons.arrow_back_ios_new,
            color: Colors.white,
            size: 21,
          ),
        ),
        title: const Text(
          'Offer a Service',
          style: TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.w700,
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 36),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Showcase your expertise',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 25,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Promote your skills and trusted service to buyers, farms, and businesses in your network.',
                  style: TextStyle(
                    color: Colors.white54,
                    fontSize: 13,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 28),
                _buildImageTile(),
                const SizedBox(height: 16),
                _buildVideoTile(),
                if (_isUploadingMedia || _isCompressingVideo) ...[
                  const SizedBox(height: 10),
                  LinearProgressIndicator(
                    value: _isCompressingVideo ? null : _uploadProgress,
                    color: const Color(0xFF22C55E),
                    backgroundColor: const Color(0xFF182131),
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          _isCompressingVideo
                              ? 'Compressing video...'
                              : '${_uploadLabel ?? 'Uploading media'} ${(_uploadProgress * 100).round()}%',
                          style: const TextStyle(
                            color: Colors.white54,
                            fontSize: 11,
                          ),
                        ),
                      ),
                      if (_isUploadingMedia)
                        TextButton(
                          onPressed: () =>
                              _uploadCancelToken?.cancel('Cancelled by user'),
                          child: const Text('Cancel'),
                        ),
                    ],
                  ),
                ],
                if (_uploadError != null) ...[
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          _uploadError!,
                          style: const TextStyle(
                            color: Color(0xFFEF7777),
                            fontSize: 12,
                          ),
                        ),
                      ),
                      TextButton(
                        onPressed: _isSubmitting ? null : _submitService,
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: 22),
                _buildLabel('Service title'),
                const SizedBox(height: 8),
                _buildTextField(
                  controller: _serviceNameController,
                  hintText: 'e.g. Poultry health support and vaccination',
                  icon: Icons.miscellaneous_services_outlined,
                  validator: (value) => (value == null || value.trim().isEmpty)
                      ? 'Please enter a service title.'
                      : null,
                ),
                const SizedBox(height: 18),
                _buildLabel('Service category'),
                const SizedBox(height: 8),
                _buildDropdown(
                  value: _selectedService,
                  items: _serviceTypes,
                  onChanged: (value) {
                    if (value != null) {
                      setState(() {
                        _selectedService = value;
                        _showCustomCategory = value == 'Other';
                        if (value != 'Other') {
                          _customCategoryController.clear();
                        }
                      });
                    }
                  },
                ),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 220),
                  switchInCurve: Curves.easeOutCubic,
                  switchOutCurve: Curves.easeInCubic,
                  child: _showCustomCategory
                      ? Column(
                          key: const ValueKey('custom_service_category'),
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 18),
                            _buildLabel('Specify your specialization'),
                            const SizedBox(height: 8),
                            _buildTextField(
                              controller: _customCategoryController,
                              hintText: 'e.g. Poultry farm management, bookkeeping, graphic design...',
                              icon: Icons.edit_outlined,
                              validator: (value) =>
                                  _selectedService == 'Other' &&
                                      (value == null || value.trim().isEmpty)
                                  ? 'Please specify your area of specialization.'
                                  : null,
                            ),
                          ],
                        )
                      : const SizedBox.shrink(
                          key: ValueKey('service_category_hidden'),
                        ),
                ),
                const SizedBox(height: 18),
                _buildLabel('Vertical'),
                const SizedBox(height: 8),
                _buildDropdown(
                  value: _selectedVertical,
                  items: const ['AGRICULTURE', 'BUSINESS'],
                  onChanged: (value) {
                    if (value != null) {
                      setState(() => _selectedVertical = value);
                    }
                  },
                ),
                const SizedBox(height: 18),
                _buildLabel('Kenyan county'),
                const SizedBox(height: 8),
                _buildDropdown(
                  value: _selectedCounty,
                  items: _kenyaCounties,
                  onChanged: (value) {
                    if (value != null) setState(() => _selectedCounty = value);
                  },
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildLabel('Price / package'),
                          const SizedBox(height: 8),
                          _buildTextField(
                            controller: _priceController,
                            hintText: 'e.g. 5000',
                            icon: Icons.attach_money,
                            keyboardType: TextInputType.number,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildLabel('Years of experience'),
                          const SizedBox(height: 8),
                          _buildTextField(
                            controller: _experienceController,
                            hintText: 'e.g. 5',
                            icon: Icons.workspace_premium_outlined,
                            keyboardType: TextInputType.number,
                            validator: (value) {
                              final years = int.tryParse(value?.trim() ?? '');
                              return years == null || years < 0
                                  ? 'Enter valid years'
                                  : null;
                            },
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                _buildLabel('Availability'),
                const SizedBox(height: 8),
                _buildTextField(
                  controller: _availabilityController,
                  hintText: 'e.g. Monday to Saturday',
                  icon: Icons.calendar_today_outlined,
                ),
                const SizedBox(height: 18),
                _buildLabel('Describe the service'),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _descriptionController,
                  maxLines: 5,
                  style: const TextStyle(color: Colors.white, fontSize: 14),
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: const Color(0xFF0A0F1C),
                    hintText: 'Explain the service, your experience, what clients can expect, and the results you deliver.',
                    hintStyle: const TextStyle(color: Color(0xFF6B7280)),
                    prefixIcon: const Icon(
                      Icons.description_outlined,
                      color: Color(0xFF8B95A5),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: const BorderSide(color: Color(0xFF182131)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: const BorderSide(
                        color: Color(0xFF22C55E),
                        width: 1.3,
                      ),
                    ),
                    contentPadding: const EdgeInsets.all(16),
                  ),
                ),
                const SizedBox(height: 18),
                const SizedBox(height: 28),
                SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: ElevatedButton(
                    onPressed: _isSubmitting ? null : _submitService,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF22C55E),
                      foregroundColor: Colors.black,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: Text(
                      _isSubmitting
                          ? 'Uploading and publishing...'
                          : 'Publish service',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildImageTile() {
    return GestureDetector(
      onTap: () async {
        try {
          final path = await MediaPicker.pickImage();
          if (path != null && mounted) {
            setState(() {
              _imageFilePath = path;
            });
          }
        } catch (error) {
          _showMediaError(error);
        }
      },
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: const Color(0xFF0A0F1C),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: const Color(0xFF22C55E).withValues(alpha: 0.25),
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: const Color(0xFF22C55E).withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(
                _imageFilePath == null ? Icons.image_outlined : Icons.image,
                color: const Color(0xFF22C55E),
                size: 26,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _imageFilePath == null
                        ? 'Upload a service image'
                        : 'Image selected',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _imageFilePath == null
                        ? 'Add a banner or profile image to help clients recognize your service.'
                        : 'Tap to replace the selected image.',
                    style: const TextStyle(color: Colors.white54, fontSize: 11),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildVideoTile() {
    return GestureDetector(
      onTap: () async {
        try {
          final path = await MediaPicker.pickVideo();
          if (path != null) {
            final thumbnailPath =
                await MediaPicker.generateAndCacheVideoThumbnail(path);
            if (thumbnailPath == null) {
              throw const MediaPickerException(
                'Could not prepare a preview for this video. Please choose another clip.',
              );
            }
            if (!mounted) return;
            setState(() {
              _videoFilePath = path;
              _videoThumbnailPath = thumbnailPath;
              _uploadError = null;
            });
          }
        } catch (error) {
          _showMediaError(error);
        }
      },
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: const Color(0xFF0A0F1C),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: const Color(0xFF22C55E).withValues(alpha: 0.25),
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: const Color(0xFF22C55E).withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(14),
              ),
              clipBehavior: Clip.antiAlias,
              child: _videoThumbnailPath == null
                  ? const Icon(
                      Icons.videocam_outlined,
                      color: Color(0xFF22C55E),
                      size: 26,
                    )
                  : Image.file(File(_videoThumbnailPath!), fit: BoxFit.cover),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _videoFilePath == null
                        ? 'Upload a service video or demo'
                        : 'Video selected',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _videoFilePath == null
                        ? 'Show your process, skill, or a quick before-and-after proof.'
                        : 'Tap to replace the selected video.',
                    style: const TextStyle(color: Colors.white54, fontSize: 11),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showMediaError(Object error) {
    if (!mounted) return;
    unawaited(MediaPicker.showPickerError(context, error));
  }

  Widget _buildLabel(String label) {
    return Text(
      label,
      style: const TextStyle(
        color: Colors.white,
        fontSize: 14,
        fontWeight: FontWeight.w600,
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hintText,
    required IconData icon,
    String? Function(String?)? validator,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      style: const TextStyle(color: Colors.white),
      validator: validator,
      decoration: InputDecoration(
        filled: true,
        fillColor: const Color(0xFF0A0F1C),
        hintText: hintText,
        hintStyle: const TextStyle(color: Color(0xFF6B7280)),
        prefixIcon: Icon(icon, color: const Color(0xFF8B95A5)),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Color(0xFF182131)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Color(0xFF22C55E), width: 1.3),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Color(0xFFEF4444)),
        ),
        contentPadding: const EdgeInsets.symmetric(
          vertical: 16,
          horizontal: 14,
        ),
      ),
    );
  }

  Widget _buildDropdown({
    required String value,
    required List<String> items,
    required ValueChanged<String?> onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF0A0F1C),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF182131)),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          isExpanded: true,
          dropdownColor: const Color(0xFF0A0F1C),
          icon: const Icon(Icons.keyboard_arrow_down, color: Colors.white70),
          style: const TextStyle(color: Colors.white, fontSize: 14),
          items: items.map((item) {
            return DropdownMenuItem<String>(value: item, child: Text(item));
          }).toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }
}
