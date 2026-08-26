import '../../../../core/networking/api_client.dart';
import '../../../../core/networking/api_endpoints.dart';
import '../../domain/entities/pos_config.dart';
import '../models/pos_config_model.dart';

class PosRemoteDataSource {
  PosRemoteDataSource(this._client);

  final ApiClient _client;

  Future<List<PosConfig>> listConfigs(int userId) async {
    final payload = await _client.postJson(
      ApiEndpoints.pos,
      data: {'user_id': userId},
    );
    final response = PosListResponse.fromJson(payload);
    ReconResult({'code': response.code, 'message': response.message})
        .ensureOk(allow: {204});
    return response.configs;
  }
}
