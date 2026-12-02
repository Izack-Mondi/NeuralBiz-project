class MediaUploadPolicy {
  const MediaUploadPolicy._();

  static const int maxImageBytes = 5 * 1024 * 1024;
  static const int maxVideoBytes = 100 * 1024 * 1024;
  static const Duration maxVideoDuration = Duration(minutes: 10);

  static int maxBytesForKind(String kind) {
    return switch (kind.toUpperCase()) {
      'IMAGE' => maxImageBytes,
      'VIDEO' => maxVideoBytes,
      _ => throw ArgumentError.value(kind, 'kind', 'Unsupported media kind'),
    };
  }

  static Duration timeoutForBytes(int bytes) {
    final seconds = ((bytes / (256 * 1024)).ceil() + 60)
        .clamp(120, 600)
        .toInt();
    return Duration(seconds: seconds);
  }
}
