import '../../../../core/networking/api_client.dart';
import '../../../../core/networking/api_endpoints.dart';
import '../models/login_response.dart';
import '../models/user_model.dart';

class AuthRemoteDataSource {
  AuthRemoteDataSource(this._client);

  final ApiClient _client;

  Future<UserModel> login({
    required String email,
    required String password,
  }) async {
    final payload = await _client.postJson(
      ApiEndpoints.login,
      data: {'email': email.trim(), 'password': password},
    );
    final response = LoginResponse.fromJson(payload);
    ReconResult({'code': response.code, 'message': response.message})
        .ensureOk();
    return response.toUser(email.trim());
  }
}
