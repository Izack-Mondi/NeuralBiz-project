import 'package:flutter_test/flutter_test.dart';
import 'package:neuralbiz/data/media_upload_policy.dart';

void main() {
  test('uses the backend image and video size limits', () {
    expect(MediaUploadPolicy.maxBytesForKind('IMAGE'), 5 * 1024 * 1024);
    expect(MediaUploadPolicy.maxBytesForKind('VIDEO'), 100 * 1024 * 1024);
    expect(
      () => MediaUploadPolicy.maxBytesForKind('AUDIO'),
      throwsArgumentError,
    );
  });

  test('scales upload timeout with file size', () {
    expect(MediaUploadPolicy.timeoutForBytes(1024).inSeconds, 120);
    expect(
      MediaUploadPolicy.timeoutForBytes(20 * 1024 * 1024).inSeconds,
      greaterThan(120),
    );
    expect(MediaUploadPolicy.timeoutForBytes(100 * 1024 * 1024).inSeconds, 460);
  });
}
