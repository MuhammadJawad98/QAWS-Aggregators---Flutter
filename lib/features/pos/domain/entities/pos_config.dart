class PosConfig {
  const PosConfig({
    required this.configId,
    required this.configName,
    this.sessionId,
    this.sessionState,
  });

  final int configId;
  final String configName;
  final int? sessionId;
  final String? sessionState;

  bool get hasOpenSession => sessionId != null;
}
