import 'dart:convert';
import 'dart:io';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/networking/api_client.dart';
import '../../../../core/networking/api_endpoints.dart';

class ImageRemoteDataSource {
  ImageRemoteDataSource(this._client);

  final ApiClient _client;

  Future<void> upload({
    required int userId,
    required int orderId,
    required List<String> imagePaths,
    String notes = '',
  }) async {
    if (imagePaths.length < AppConstants.minImageCount ||
        imagePaths.length > AppConstants.maxImageCount) {
      throw const ValidationException(
        'Add between 3 and 6 photos before submitting.',
      );
    }

    final images = <Map<String, String>>[];
    for (var i = 0; i < imagePaths.length; i++) {
      final bytes = await File(imagePaths[i]).readAsBytes();
      images.add({'filename': '${i + 1}.jpg', 'data': base64Encode(bytes)});
    }

    final payload = <String, dynamic>{
      'user_id': userId,
      'order_id': orderId,
      'images': images,
      'notes': notes.trim(),
    };

    final result = ReconResult(
      await _client.postJson(ApiEndpoints.uploadImages, data: payload),
    );
    result.ensureOk();
  }
}
