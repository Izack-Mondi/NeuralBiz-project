import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:neuralbiz/data/api_client.dart';
import 'package:neuralbiz/data/sale_request_repository.dart';

void main() {
  test(
    'market filters parse fields from the backend response fixture',
    () async {
      final fixture = jsonDecode(
        await File('test/fixtures/market_posts.json').readAsString(),
      ) as Map<String, dynamic>;
      final client = ApiClient(
        client: MockClient((request) async {
          if (request.url.path == '/health') {
            return http.Response('{"status":"ok"}', 200);
          }
          return http.Response(jsonEncode(fixture), 200);
        }),
      )..accessToken = 'test-access-token';

      final result = await client.getMarketPosts(
        type: 'PRODUCT',
        sector: 'AGRICULTURE',
        category: 'Produce',
        county: 'Machakos',
        search: 'tomatoes',
        minPrice: 100,
        maxPrice: 200,
        first: 10,
      );

      expect(result.posts, hasLength(1));
      final post = result.posts.single;
      expect(post.type, 'PRODUCT');
      expect(post.category, 'Produce');
      expect(post.county, 'Machakos');
      expect(post.price, 150);
      expect(post.media.single.id, 'asset-1');
      expect(post.toListing().imageUrls, [
        'https://media.example/tomatoes.jpg',
      ]);
      expect(result.pageInfo.hasNextPage, isFalse);
    },
  );

  test(
    'sale request failures propagate instead of returning sample data',
    () async {
      final httpClient = MockClient((request) async {
        if (request.url.path == '/health') {
          return http.Response('{"status":"ok"}', 200);
        }
        return http.Response('{"message":"temporarily unavailable"}', 503);
      });
      final repository = SaleRequestRepository(ApiClient(client: httpClient));

      await expectLater(
        repository.loadRequests(),
        throwsA(
          isA<AppException>()
              .having((error) => error.statusCode, 'statusCode', 503)
              .having((error) => error.code, 'code', 'HTTP_503'),
        ),
      );
      expect(repository.requests, isEmpty);
      httpClient.close();
    },
  );
}
