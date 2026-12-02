import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/api_client.dart';
import '../../data/feed_controller.dart';
import '../../data/market_repository.dart';
import '../../models/listing.dart';
import '../../widgets/media_picker.dart';

class PostProductScreen extends StatefulWidget {
  const PostProductScreen({super.key});

  @override
  State<PostProductScreen> createState() => _PostProductScreenState();
}

class _PostProductScreenState extends State<PostProductScreen> {
  final TextEditingController productNameController = TextEditingController();

  final TextEditingController priceController = TextEditingController();

  final TextEditingController quantityController = TextEditingController();

  final TextEditingController locationController = TextEditingController();

  final TextEditingController descriptionController = TextEditingController();

  String selectedSector = 'Agriculture';
  String selectedCategory = 'Produce';
  String selectedUnit = 'Per unit';
  final List<String> _imagePaths = <String>[];
  bool _isSubmitting = false;
  bool _isUploadingMedia = false;
  double _uploadProgress = 0;
  String? _uploadLabel;
  String? _uploadError;
  CancelToken? _uploadCancelToken;

  final List<String> agricultureCategories = [
    'Produce',
    'Livestock',
    'Poultry',
    'Farm Inputs',
    'Farm Equipment',
    'Seeds',
    'Other',
  ];

  final List<String> businessCategories = [
    'Retail',
    'Wholesale',
    'Electronics',
    'Clothing',
    'Food & Beverage',
    'Construction',
    'Other',
  ];

  @override
  void dispose() {
    _uploadCancelToken?.cancel('Product form closed');
    productNameController.dispose();
    priceController.dispose();
    quantityController.dispose();
    locationController.dispose();
    descriptionController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF000000),

      appBar: AppBar(
        backgroundColor: const Color(0xFF000000),
        elevation: 0,

        leading: IconButton(
          onPressed: () {
            Navigator.pop(context);
          },
          icon: const Icon(
            Icons.arrow_back_ios_new,
            color: Colors.white,
            size: 20,
          ),
        ),

        title: const Text(
          'Post Product',
          style: TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.w700,
          ),
        ),

        centerTitle: true,
      ),

      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 40),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ==================================================
              // INTRO
              // ==================================================

              const Text(
                'Create your listing',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.5,
                ),
              ),

              const SizedBox(height: 8),

              const Text(
                'Provide accurate information to help buyers find your product.',
                style: TextStyle(
                  color: Colors.white54,
                  fontSize: 13,
                  height: 1.4,
                ),
              ),

              const SizedBox(height: 28),

              // ==================================================
              // PRODUCT PHOTOS
              // ==================================================
              const Text(
                'Product photos',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),

              const SizedBox(height: 6),

              const Text(
                'Add clear photos of what you are selling.',
                style: TextStyle(color: Colors.white54, fontSize: 12),
              ),

              const SizedBox(height: 13),

              Row(
                children: [
                  _buildPhotoBox(
                    icon: Icons.add_a_photo_outlined,
                    isMain: true,
                  ),

                  const SizedBox(width: 10),

                  _buildPhotoBox(icon: Icons.add_photo_alternate_outlined),

                  const SizedBox(width: 10),

                  _buildPhotoBox(icon: Icons.add_photo_alternate_outlined),
                ],
              ),

              const SizedBox(height: 28),

              // ==================================================
              // PRODUCT NAME
              // ==================================================
              _buildLabel('Product name'),

              const SizedBox(height: 8),

              _buildTextField(
                controller: productNameController,
                hintText: 'e.g. Fresh Tomatoes',
                icon: Icons.shopping_bag_outlined,
              ),

              const SizedBox(height: 22),

              // ==================================================
              // SECTOR
              // ==================================================
              _buildLabel('Sector'),

              const SizedBox(height: 8),

              _buildDropdown(
                value: selectedSector,
                items: const ['Agriculture', 'Business'],
                icon: Icons.category_outlined,
                onChanged: (value) {
                  if (value == null) return;

                  setState(() {
                    selectedSector = value;

                    if (selectedSector == 'Agriculture') {
                      selectedCategory = agricultureCategories.first;
                    } else {
                      selectedCategory = businessCategories.first;
                    }
                  });
                },
              ),

              const SizedBox(height: 22),

              // ==================================================
              // CATEGORY
              // ==================================================
              _buildLabel('Category'),

              const SizedBox(height: 8),

              _buildDropdown(
                value: selectedCategory,
                items: selectedSector == 'Agriculture'
                    ? agricultureCategories
                    : businessCategories,
                icon: Icons.grid_view_outlined,
                onChanged: (value) {
                  if (value == null) return;

                  setState(() {
                    selectedCategory = value;
                  });
                },
              ),

              const SizedBox(height: 22),

              // ==================================================
              // PRICE
              // ==================================================
              _buildLabel('Price'),

              const SizedBox(height: 8),

              _buildTextField(
                controller: priceController,
                hintText: 'e.g. 2500',
                icon: Icons.payments_outlined,
                keyboardType: TextInputType.number,
              ),

              const SizedBox(height: 22),

              // ==================================================
              // UNIT
              // ==================================================
              _buildLabel('Price unit'),

              const SizedBox(height: 8),

              _buildDropdown(
                value: selectedUnit,
                items: const [
                  'Per unit',
                  'Per kg',
                  'Per gram',
                  'Per bag',
                  'Per tray',
                  'Per litre',
                  'Per crate',
                  'Per acre',
                  'Negotiable',
                ],
                icon: Icons.straighten_outlined,
                onChanged: (value) {
                  if (value == null) return;

                  setState(() {
                    selectedUnit = value;
                  });
                },
              ),

              const SizedBox(height: 22),

              // ==================================================
              // QUANTITY
              // ==================================================
              _buildLabel('Available quantity'),

              const SizedBox(height: 8),

              _buildTextField(
                controller: quantityController,
                hintText: 'e.g. 500',
                icon: Icons.inventory_2_outlined,
                keyboardType: TextInputType.number,
              ),

              const SizedBox(height: 22),

              // ==================================================
              // LOCATION
              // ==================================================
              _buildLabel('Location'),

              const SizedBox(height: 8),

              _buildTextField(
                controller: locationController,
                hintText: 'e.g. Machakos, Kenya',
                icon: Icons.location_on_outlined,
              ),

              const SizedBox(height: 22),

              // ==================================================
              // DESCRIPTION
              // ==================================================
              _buildLabel('Description'),

              const SizedBox(height: 8),

              _buildTextField(
                controller: descriptionController,
                hintText: 'Describe your product, condition, quality, delivery options...',
                icon: Icons.description_outlined,
                maxLines: 5,
              ),

              const SizedBox(height: 30),

              // ==================================================
              // SELLER INFORMATION
              // ==================================================
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(17),
                decoration: BoxDecoration(
                  color: const Color(0xFF07150D),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: const Color(0xFF22C55E).withValues(alpha: 0.14),
                  ),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 46,
                      height: 46,
                      decoration: BoxDecoration(
                        color: const Color(0xFF22C55E).withValues(alpha: 0.12),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.person_outline,
                        color: Color(0xFF22C55E),
                        size: 24,
                      ),
                    ),

                    const SizedBox(width: 13),

                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Your seller profile',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                            ),
                          ),

                          SizedBox(height: 5),

                          Text(
                            'This listing will be connected to your NeuralBiz profile. Buyers will be able to view your other listings.',
                            style: TextStyle(
                              color: Colors.white54,
                              fontSize: 11,
                              height: 1.45,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 28),

              // ==================================================
              // POST BUTTON
              // ==================================================
              if (_isUploadingMedia) ...[
                LinearProgressIndicator(
                  value: _uploadProgress,
                  color: const Color(0xFF22C55E),
                  backgroundColor: const Color(0xFF182131),
                ),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        '$_uploadLabel ${(_uploadProgress * 100).round()}%',
                        style: const TextStyle(
                          color: Colors.white54,
                          fontSize: 11,
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: () =>
                          _uploadCancelToken?.cancel('Cancelled by user'),
                      child: const Text('Cancel'),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
              ],
              if (_uploadError != null) ...[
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
                      onPressed: _isSubmitting ? null : _postProduct,
                      child: const Text('Retry'),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
              ],
              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton(
                  onPressed: _isSubmitting ? null : _postProduct,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF22C55E),
                    foregroundColor: Colors.black,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (_isSubmitting) ...[
                        const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.black,
                          ),
                        ),
                        const SizedBox(width: 9),
                      ] else ...[
                        const Icon(Icons.publish_outlined, size: 21),
                        const SizedBox(width: 9),
                      ],
                      Text(
                        _isSubmitting ? 'Publishing...' : 'Post Listing',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 12),

              const Center(
                child: Text(
                  'You can edit your listing later.',
                  style: TextStyle(color: Colors.white38, fontSize: 11),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ==========================================================
  // PHOTO BOX
  // ==========================================================

  Widget _buildPhotoBox({required IconData icon, bool isMain = false}) {
    return GestureDetector(
      onTap: () async {
        if (_imagePaths.length >= 5) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('You can add up to 5 photos.')),
          );
          return;
        }
        try {
          final path = await MediaPicker.pickImage();
          if (path != null && mounted && !_imagePaths.contains(path)) {
            setState(() {
              _imagePaths.add(path);
              _uploadError = null;
            });
          }
        } catch (error) {
          if (mounted) {
            await MediaPicker.showPickerError(context, error);
          }
        }
      },
      child: Container(
        width: 82,
        height: 82,
        decoration: BoxDecoration(
          color: const Color(0xFF0A0F1C),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isMain
                ? const Color(0xFF22C55E).withValues(alpha: 0.4)
                : Colors.white.withValues(alpha: 0.08),
          ),
        ),
        child: _imagePaths.isNotEmpty && isMain
            ? Image.file(File(_imagePaths.first), fit: BoxFit.cover)
            : Icon(
                icon,
                color: isMain ? const Color(0xFF22C55E) : Colors.white54,
                size: 27,
              ),
      ),
    );
  }

  // ==========================================================
  // LABEL
  // ==========================================================

  Widget _buildLabel(String text) {
    return Text(
      text,
      style: const TextStyle(
        color: Colors.white,
        fontSize: 14,
        fontWeight: FontWeight.w700,
      ),
    );
  }

  // ==========================================================
  // TEXT FIELD
  // ==========================================================

  Widget _buildTextField({
    required TextEditingController controller,
    required String hintText,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    int maxLines = 1,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      maxLines: maxLines,
      style: const TextStyle(color: Colors.white, fontSize: 14),
      cursorColor: const Color(0xFF22C55E),
      decoration: InputDecoration(
        hintText: hintText,
        hintStyle: const TextStyle(color: Colors.white38, fontSize: 13),
        prefixIcon: Padding(
          padding: const EdgeInsets.only(left: 4, right: 8),
          child: Icon(icon, color: Colors.white54, size: 21),
        ),
        prefixIconConstraints: const BoxConstraints(minWidth: 50),
        filled: true,
        fillColor: const Color(0xFF0A0F1C),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 15,
          vertical: 16,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.07)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.07)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: const BorderSide(color: Color(0xFF22C55E), width: 1.2),
        ),
      ),
    );
  }

  // ==========================================================
  // DROPDOWN
  // ==========================================================

  Widget _buildDropdown({
    required String value,
    required List<String> items,
    required IconData icon,
    required ValueChanged<String?> onChanged,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF0A0F1C),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.white.withValues(alpha: 0.07)),
      ),
      child: DropdownButtonFormField<String>(
        initialValue: value,
        dropdownColor: const Color(0xFF0A0F1C),
        icon: const Icon(Icons.keyboard_arrow_down, color: Colors.white54),
        style: const TextStyle(color: Colors.white, fontSize: 14),
        decoration: InputDecoration(
          prefixIcon: Icon(icon, color: Colors.white54, size: 21),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 4,
          ),
        ),
        items: items.map((item) {
          return DropdownMenuItem<String>(value: item, child: Text(item));
        }).toList(),
        onChanged: onChanged,
      ),
    );
  }

  // ==========================================================
  // POST PRODUCT
  // ==========================================================

  Future<void> _postProduct() async {
    final price = double.tryParse(priceController.text.trim());
    if (productNameController.text.trim().isEmpty ||
        price == null ||
        price < 0 ||
        quantityController.text.trim().isEmpty ||
        locationController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Enter a product name, valid price, quantity, and location.',
          ),
          backgroundColor: Color(0xFF166534),
        ),
      );

      return;
    }

    if (_isSubmitting) return;
    final cancelToken = CancelToken();
    _uploadCancelToken = cancelToken;
    setState(() {
      _isSubmitting = true;
      _uploadError = null;
      _uploadProgress = 0;
      _uploadLabel = null;
    });
    try {
      final api = context.read<ApiClient>();
      final uploadedAssetIds = <String>[];
      for (var index = 0; index < _imagePaths.length; index++) {
        final imagePath = _imagePaths[index];
        final image = File(imagePath);
        if (!await image.exists() || await image.length() == 0) {
          throw const ApiException(
            'A selected product photo is empty or unavailable.',
          );
        }
        setState(() {
          _isUploadingMedia = true;
          _uploadProgress = 0;
          _uploadLabel =
              'Uploading product photo ${index + 1} of ${_imagePaths.length}';
        });
        final uploaded = await api.uploadMedia(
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
            'The media service did not return an asset ID for the product photo.',
          );
        }
        uploadedAssetIds.add(assetId);
      }
      final created = await api.createMarketPost(
        type: 'PRODUCT',
        sector: selectedSector.toUpperCase(),
        category: selectedCategory,
        title: productNameController.text.trim(),
        description: descriptionController.text.trim(),
        price: price,
        priceUnit: selectedUnit,
        quantityAvailable: quantityController.text.trim(),
        county: locationController.text.trim(),
        mediaAssetIds: uploadedAssetIds,
      );
      if (!mounted) return;
      final listing = created.toListing();
      context.read<MarketRepository>().insert(
        listing,
        filter: ListingFilter(
          type: ListingType.product,
          sector: listing.sector,
        ),
      );
      await refreshAllFeeds(context);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Product published successfully.'),
          backgroundColor: Color(0xFF22C55E),
        ),
      );
      Navigator.pop(context, listing);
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
          SnackBar(content: Text('Could not publish product: $message')),
        );
      }
    } finally {
      _uploadCancelToken = null;
      if (mounted) {
        setState(() {
          _isSubmitting = false;
          _isUploadingMedia = false;
        });
      }
    }
  }
}
