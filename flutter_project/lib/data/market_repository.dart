import 'package:flutter/foundation.dart';

import '../models/listing.dart';
import 'api_client.dart';

class MarketRepository extends ChangeNotifier {
  MarketRepository(this._apiClient);

  final ApiClient _apiClient;
  final List<Listing> _items = <Listing>[];
  ListingFilter _filter = const ListingFilter();
  String? _nextCursor;
  bool _hasMore = true;
  bool _isLoading = false;
  bool _isLoadingMore = false;
  bool _isWarmingUp = false;
  Object? _error;

  List<Listing> get items => List.unmodifiable(_items);
  bool get isLoading => _isLoading;
  bool get isLoadingMore => _isLoadingMore;
  bool get isWarmingUp => _isWarmingUp;
  Object? get error => _error;
  String? get errorMessage => switch (_error) {
    AppException error => error.friendlyMessage,
    null => null,
    _ => 'We could not load the market listings. Please try again.',
  };
  String? get errorCode => switch (_error) {
    AppException error => error.technicalCode,
    null => null,
    _ => 'UNKNOWN_ERROR',
  };
  bool get hasMore => _hasMore;
  ListingFilter get filter => _filter;

  Future<void> loadInitial([
    ListingFilter filter = const ListingFilter(),
  ]) async {
    _filter = filter;
    _nextCursor = null;
    _hasMore = true;
    _error = null;
    _isLoading = true;
    _isWarmingUp = true;
    notifyListeners();
    try {
      await _apiClient.warmUp();
      _isWarmingUp = false;
      notifyListeners();
      final page = await _apiClient.fetchListings(filter: _filter);
      _items
        ..clear()
        ..addAll(page.items);
      _nextCursor = page.nextCursor;
      _hasMore = page.hasMore;
    } catch (error) {
      _error = error;
    } finally {
      _isLoading = false;
      _isWarmingUp = false;
      notifyListeners();
    }
  }

  Future<void> loadMore() async {
    if (_isLoading || _isLoadingMore || !_hasMore) return;
    _isLoadingMore = true;
    _error = null;
    notifyListeners();
    try {
      final page = await _apiClient.fetchListings(
        filter: _filter,
        cursor: _nextCursor,
      );
      for (final listing in page.items) {
        if (!_items.any((item) => item.id == listing.id)) {
          _items.add(listing);
        }
      }
      _nextCursor = page.nextCursor;
      _hasMore = page.hasMore;
      _error = null;
    } catch (error) {
      _error = error;
    } finally {
      _isLoadingMore = false;
      notifyListeners();
    }
  }

  Future<void> refresh() => loadInitial(_filter);

  Future<void> setFilter(ListingFilter filter) => loadInitial(filter);

  void insert(Listing listing, {ListingFilter? filter}) {
    if (filter != null && filter != _filter) {
      _filter = filter;
      _items.clear();
      _nextCursor = null;
      _hasMore = true;
    }
    _items.removeWhere((item) => item.id == listing.id);
    if (_matchesFilter(listing)) {
      _items.insert(0, listing);
    }
    notifyListeners();
  }

  bool _matchesFilter(Listing listing) {
    if (_filter.type != null && listing.type != _filter.type) return false;
    if (_filter.sector != null && listing.sector != _filter.sector) {
      return false;
    }
    if (_filter.category != null &&
        listing.category.toLowerCase() != _filter.category!.toLowerCase()) {
      return false;
    }
    if (_filter.county != null &&
        !listing.county.toLowerCase().contains(_filter.county!.toLowerCase())) {
      return false;
    }
    if (_filter.search != null && _filter.search!.isNotEmpty) {
      final query = _filter.search!.toLowerCase();
      final searchable =
          '${listing.title} ${listing.description} ${listing.category} '
                  '${listing.county} ${listing.owner.displayName}'
              .toLowerCase();
      if (!searchable.contains(query)) return false;
    }
    if (_filter.minPrice != null &&
        (listing.price == null || listing.price! < _filter.minPrice!)) {
      return false;
    }
    if (_filter.maxPrice != null &&
        (listing.price == null || listing.price! > _filter.maxPrice!)) {
      return false;
    }
    return true;
  }
}
