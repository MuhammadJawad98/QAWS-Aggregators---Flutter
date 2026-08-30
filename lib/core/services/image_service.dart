import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:image/image.dart' as img;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../constants/app_constants.dart';
import '../errors/app_exception.dart';

class ImageService {
  const ImageService();

  Future<File> prepareForUpload(File source) async {
    if (!await source.exists()) {
      throw const ImageException(message: 'This image could not be found.');
    }

    final length = await source.length();
    if (length <= 0) {
      throw const ImageException(message: 'This image appears to be empty.');
    }

    try {
      final bytes = await source.readAsBytes();
      final result = await compute(
        _compressForUpload,
        _CompressRequest(
          bytes: bytes,
          maxWidth: AppConstants.maxImageWidth,
          maxHeight: AppConstants.maxImageHeight,
          quality: AppConstants.imageQuality,
          qualityFloor: AppConstants.imageQualityFloor,
          targetBytes: AppConstants.targetImageSizeBytes,
          maxBytes: AppConstants.maxImageSizeBytes,
        ),
      );
      if (result.error != null || result.bytes == null) {
        throw ImageException(
          message: result.error ?? 'This image could not be processed.',
        );
      }
      return await _writeTemp(result.bytes!);
    } on ImageException {
      rethrow;
    } catch (error) {
      throw ImageException(cause: error);
    }
  }

  Future<File> _writeTemp(Uint8List bytes) async {
    final dir = await getTemporaryDirectory();
    final name = 'qaws_${DateTime.now().microsecondsSinceEpoch}.jpg';
    final file = File(p.join(dir.path, name));
    await file.writeAsBytes(bytes, flush: true);
    return file;
  }
}

class _CompressRequest {
  const _CompressRequest({
    required this.bytes,
    required this.maxWidth,
    required this.maxHeight,
    required this.quality,
    required this.qualityFloor,
    required this.targetBytes,
    required this.maxBytes,
  });

  final Uint8List bytes;
  final int maxWidth;
  final int maxHeight;
  final int quality;
  final int qualityFloor;
  final int targetBytes;
  final int maxBytes;
}

class _CompressResult {
  const _CompressResult({this.bytes, this.error});

  final Uint8List? bytes;
  final String? error;
}

/// Runs in a background isolate so picking stays responsive.
_CompressResult _compressForUpload(_CompressRequest request) {
  try {
    final decoded = img.decodeImage(request.bytes);
    if (decoded == null) {
      return const _CompressResult(
        error: 'This file is not a supported image.',
      );
    }

    var processed = img.bakeOrientation(decoded);

    if (processed.width > request.maxWidth ||
        processed.height > request.maxHeight) {
      final landscape = processed.width >= processed.height;
      processed = img.copyResize(
        processed,
        width: landscape ? request.maxWidth : null,
        height: landscape ? null : request.maxHeight,
        interpolation: img.Interpolation.cubic,
      );
    }

    var quality = request.quality;
    var jpeg = img.encodeJpg(processed, quality: quality);

    while (jpeg.length > request.targetBytes &&
        quality > request.qualityFloor) {
      quality = (quality - 3).clamp(request.qualityFloor, request.quality);
      jpeg = img.encodeJpg(processed, quality: quality);
    }

    if (jpeg.length > request.maxBytes && quality > request.qualityFloor) {
      jpeg = img.encodeJpg(processed, quality: request.qualityFloor);
    }

    return _CompressResult(bytes: Uint8List.fromList(jpeg));
  } catch (_) {
    return const _CompressResult(
      error: 'We could not process this image. Please try another one.',
    );
  }
}
