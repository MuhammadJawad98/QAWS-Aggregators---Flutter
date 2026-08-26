import 'order.dart';
import 'order_source.dart';

class SessionOrders {
  const SessionOrders({
    required this.orders,
    required this.orderCount,
    required this.sources,
  });

  final List<Order> orders;
  final int orderCount;
  final List<OrderSource> sources;
}
