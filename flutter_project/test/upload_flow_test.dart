import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:neuralbiz/data/api_client.dart';

class _UploadResponse {
  const _UploadResponse(this.statusCode, this.body);

  final int statusCode;
  final Map<String, dynamic> body;
}

class _UploadAdapter implements HttpClientAdapter {
  _UploadAdapter(this.responses, {this.requiredMultipartField});

  final List<_UploadResponse> responses;
  final String? requiredMultipartField;
  int requestCount = 0;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requestCount++;
    expect(options.method, 'POST');
    expect(options.headers['Authorization'], 'Bearer test-token');
    final requestBytes = <int>[];
    if (requestStream != null) {
      await for (final chunk in requestStream) {
        requestBytes.addAll(chunk);
      }
    }
    if (requiredMultipartField case final field?) {
      expect(
        utf8.decode(requestBytes, allowMalformed: true),
        contains('name="$field"'),
      );
    }
    final response = responses.removeAt(0);
    return ResponseBody.fromString(
      jsonEncode(response.body),
      response.statusCode,
      headers: const {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  test(
    'upload returns assetId, reports progress, and supports a manual retry',
    () async {
      final directory = await Directory.systemTemp.createTemp(
        'neuralbiz-upload-flow',
      );
      final file = File('${directory.path}${Platform.pathSeparator}photo.jpg');
      await file.writeAsBytes([1, 2, 3, 4]);
      final fixture = jsonDecode(
        await File('test/fixtures/upload_image.json').readAsString(),
      ) as Map<String, dynamic>;
      final adapter = _UploadAdapter([
        const _UploadResponse(503, {
          'code': 'TEMPORARY',
          'message': 'Try again',
        }),
        _UploadResponse(201, fixture),
      ]);
      final dio = Dio()..httpClientAdapter = adapter;
      final api = ApiClient(mediaDio: dio)..accessToken = 'test-token';
      final progress = <double>[];

      await expectLater(
        api.uploadMedia(path: file.path, kind: 'IMAGE'),
        throwsA(
          isA<ApiException>()
              .having((error) => error.statusCode, 'statusCode', 503)
              .having((error) => error.code, 'code', 'TEMPORARY'),
        ),
      );
      final result = await api.uploadMedia(
        path: file.path,
        kind: 'IMAGE',
        onSendProgress: (sent, total) {
          if (total > 0) progress.add(sent / total);
        },
      );

      expect(result['assetId'], 'asset-image-1');
      expect(adapter.requestCount, 2);
      expect(progress, isNotEmpty);
      expect(progress.last, 1);
      dio.close(force: true);
      await directory.delete(recursive: true);
    },
  );

  test('video upload sends a thumbnail and parses its URL', () async {
    final directory = await Directory.systemTemp.createTemp(
      'neuralbiz-upload-video',
    );
    final file = File('${directory.path}${Platform.pathSeparator}demo.mp4');
    final thumbnail = File(
      '${directory.path}${Platform.pathSeparator}demo.jpg',
    );
    await file.writeAsBytes([1, 2, 3, 4]);
    await thumbnail.writeAsBytes([5, 6, 7]);
    final fixture = jsonDecode(
      await File('test/fixtures/upload_video.json').readAsString(),
    ) as Map<String, dynamic>;
    final dio = Dio()
      ..httpClientAdapter = _UploadAdapter([
        _UploadResponse(201, fixture),
      ], requiredMultipartField: 'thumbnail');
    final api = ApiClient(mediaDio: dio)..accessToken = 'test-token';

    final response = await api.uploadMedia(
      path: file.path,
      kind: 'VIDEO',
      thumbnailPath: thumbnail.path,
    );

    expect(response['assetId'], 'asset-video-1');
    expect(
      response['thumbnailUrl'],
      'http://localhost:3000/media/files/asset-video-1.jpg',
    );
    dio.close(force: true);
    await directory.delete(recursive: true);
  });
}
