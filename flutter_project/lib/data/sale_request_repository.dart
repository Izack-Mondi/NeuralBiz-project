import 'package:flutter/foundation.dart';

import '../models/sale_request.dart';
import 'api_client.dart';

class SaleRequestRepository extends ChangeNotifier {
  SaleRequestRepository(this._apiClient);

  final ApiClient _apiClient;
  List<SaleRequest> _requests = <SaleRequest>[];

  List<SaleRequest> get requests => List.unmodifiable(_requests);

  Future<List<SaleRequest>> loadRequests({String? search}) async {
    final connection = await _apiClient.getMarketPosts(
      type: 'SALE_REQUEST',
      search: search,
    );
    _requests = connection.posts.map((post) {
      return SaleRequest(
        id: post.id,
        title: post.title,
        category: post.category,
        quantity: 'Flexible',
        budget: post.price == null ? 'Price flexible' : 'KSh ${post.price}',
        location: post.county,
        neededBy: 'Flexible',
        description: post.description ?? '',
        requesterName: post.ownerName,
        requesterId: '',
        status: SaleRequestStatus.open,
        urgency: SaleRequestUrgency.standard,
        imagePath: null,
        notes: null,
        createdAt: post.createdAt,
        connectionCount: 0,
      );
    }).toList();
    notifyListeners();
    return _requests;
  }

  void addRequest(SaleRequest request) {
    _requests = [request, ..._requests];
    notifyListeners();
  }
}
