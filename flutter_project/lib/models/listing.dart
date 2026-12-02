enum ListingType { product, service }

enum Sector { agriculture, business }

enum ListingStatus { active, hidden, archived }

String _enumValue(Object value) =>
    value.toString().split('.').last.toUpperCase();

ListingType _listingType(String? value) => ListingType.values.firstWhere(
  (item) => _enumValue(item) == value,
  orElse: () => ListingType.product,
);

Sector _sector(String? value) => Sector.values.firstWhere(
  (item) => _enumValue(item) == value,
  orElse: () => Sector.business,
);

ListingStatus _listingStatus(String? value) => ListingStatus.values.firstWhere(
  (item) => _enumValue(item) == value,
  orElse: () => ListingStatus.active,
);

class ListingOwner {
  const ListingOwner({required this.id, required this.displayName});

  final String id;
  final String displayName;

  factory ListingOwner.fromJson(Map<String, dynamic> json) => ListingOwner(
    id: json['id'] as String? ?? '',
    displayName: json['displayName'] as String? ?? '',
  );

  Map<String, dynamic> toJson() => {'id': id, 'displayName': displayName};
}

class Listing {
  const Listing({
    required this.id,
    required this.type,
    required this.sector,
    required this.category,
    required this.title,
    required this.description,
    required this.price,
    required this.priceNegotiable,
    required this.priceUnit,
    required this.quantityAvailable,
    required this.county,
    required this.location,
    required this.imageUrls,
    required this.videoUrl,
    required this.status,
    required this.owner,
    required this.createdAt,
    required this.updatedAt,
    this.videoStatus,
    this.videoThumbnailUrl,
    this.videoAssetId,
    this.mediaAssetIds = const <String>[],
  });

  final String id;
  final ListingType type;
  final Sector sector;
  final String category;
  final String title;
  final String description;
  final double? price;
  final bool priceNegotiable;
  final String? priceUnit;
  final String? quantityAvailable;
  final String county;
  final String location;
  final List<String> imageUrls;
  final String? videoUrl;
  final ListingStatus status;
  final ListingOwner owner;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String? videoStatus;
  final String? videoThumbnailUrl;
  final String? videoAssetId;
  final List<String> mediaAssetIds;

  factory Listing.fromJson(Map<String, dynamic> json) => Listing(
    id: json['id'] as String? ?? '',
    type: _listingType(json['type'] as String?),
    sector: _sector(json['sector'] as String?),
    category: json['category'] as String? ?? '',
    title: json['title'] as String? ?? '',
    description: json['description'] as String? ?? '',
    price: (json['price'] as num?)?.toDouble(),
    priceNegotiable: json['priceNegotiable'] as bool? ?? false,
    priceUnit: json['priceUnit'] as String?,
    quantityAvailable: json['quantityAvailable'] as String?,
    county: json['county'] as String? ?? '',
    location: json['location'] as String? ?? '',
    imageUrls: (json['imageUrls'] as List<dynamic>? ?? const <dynamic>[])
        .map((item) => item.toString())
        .toList(growable: false),
    videoUrl: json['videoUrl'] as String?,
    status: _listingStatus(json['status'] as String?),
    owner: ListingOwner.fromJson(
      json['owner'] as Map<String, dynamic>? ?? const <String, dynamic>{},
    ),
    createdAt:
        DateTime.tryParse(json['createdAt'] as String? ?? '') ??
        DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
    updatedAt:
        DateTime.tryParse(json['updatedAt'] as String? ?? '') ??
        DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
    videoStatus: json['videoStatus'] as String?,
    videoThumbnailUrl: json['videoThumbnailUrl'] as String?,
    videoAssetId: json['videoAssetId'] as String?,
    mediaAssetIds:
        (json['mediaAssetIds'] as List<dynamic>? ?? const <dynamic>[])
            .map((item) => item.toString())
            .toList(growable: false),
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'type': _enumValue(type),
    'sector': _enumValue(sector),
    'category': category,
    'title': title,
    'description': description,
    'price': price,
    'priceNegotiable': priceNegotiable,
    'priceUnit': priceUnit,
    'quantityAvailable': quantityAvailable,
    'county': county,
    'location': location,
    'imageUrls': imageUrls,
    'videoUrl': videoUrl,
    'status': _enumValue(status),
    'owner': owner.toJson(),
    'createdAt': createdAt.toIso8601String(),
    'updatedAt': updatedAt.toIso8601String(),
    'videoStatus': videoStatus,
    'videoThumbnailUrl': videoThumbnailUrl,
    'videoAssetId': videoAssetId,
    'mediaAssetIds': mediaAssetIds,
  };
}

class ListingPage {
  const ListingPage({
    required this.items,
    required this.nextCursor,
    required this.hasMore,
  });

  final List<Listing> items;
  final String? nextCursor;
  final bool hasMore;

  factory ListingPage.fromJson(Map<String, dynamic> json) => ListingPage(
    items: (json['items'] as List<dynamic>? ?? const <dynamic>[])
        .map((item) => Listing.fromJson(item as Map<String, dynamic>))
        .toList(growable: false),
    nextCursor: json['nextCursor'] as String?,
    hasMore: json['hasMore'] as bool? ?? false,
  );

  Map<String, dynamic> toJson() => {
    'items': items.map((item) => item.toJson()).toList(),
    'nextCursor': nextCursor,
    'hasMore': hasMore,
  };
}

class ListingFilter {
  const ListingFilter({
    this.type,
    this.sector,
    this.category,
    this.county,
    this.search,
    this.minPrice,
    this.maxPrice,
  });

  final ListingType? type;
  final Sector? sector;
  final String? category;
  final String? county;
  final String? search;
  final double? minPrice;
  final double? maxPrice;

  Map<String, dynamic> toJson() => {
    if (type != null) 'type': _enumValue(type!),
    if (sector != null) 'sector': _enumValue(sector!),
    if (category != null && category!.isNotEmpty) 'category': category,
    if (county != null && county!.isNotEmpty) 'county': county,
    if (search != null && search!.isNotEmpty) 'search': search,
    if (minPrice != null) 'minPrice': minPrice,
    if (maxPrice != null) 'maxPrice': maxPrice,
  };

  ListingFilter copyWith({
    ListingType? type,
    Sector? sector,
    String? category,
    String? county,
    String? search,
    double? minPrice,
    double? maxPrice,
    bool clearType = false,
    bool clearSector = false,
  }) {
    return ListingFilter(
      type: clearType ? null : (type ?? this.type),
      sector: clearSector ? null : (sector ?? this.sector),
      category: category ?? this.category,
      county: county ?? this.county,
      search: search ?? this.search,
      minPrice: minPrice ?? this.minPrice,
      maxPrice: maxPrice ?? this.maxPrice,
    );
  }
}
