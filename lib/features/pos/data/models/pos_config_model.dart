import '../../../../core/utils/json_values.dart';
import '../../domain/entities/pos_config.dart';

class PosConfigModel {
  const PosConfigModel({
    required this.configId,
    required this.configName,
    this.sessionId,
    this.sessionState,
    this.currentSessionState,
  });

  final int configId;
  final String configName;
  final int? sessionId;
  final String? sessionState;
  final String? currentSessionState;

  PosConfig toEntity() => PosConfig(
    configId: configId,
    configName: configName,
    sessionId: sessionId,
    sessionState: sessionState ?? currentSessionState,
  );

  static PosConfigModel? tryFromJson(dynamic raw) {
    final json = JsonValues.asMap(raw);
    if (json == null) return null;
    final configId = JsonValues.asIntOrNull(json['config_id']);
    if (configId == null) return null;
    return PosConfigModel(
      configId: configId,
      configName: JsonValues.asString(json['config_name'], fallback: 'POS'),
      sessionId: JsonValues.asIntOrNull(json['session_id']),
      sessionState: JsonValues.asStringOrNull(json['session_state']),
      currentSessionState: JsonValues.asStringOrNull(
        json['current_session_state'],
      ),
    );
  }
}

class PosListResponse {
  const PosListResponse({
    required this.code,
    required this.message,
    required this.configs,
  });

  final int code;
  final String message;
  final List<PosConfig> configs;

  factory PosListResponse.fromJson(dynamic raw) {
    final json = JsonValues.unwrapRpc(raw);
    final configs = JsonValues.asList(json['configs'])
        .map(PosConfigModel.tryFromJson)
        .whereType<PosConfigModel>()
        .map((item) => item.toEntity())
        .toList();
    return PosListResponse(
      code: JsonValues.asInt(json['code']),
      message: JsonValues.asString(json['message']),
      configs: configs,
    );
  }
}
