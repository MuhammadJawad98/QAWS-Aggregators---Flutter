import '../entities/pos_config.dart';

abstract class PosRepository {
  Future<List<PosConfig>> listConfigs(int userId);
}
