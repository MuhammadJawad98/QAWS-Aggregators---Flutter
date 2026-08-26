import 'dart:io';
import 'dart:typed_data';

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
      final decoded = img.decodeImage(bytes);
      if (decoded == null) {
        throw const ImageException(
          message: 'This file is not a supported image.',
        );
      }

      var processed = decoded;
      if (processed.width > AppConstants.maxImageWidth ||
          processed.height > AppConstants.maxImageHeight) {
        processed = img.copyResize(
          processed,
          width: processed.width >= processed.height
              ? AppConstants.maxImageWidth
              : null,
          height: processed.height > processed.width
              ? AppConstants.maxImageHeight
              : null,
          interpolation: img.Interpolation.linear,
        );
      }

      final jpeg = img.encodeJpg(processed, quality: AppConstants.imageQuality);
      if (jpeg.length > AppConstants.maxImageSizeBytes) {
        final tighter = img.encodeJpg(processed, quality: 70);
        return await _writeTemp(tighter, source.path);
      }
      return await _writeTemp(jpeg, source.path);
    } on ImageException {
      rethrow;
    } catch (error) {
      throw ImageException(cause: error);
    }
  }

  Future<File> _writeTemp(List<int> bytes, String originalPath) async {
    final dir = await getTemporaryDirectory();
    final name =
        'qaws_${DateTime.now().millisecondsSinceEpoch}${p.extension(originalPath).isEmpty ? '.jpg' : '.jpg'}';
    final file = File(p.join(dir.path, name));
    await file.writeAsBytes(Uint8List.fromList(bytes), flush: true);
    return file;
  }
}
