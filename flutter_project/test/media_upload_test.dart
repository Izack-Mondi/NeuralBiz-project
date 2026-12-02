import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/testing.dart';
import 'package:neuralbiz/data/api_client.dart';
import 'package:neuralbiz/data/media_upload_policy.dart';

class _UploadAdapter implements HttpClientAdapter {
  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    expect(options.method, 'POST');
    expect(options.headers['Authorization'], 'Bearer test-token');
    expect(requestStream, isNotNull);
    await for (final _ in requestStream!) {
      // Consuming the request stream exercises Dio's send-progress callback.
    }
    return ResponseBody.fromString(
      jsonEncode({
        'assetId': 'asset-1',
        'url': 'https://media.example/asset-1',
        'kind': 'IMAGE',
        'mimeType': 'image/jpeg',
        'size': 3,
      }),
      200,
      headers: {
        Headers.contentTypeHeader: ['application/json'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

class _CancellableUploadAdapter implements HttpClientAdapter {
  final requestStarted = Completer<void>();

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) {
    requestStarted.complete();
    final response = Completer<ResponseBody>();
    cancelFuture?.then(
      (_) => response.completeError(
        DioException(requestOptions: options, type: DioExceptionType.cancel),
      ),
    );
    return response.future;
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  test('rejects an oversized image before starting a request', () async {
    final directory = await Directory.systemTemp.createTemp('neuralbiz-upload');
    final file = File('${directory.path}${Platform.pathSeparator}large.jpg');
    final handle = await file.open(mode: FileMode.write);
    await handle.truncate(MediaUploadPolicy.maxImageBytes + 1);
    await handle.close();
    final client = MockClient((_) async {
      fail('Oversized media must be rejected before the request starts.');
    });
    final api = ApiClient(client: client)..accessToken = 'test-token';

    await expectLater(
      api.uploadMedia(path: file.path, kind: 'IMAGE'),
      throwsA(
        isA<AppException>()
            .having((error) => error.code, 'code', 'MEDIA_TOO_LARGE')
            .having((error) => error.statusCode, 'statusCode', 413),
      ),
    );

    client.close();
    await directory.delete(recursive: true);
  });

  test('streams upload progress and parses the asset response', () async {
    final directory = await Directory.systemTemp.createTemp('neuralbiz-upload');
    final file = File('${directory.path}${Platform.pathSeparator}photo.jpg');
    await file.writeAsBytes([1, 2, 3]);
    final dio = Dio()..httpClientAdapter = _UploadAdapter();
    final api = ApiClient(mediaDio: dio)..accessToken = 'test-token';
    final progress = <double>[];

    final response = await api.uploadMedia(
      path: file.path,
      kind: 'IMAGE',
      onSendProgress: (sent, total) {
        if (total > 0) progress.add(sent / total);
      },
    );

    expect(response['assetId'], 'asset-1');
    expect(progress, isNotEmpty);
    expect(progress.last, 1);
    dio.close(force: true);
    await directory.delete(recursive: true);
  });

  test('converts an explicit cancel into an upload-cancelled error', () async {
    final directory = await Directory.systemTemp.createTemp('neuralbiz-upload');
    final file = File('${directory.path}${Platform.pathSeparator}photo.jpg');
    await file.writeAsBytes([1, 2, 3]);
    final adapter = _CancellableUploadAdapter();
    final dio = Dio()..httpClientAdapter = adapter;
    final api = ApiClient(mediaDio: dio)..accessToken = 'test-token';
    final cancelToken = CancelToken();

    final upload = api.uploadMedia(
      path: file.path,
      kind: 'IMAGE',
      cancelToken: cancelToken,
    );
    await adapter.requestStarted.future;
    cancelToken.cancel('test cancellation');

    await expectLater(
      upload,
      throwsA(
        isA<AppException>().having(
          (error) => error.code,
          'code',
          'UPLOAD_CANCELLED',
        ),
      ),
    );
    dio.close(force: true);
    await directory.delete(recursive: true);
  });
}
