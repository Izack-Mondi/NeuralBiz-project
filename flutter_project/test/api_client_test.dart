import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:neuralbiz/data/api_client.dart';
import 'package:neuralbiz/widgets/feedback/neuralbiz_error_state.dart';

http.Response _healthyResponse() => http.Response('{"status":"ok"}', 200);

http.Response _feedResponse() => http.Response(
  jsonEncode({
    'data': {
      'homeFeed': {
        'edges': <Object>[],
        'pageInfo': {'hasNextPage': false, 'endCursor': null},
      },
    },
  }),
  200,
);

http.Response _marketResponse() => http.Response(
  jsonEncode({
    'data': {
      'posts': {
        'edges': <Object>[],
        'pageInfo': {'hasNextPage': false, 'endCursor': null},
      },
    },
  }),
  200,
);

void main() {
  test('parses the backend home-feed fixture', () async {
    final fixture = jsonDecode(
      await File('test/fixtures/home_feed.json').readAsString(),
    ) as Map<String, dynamic>;
    final client = MockClient((request) async {
      if (request.url.path == '/health') return _healthyResponse();
      return http.Response(jsonEncode(fixture), 200);
    });
    final api = ApiClient(client: client)..accessToken = 'test-token';

    final result = await api.getHomeFeed();

    expect(result.edges, hasLength(1));
    expect(result.edges.single.node.product?.name, 'Fresh tomatoes');
    expect(result.edges.single.node.author.fullName, 'NeuralBiz Seller');
    expect(
      result.edges.single.node.mediaUrl,
      'https://media.example/tomatoes.jpg',
    );
    expect(result.edges.single.node.product?.price, 150);
    client.close();
  });

  test('preserves GraphQL error code, message, and HTTP status', () async {
    final fixture = jsonDecode(
      await File('test/fixtures/graphql_unauthenticated.json').readAsString(),
    ) as Map<String, dynamic>;
    final client = MockClient((request) async {
      if (request.url.path == '/health') return _healthyResponse();
      return http.Response(jsonEncode(fixture), 401);
    });
    final api = ApiClient(client: client);

    await expectLater(
      api.getHomeFeed(),
      throwsA(
        isA<AppException>()
            .having((error) => error.code, 'code', 'UNAUTHENTICATED')
            .having((error) => error.statusCode, 'statusCode', 401)
            .having(
              (error) => error.message,
              'message',
              'Please log in to continue.',
            )
            .having(
              (error) => error.friendlyMessage,
              'friendlyMessage',
              'Please sign in again to continue.',
            ),
      ),
    );
    client.close();
  });

  test('retries feed reads at most three times for HTTP 503', () async {
    var healthRequests = 0;
    var feedRequests = 0;
    final client = MockClient((request) async {
      if (request.url.path == '/health') {
        healthRequests++;
        return _healthyResponse();
      }
      feedRequests++;
      if (feedRequests < 3) {
        return http.Response('{"message":"Server waking"}', 503);
      }
      return _feedResponse();
    });

    final api = ApiClient(client: client);

    final result = await api.getHomeFeed();

    expect(result.edges, isEmpty);
    expect(healthRequests, 1);
    expect(feedRequests, 3);
    client.close();
  });

  test(
    'health warm-up retries transient read errors at most three times',
    () async {
      var healthRequests = 0;
      final client = MockClient((request) async {
        if (request.url.path == '/health') {
          healthRequests++;
          if (healthRequests < 3) {
            return http.Response('{"message":"temporarily unavailable"}', 503);
          }
          return _healthyResponse();
        }
        return _feedResponse();
      });
      final api = ApiClient(client: client);

      await api.warmUp();

      expect(healthRequests, 3);
      client.close();
    },
  );

  test('retries market reads at most three times for HTTP 503', () async {
    var healthRequests = 0;
    var marketRequests = 0;
    final client = MockClient((request) async {
      if (request.url.path == '/health') {
        healthRequests++;
        return _healthyResponse();
      }
      marketRequests++;
      if (marketRequests < 3) {
        return http.Response('{"message":"Server waking"}', 503);
      }
      return _marketResponse();
    });
    final api = ApiClient(client: client);

    final result = await api.getMarketPosts();

    expect(result.posts, isEmpty);
    expect(healthRequests, 1);
    expect(marketRequests, 3);
    client.close();
  });

  test('retries feed reads on socket errors', () async {
    var feedRequests = 0;
    final client = MockClient((request) async {
      if (request.url.path == '/health') return _healthyResponse();
      feedRequests++;
      if (feedRequests < 3) throw const SocketException('offline');
      return _feedResponse();
    });
    final api = ApiClient(client: client);

    final result = await api.getHomeFeed();

    expect(result.edges, isEmpty);
    expect(feedRequests, 3);
    client.close();
  });

  test('does not retry mutations on HTTP 503', () async {
    var requests = 0;
    final client = MockClient((_) async {
      requests++;
      return http.Response('{"message":"Server waking"}', 503);
    });
    final api = ApiClient(client: client);

    await expectLater(
      api.register(
        fullName: 'Test User',
        email: 'test@example.com',
        phoneNumber: '+254700000000',
      ),
      throwsA(
        isA<AppException>()
            .having((error) => error.code, 'code', 'HTTP_503')
            .having((error) => error.statusCode, 'statusCode', 503),
      ),
    );
    expect(requests, 1);
    client.close();
  });

  testWidgets('friendly error shows its code and a working Retry button', (
    tester,
  ) async {
    var retried = false;
    const error = ApiException(
      'The server is waking up.',
      code: 'HTTP_503',
      statusCode: 503,
      retryable: true,
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: NeuralBizErrorState(
            title: error.friendlyMessage,
            technicalCode: error.technicalCode,
            onRetry: () => retried = true,
          ),
        ),
      ),
    );

    expect(find.text(error.friendlyMessage), findsOneWidget);
    expect(find.text('HTTP_503 · HTTP 503'), findsOneWidget);
    await tester.tap(find.text('Retry'));
    expect(retried, isTrue);
  });
}
