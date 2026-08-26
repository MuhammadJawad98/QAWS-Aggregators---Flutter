import 'package:flutter/foundation.dart';

import '../../../../core/errors/app_exception.dart';
import '../../../../core/state/load_state.dart';
import '../../domain/entities/order.dart';
import '../../domain/repositories/order_repository.dart';

class OrderDetailProvider extends ChangeNotifier {
  OrderDetailProvider(this._repository);

  final OrderRepository _repository;

  LoadState _state = LoadState.initial;
  Order? _order;
  String? _errorMessage;

  LoadState get state => _state;
  Order? get order => _order;
  String? get errorMessage => _errorMessage;

  Future<void> load(String id, {Order? cached}) async {
    _state = LoadState.loading;
    _errorMessage = null;
    if (cached != null) _order = cached;
    notifyListeners();

    try {
      final remote = await _repository.getOrder(id);
      _order = cached?.mergedWith(remote) ?? remote;
      _state = LoadState.success;
    } catch (error) {
      if (cached != null) {
        _order = cached;
        _state = LoadState.success;
      } else {
        _state = LoadState.error;
        _errorMessage = ErrorMapper.userMessage(error);
      }
    }
    notifyListeners();
  }

  void apply(Order order) {
    _order = order;
    _state = LoadState.success;
    notifyListeners();
  }
}
