abstract class ImageRepository {
  Future<void> uploadImages({
    required int userId,
    required String orderId,
    required List<String> imagePaths,
    String notes = '',
  });
}
