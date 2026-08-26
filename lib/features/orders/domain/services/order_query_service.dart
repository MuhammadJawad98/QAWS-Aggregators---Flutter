import '../entities/order.dart';
import '../entities/order_status.dart';

class OrderQuery {
  const OrderQuery({
    this.search = '',
    this.status,
    this.sourceName,
    this.sort = OrderSort.newest,
  });

  final String search;
  final OrderStatus? status;
  final String? sourceName;
  final OrderSort sort;

  OrderQuery copyWith({
    String? search,
    OrderStatus? status,
    String? sourceName,
    OrderSort? sort,
    bool clearStatus = false,
    bool clearSource = false,
  }) {
    return OrderQuery(
      search: search ?? this.search,
      status: clearStatus ? null : (status ?? this.status),
      sourceName: clearSource ? null : (sourceName ?? this.sourceName),
      sort: sort ?? this.sort,
    );
  }
}

class OrderQueryService {
  const OrderQueryService();

  List<Order> apply(List<Order> orders, OrderQuery query) {
    final needle = query.search.trim().toLowerCase();
    var result = orders.where((order) {
      if (query.status != null && order.status != query.status) {
        return false;
      }
      if (query.sourceName != null && order.sourceName != query.sourceName) {
        return false;
      }
      if (needle.isEmpty) return true;
      return order.id.toLowerCase().contains(needle) ||
          order.displayId.toLowerCase().contains(needle) ||
          order.sourceName.toLowerCase().contains(needle) ||
          order.receiptNumber.toLowerCase().contains(needle) ||
          (order.grubOrderId ?? '').toLowerCase().contains(needle) ||
          (order.grubSourceId ?? '').toLowerCase().contains(needle) ||
          (order.branch ?? '').toLowerCase().contains(needle) ||
          order.lines.any((line) => line.name.toLowerCase().contains(needle)) ||
          order.status.label.toLowerCase().contains(needle);
    }).toList();

    result.sort((a, b) {
      switch (query.sort) {
        case OrderSort.newest:
          return b.createdAt.compareTo(a.createdAt);
        case OrderSort.oldest:
          return a.createdAt.compareTo(b.createdAt);
        case OrderSort.displayId:
          return a.title.toLowerCase().compareTo(b.title.toLowerCase());
        case OrderSort.source:
          return a.sourceName.toLowerCase().compareTo(
            b.sourceName.toLowerCase(),
          );
      }
    });

    return result;
  }

  Map<OrderStatus, int> counts(List<Order> orders) {
    return {
      for (final status in OrderStatus.values)
        status: orders.where((order) => order.status == status).length,
    };
  }

  List<String> uniqueSources(List<Order> orders) {
    final names = <String>{};
    for (final order in orders) {
      final name = order.sourceName.trim();
      if (name.isNotEmpty) names.add(name);
    }
    final result = names.toList()
      ..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
    return result;
  }

  Map<String, int> sourceCounts(List<Order> orders) {
    final counts = <String, int>{};
    for (final order in orders) {
      final name = order.sourceName.trim();
      if (name.isEmpty) continue;
      counts[name] = (counts[name] ?? 0) + 1;
    }
    return counts;
  }
}
