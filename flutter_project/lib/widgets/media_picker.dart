import 'dart:io';
import 'dart:developer' as developer;

import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:video_compress/video_compress.dart';
import 'package:video_player/video_player.dart';

import '../data/media_upload_policy.dart';

class MediaPickerException implements Exception {
  const MediaPickerException(this.message, {this.permanentlyDenied = false});

  final String message;
  final bool permanentlyDenied;

  @override
  String toString() => message;
}

class MediaPicker {
  static final ImagePicker _picker = ImagePicker();

  static Future<String?> pickImage() async {
    await _requestGalleryPermission(isVideo: false);
    final XFile? file = await _picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1920,
      maxHeight: 1080,
      imageQuality: 85,
    );

    if (file == null) return null;

    final size = await File(file.path).length();
    if (size > MediaUploadPolicy.maxImageBytes) {
      throw const MediaPickerException('Choose an image smaller than 5 MB.');
    }
    return file.path;
  }

  static Future<String?> pickVideo() async {
    await _requestGalleryPermission(isVideo: true);
    final XFile? file = await _picker.pickVideo(
      source: ImageSource.gallery,
      maxDuration: MediaUploadPolicy.maxVideoDuration,
    );

    if (file == null) return null;

    final video = File(file.path);
    final size = await video.length();
    if (size > MediaUploadPolicy.maxVideoBytes) {
      throw const MediaPickerException('Choose a video smaller than 100 MB.');
    }

    final controller = VideoPlayerController.file(video);
    late final Duration duration;
    try {
      await controller.initialize();
      duration = controller.value.duration;
    } finally {
      await controller.dispose();
    }
    if (duration > MediaUploadPolicy.maxVideoDuration) {
      throw const MediaPickerException(
        'Choose a video that is 10 minutes or shorter.',
      );
    }

    return file.path;
  }

  static Future<String> compressVideoForUpload(String path) async {
    final original = File(path);
    final originalSize = await original.length();
    if (originalSize > MediaUploadPolicy.maxVideoBytes) {
      throw const MediaPickerException('Videos must be smaller than 100 MB.');
    }

    try {
      final result = await VideoCompress.compressVideo(
        path,
        quality: VideoQuality.MediumQuality,
        deleteOrigin: false,
        includeAudio: true,
      );
      final compressedPath = result?.path;
      if (compressedPath == null || compressedPath == path) return path;

      final compressed = File(compressedPath);
      if (!await compressed.exists()) return path;
      final compressedSize = await compressed.length();
      if (compressedSize == 0 ||
          compressedSize >= originalSize ||
          compressedSize > MediaUploadPolicy.maxVideoBytes) {
        return path;
      }
      return compressedPath;
    } catch (error, stackTrace) {
      developer.log(
        'Video compression failed.',
        name: 'NeuralBiz.MediaPicker',
        error: error,
        stackTrace: stackTrace,
      );
      throw const MediaPickerException(
        'Could not compress this video. Please try another clip.',
      );
    }
  }

  static Future<String?> generateAndCacheVideoThumbnail(String path) async {
    try {
      final video = File(path);
      if (!await video.exists()) return null;

      final cacheDirectory = await getTemporaryDirectory();
      final thumbnailDirectory = Directory(
        '${cacheDirectory.path}${Platform.pathSeparator}neuralbiz_video_thumbnails',
      );
      await thumbnailDirectory.create(recursive: true);
      final stat = await video.stat();
      final fileName = path
          .split(Platform.pathSeparator)
          .last
          .replaceAll(RegExp(r'[^A-Za-z0-9._-]'), '_');
      final key =
          '${stat.modified.microsecondsSinceEpoch}_${await video.length()}_$fileName';
      final thumbnailPath =
          '${thumbnailDirectory.path}${Platform.pathSeparator}$key.jpg';
      final cachedThumbnail = File(thumbnailPath);
      if (await cachedThumbnail.exists() &&
          await cachedThumbnail.length() > 0) {
        return thumbnailPath;
      }

      final generated = await VideoCompress.getFileThumbnail(
        path,
        quality: 80,
        position: 0,
      );
      if (!await generated.exists() || await generated.length() == 0) {
        return null;
      }
      await generated.copy(thumbnailPath);
      return thumbnailPath;
    } catch (error, stackTrace) {
      developer.log(
        'Could not generate video thumbnail.',
        name: 'NeuralBiz.MediaPicker',
        error: error,
        stackTrace: stackTrace,
      );
      throw const MediaPickerException(
        'Could not prepare a preview for this video. Please choose another clip.',
      );
    }
  }

  static Future<void> showPickerError(
    BuildContext context,
    Object error,
  ) async {
    if (!context.mounted) return;
    if (error is MediaPickerException && error.permanentlyDenied) {
      await showDialog<void>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('Gallery permission needed'),
          content: Text(error.message),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Not now'),
            ),
            FilledButton(
              onPressed: () async {
                Navigator.of(dialogContext).pop();
                await openAppSettings();
              },
              child: const Text('Open settings'),
            ),
          ],
        ),
      );
      return;
    }

    ScaffoldMessenger.maybeOf(
      context,
    )?.showSnackBar(SnackBar(content: Text('Could not select media: $error')));
  }

  static Future<void> _requestGalleryPermission({required bool isVideo}) async {
    if (!Platform.isAndroid) return;
    final sdkInt = (await DeviceInfoPlugin().androidInfo).version.sdkInt;
    final permission = sdkInt >= 33
        ? (isVideo ? Permission.videos : Permission.photos)
        : Permission.storage;
    final status = await permission.request();
    if (status.isGranted || status.isLimited) return;

    final permanentlyDenied = status.isPermanentlyDenied || status.isRestricted;
    throw MediaPickerException(
      permanentlyDenied
          ? 'Gallery access is blocked. Open settings and allow access to photos and videos.'
          : 'Gallery access was denied. Allow access to select media.',
      permanentlyDenied: permanentlyDenied,
    );
  }
}
