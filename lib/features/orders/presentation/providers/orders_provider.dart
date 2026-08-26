import 'package:flutter/foundation.dart';

import '../../../../core/errors/app_exception.dart';
import '../../../../core/state/load_state.dart';
import '../../domain/entities/order.dart';
import '../../domain/entities/order_source.dart';
import '../../domain/entities/order_status.dart';
import '../../domain/repositories/order_repository.dart';
import '../../domain/services/order_query_service.dart';

class OrdersProvider extends ChangeNotifier {
  OrdersProvider(this._repository, {OrderQueryService? queryService})
    : _queryService = queryService ?? const OrderQueryService();

  final OrderRepository _repository;
  final OrderQueryService _queryService;

  LoadState _state = LoadState.initial;
  List<Order> _allOrders = const [];
  List<OrderSource> _sources = const [];
  int _orderCount = 0;
  OrderQuery _query = const OrderQuery();
  String? _errorMessage;
  int? _sessionId;

  LoadState get state => _state;
  OrderQuery get query => _query;
  String? get errorMessage => _errorMessage;
  List<Order> get allOrders => _allOrders;
  List<Order> get displayedOrders => _queryService.apply(_allOrders, _query);
  Map<OrderStatus, int> get statusCounts => _queryService.counts(_allOrders);
  List<OrderSource> get sources => _sources;
  List<String> get sourceNames => [
    for (final source in _sources) source.name,
  ];
  Map<String, int> get sourceCounts => {
    for (final source in _sources) source.name: source.count,
  };
  int get totalCount => _orderCount;
  bool get hasActiveFilters =>
      _query.search.trim().isNotEmpty || _query.sourceName != null;
  int? get sessionId => _sessionId;

  Order? orderById(String id) {
    for (final order in _allOrders) {
      if (order.id == id) return order;
    }
    return null;
  }

  Future<void> load(int sessionId, {bool refresh = false}) async {
    if (_state == LoadState.loading) return;
    _sessionId = sessionId;
    _state = LoadState.loading;
    if (!refresh) _errorMessage = null;
    notifyListeners();

    try {
      final page = await _repository.getOrders(sessionId);
      _sources = page.sources;
      _orderCount = page.orderCount;
      final sourceImages = <String, String>{
        for (final source in page.sources)
          if (source.imageUrl != null && source.imageUrl!.isNotEmpty)
            source.name: source.imageUrl!,
      };
      _allOrders = [
        for (final order in page.orders)
          order.sourceImageUrl != null
              ? order
              : order.copyWith(sourceImageUrl: sourceImages[order.sourceName]),
      ];
      _state = LoadState.success;
      _errorMessage = null;
    } catch (error) {
      _state = LoadState.error;
      _errorMessage = ErrorMapper.userMessage(error);
    }
    notifyListeners();
  }

  void setSearch(String value) {
    _query = _query.copyWith(search: value);
    notifyListeners();
  }

  void setSort(OrderSort sort) {
    _query = _query.copyWith(sort: sort);
    notifyListeners();
  }

  void setSource(String? sourceName) {
    _query = _query.copyWith(
      sourceName: sourceName,
      clearSource: sourceName == null,
    );
    notifyListeners();
  }

  void resetFilters() {
    _query = OrderQuery(sort: _query.sort);
    notifyListeners();
  }

  void replaceOrder(Order order) {
    final index = _allOrders.indexWhere((item) => item.id == order.id);
    if (index < 0) return;
    final next = [..._allOrders];
    next[index] = order;
    _allOrders = next;
    notifyListeners();
  }

  void removeOrder(String id) {
    Order? removed;
    _allOrders = _allOrders.where((item) {
      if (item.id != id) return true;
      removed = item;
      return false;
    }).toList();
    if (removed != null) {
      _orderCount = (_orderCount - 1).clamp(0, _orderCount);
      _sources = [
        for (final source in _sources)
          if (source.name != removed!.sourceName)
            source
          else if (source.count > 1)
            OrderSource(
              name: source.name,
              count: source.count - 1,
              imageUrl: source.imageUrl,
            ),
      ];
      if (_query.sourceName != null &&
          !_sources.any((source) => source.name == _query.sourceName)) {
        _query = _query.copyWith(clearSource: true);
      }
    }
    notifyListeners();
  }

  void clear() {
    _allOrders = const [];
    _sources = const [];
    _orderCount = 0;
    _sessionId = null;
    _state = LoadState.initial;
    _errorMessage = null;
    notifyListeners();
  }
}
