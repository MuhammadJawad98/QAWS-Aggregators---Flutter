import '../../../../core/errors/app_exception.dart';
import '../../../../core/services/connectivity_service.dart';
import '../../../../core/utils/json_values.dart';
import '../../domain/repositories/image_repository.dart';
import '../datasources/image_remote_datasource.dart';

class ImageRepositoryImpl implements ImageRepository {
  ImageRepositoryImpl(this._remote, this._connectivity);

  final ImageRemoteDataSource _remote;
  final ConnectivityService _connectivity;

  @override
  Future<void> uploadImages({
    required int userId,
    required String orderId,
    required List<String> imagePaths,
    String notes = '',
  }) async {
    if (!_connectivity.isOnline) {
      throw const NetworkException();
    }
    try {
      await _remote.upload(
        userId: userId,
        orderId: JsonValues.asInt(orderId),
        imagePaths: imagePaths,
        notes: notes,
      );
    } on AppException {
      rethrow;
    } catch (error) {
      throw UnknownException(cause: error);
    }
  }
}
