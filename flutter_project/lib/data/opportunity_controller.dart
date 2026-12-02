import 'package:flutter/foundation.dart';

import '../models/opportunity_insight.dart';
import 'api_client.dart';

class OpportunityController extends ChangeNotifier {
  OpportunityController(this._apiClient);

  final ApiClient _apiClient;
  List<OpportunityInsight> _insights = [];
  bool _isLoading = false;
  bool _isLoadingMore = false;
  bool _hasNextPage = false;
  String? _endCursor;
  Object? _error;

  List<OpportunityInsight> get insights => List.unmodifiable(_insights);
  bool get isLoading => _isLoading;
  bool get isLoadingMore => _isLoadingMore;
  bool get hasNextPage => _hasNextPage;
  Object? get error => _error;
  String? get errorMessage => switch (_error) {
    AppException error => error.friendlyMessage,
    null => null,
    _ => 'Opportunity insights are temporarily unavailable.',
  };
  String? get errorCode => switch (_error) {
    AppException error => error.technicalCode,
    null => null,
    _ => 'INSIGHTS_UNAVAILABLE',
  };

  Future<void> loadInitial() async {
    if (_isLoading) return;
    await _load(after: null, append: false, initial: true);
  }

  Future<void> refresh() async {
    if (_isLoading) return;
    await _load(after: null, append: false, initial: true);
  }

  Future<void> loadMore() async {
    final cursor = _endCursor;
    if (_isLoading || _isLoadingMore || !_hasNextPage || cursor == null) return;
    await _load(after: cursor, append: true);
  }

  void clear() {
    _insights = [];
    _isLoading = false;
    _isLoadingMore = false;
    _hasNextPage = false;
    _endCursor = null;
    _error = null;
    notifyListeners();
  }

  Future<void> _load({
    required String? after,
    required bool append,
    bool initial = false,
  }) async {
    if (initial) {
      _isLoading = true;
      _error = null;
    } else {
      _isLoadingMore = true;
    }
    notifyListeners();

    try {
      final response = await _apiClient.opportunityInsights(
        first: 20,
        after: after,
      );
      final rawInsights = response['insights'] as List<dynamic>;
      final insights = rawInsights
          .map(
            (item) => OpportunityInsight.fromJson(
              item as Map<String, dynamic>,
            ),
          )
          .toList();
      _insights = append ? [..._insights, ...insights] : insights;
      _hasNextPage = response['hasNextPage'] as bool? ?? false;
      _endCursor = response['endCursor'] as String?;
      _error = null;
    } catch (error) {
      _error = error;
      debugPrint('Error loading opportunities: $error');
    } finally {
      _isLoading = false;
      _isLoadingMore = false;
      notifyListeners();
    }
  }
}
