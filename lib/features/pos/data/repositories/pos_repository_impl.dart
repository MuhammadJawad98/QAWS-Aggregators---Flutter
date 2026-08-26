import '../../../../core/errors/app_exception.dart';
import '../../domain/entities/pos_config.dart';
import '../../domain/repositories/pos_repository.dart';
import '../datasources/pos_remote_datasource.dart';

class PosRepositoryImpl implements PosRepository {
  PosRepositoryImpl(this._remote);

  final PosRemoteDataSource _remote;

  @override
  Future<List<PosConfig>> listConfigs(int userId) async {
    try {
      return await _remote.listConfigs(userId);
    } on AppException {
      rethrow;
    } catch (error) {
      throw UnknownException(cause: error);
    }
  }
}
