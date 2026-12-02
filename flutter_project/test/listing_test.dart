import 'package:flutter_test/flutter_test.dart';

import 'package:neuralbiz/data/api_client.dart';
import 'package:neuralbiz/data/market_repository.dart';
import 'package:neuralbiz/models/listing.dart';

Listing _listing(
  String id, {
  ListingType type = ListingType.product,
  Sector sector = Sector.agriculture,
}) => Listing(
  id: id,
  type: type,
  sector: sector,
  category: 'Produce',
  title: 'Tomatoes $id',
  description: 'Fresh tomatoes',
  price: 100,
  priceNegotiable: false,
  priceUnit: '/kg',
  quantityAvailable: '10 kg',
  county: 'Machakos',
  location: 'Machakos Town',
  imageUrls: const [],
  videoUrl: null,
  status: ListingStatus.active,
  owner: const ListingOwner(id: 'owner', displayName: 'Owner'),
  createdAt: DateTime.utc(2026, 1, 1),
  updatedAt: DateTime.utc(2026, 1, 1),
);

class FakeApiClient extends ApiClient {
  FakeApiClient(this.pages);

  final List<ListingPage> pages;
  final List<ListingFilter> filters = <ListingFilter>[];

  @override
  Future<void> warmUp() async {}

  @override
  Future<ListingPage> fetchListings({
    ListingFilter filter = const ListingFilter(),
    String? cursor,
    int limit = 20,
  }) async {
    filters.add(filter);
    return pages[cursor == null ? 0 : 1];
  }
}

void main() {
  test('Listing.fromJson parses the backend contract', () {
    final listing = Listing.fromJson({
      'id': 'listing-1',
      'type': 'SERVICE',
      'sector': 'BUSINESS',
      'category': 'Design',
      'title': 'Brand design',
      'description': 'A service',
      'price': 1500,
      'priceNegotiable': true,
      'priceUnit': '/session',
      'quantityAvailable': null,
      'county': 'Nakuru',
      'location': 'Nakuru Town',
      'imageUrls': ['https://example.com/image.jpg'],
      'videoUrl': 'https://example.com/video.mp4',
      'status': 'ACTIVE',
      'owner': {'id': 'owner-1', 'displayName': 'Jane Doe'},
      'createdAt': '2026-01-01T00:00:00Z',
      'updatedAt': '2026-01-02T00:00:00Z',
    });

    expect(listing.type, ListingType.service);
    expect(listing.sector, Sector.business);
    expect(listing.price, 1500);
    expect(listing.owner.displayName, 'Jane Doe');
    expect(listing.toJson()['imageUrls'], ['https://example.com/image.jpg']);
  });

  test('MarketPost preserves media processing metadata in listings', () {
    final listing = MarketPost.fromJson({
      'id': 'service-1',
      'type': 'SERVICE',
      'title': 'Farm advisory',
      'description': 'Advice for local growers',
      'sector': 'AGRICULTURE',
      'category': 'Farm Advisory',
      'county': 'Nakuru',
      'price': 1200,
      'priceUnit': '/visit',
      'quantityAvailable': null,
      'isBarterAvailable': false,
      'priceNegotiable': false,
      'status': 'ACTIVE',
      'owner': {'id': 'owner-1', 'fullName': 'Jane Doe'},
      'media': [
        {
          'id': 'video-asset-1',
          'kind': 'VIDEO',
          'url': 'https://media.example/video.mp4',
          'thumbnailUrl': 'https://media.example/thumbnail.jpg',
          'hlsUrl': null,
          'status': 'PROCESSING',
        },
      ],
      'createdAt': '2026-01-01T00:00:00Z',
    }).toListing();

    expect(listing.type, ListingType.service);
    expect(listing.videoAssetId, 'video-asset-1');
    expect(listing.videoStatus, 'PROCESSING');
    expect(listing.videoThumbnailUrl, 'https://media.example/thumbnail.jpg');
    expect(listing.videoUrl, 'https://media.example/video.mp4');
  });

  test('MarketRepository loads pages and keeps the active filter', () async {
    final api = FakeApiClient([
      ListingPage(items: [_listing('one')], nextCursor: 'next', hasMore: true),
      ListingPage(items: [_listing('two')], nextCursor: null, hasMore: false),
    ]);
    final repository = MarketRepository(api);
    const filter = ListingFilter(
      type: ListingType.product,
      sector: Sector.agriculture,
      search: 'tomato',
    );

    await repository.loadInitial(filter);
    expect(repository.items.map((item) => item.id), ['one']);
    expect(api.filters.single.search, 'tomato');
    expect(repository.hasMore, isTrue);

    await repository.loadMore();
    expect(repository.items.map((item) => item.id), ['one', 'two']);
    expect(repository.hasMore, isFalse);
  });

  test('MarketRepository inserts a new item under its target type filter', () {
    final repository = MarketRepository(FakeApiClient(const []));
    final service = _listing('service', type: ListingType.service);

    repository.insert(
      service,
      filter: const ListingFilter(
        type: ListingType.service,
        sector: Sector.agriculture,
      ),
    );

    expect(repository.items.map((item) => item.id), ['service']);
    expect(repository.filter.type, ListingType.service);

    repository.insert(_listing('product'));
    expect(repository.items.map((item) => item.id), ['service']);
  });
}
