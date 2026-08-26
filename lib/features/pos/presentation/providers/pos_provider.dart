import 'package:flutter/foundation.dart';

import '../../../../core/errors/app_exception.dart';
import '../../../../core/services/session_service.dart';
import '../../../../core/state/load_state.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../domain/entities/pos_config.dart';
import '../../domain/repositories/pos_repository.dart';

class PosProvider extends ChangeNotifier {
  PosProvider(this._repository, this._session, {required this.auth});

  final PosRepository _repository;
  final SessionService _session;
  final AuthProvider auth;

  LoadState _state = LoadState.initial;
  List<PosConfig> _configs = const [];
  PosConfig? _selected;
  String? _errorMessage;

  LoadState get state => _state;
  List<PosConfig> get configs => _configs;
  PosConfig? get selected => _selected;
  String? get errorMessage => _errorMessage;
  bool get hasSelection => _selected?.hasOpenSession == true;
  List<PosConfig> get openConfigs =>
      _configs.where((item) => item.hasOpenSession).toList();

  Future<void> load() async {
    final userId = auth.user?.userId;
    if (userId == null || userId == 0) {
      _state = LoadState.error;
      _errorMessage = 'Please sign in again.';
      notifyListeners();
      return;
    }

    _state = LoadState.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      _configs = await _repository.listConfigs(userId);
      PosConfig? match;
      final snapshot = await _session.read();
      if (snapshot.selectedConfigId != null) {
        for (final item in _configs) {
          if (item.configId == snapshot.selectedConfigId &&
              item.hasOpenSession) {
            match = item;
            break;
          }
        }
      }
      final open = _configs.where((item) => item.hasOpenSession).toList();
      match ??= open.length == 1 ? open.first : null;
      _selected = match;
      if (match != null) {
        await _session.saveSelectedConfigId(match.configId);
      }
      _state = LoadState.success;
    } catch (error) {
      _state = LoadState.error;
      _errorMessage = ErrorMapper.userMessage(error);
    }
    notifyListeners();
  }

  Future<void> select(PosConfig config) async {
    if (!config.hasOpenSession) return;
    _selected = config;
    await _session.saveSelectedConfigId(config.configId);
    notifyListeners();
  }

  Future<void> clear() async {
    _selected = null;
    _configs = const [];
    _state = LoadState.initial;
    await _session.saveSelectedConfigId(null);
    notifyListeners();
  }
}
