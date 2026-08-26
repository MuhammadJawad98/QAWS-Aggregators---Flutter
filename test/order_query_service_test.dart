import 'package:flutter_test/flutter_test.dart';
import 'package:qaws_aggregator/features/orders/domain/entities/order.dart';
import 'package:qaws_aggregator/features/orders/domain/entities/order_status.dart';
import 'package:qaws_aggregator/features/orders/domain/services/order_query_service.dart';

Order _order({
  required String id,
  required String displayId,
  required String sourceName,
  required OrderStatus status,
  required DateTime createdAt,
}) {
  return Order(
    id: id,
    displayId: displayId,
    sourceName: sourceName,
    receiptNumber: 'Order $id',
    createdAt: createdAt,
    amount: 100,
    status: status,
    imageCount: status == OrderStatus.submitted ? 3 : 0,
    branch: 'Branch 12',
  );
}

void main() {
  const service = OrderQueryService();
  final now = DateTime(2026, 8, 25, 10);
  final orders = [
    _order(
      id: '2',
      displayId: 'HS-12345',
      sourceName: 'HungerStation',
      status: OrderStatus.pending,
      createdAt: now,
    ),
    _order(
      id: '1',
      displayId: 'JZ-100',
      sourceName: 'Jahez',
      status: OrderStatus.submitted,
      createdAt: now.subtract(const Duration(days: 1)),
    ),
  ];

  test('filters by status and search', () {
    final result = service.apply(
      orders,
      const OrderQuery(search: 'jahez', status: OrderStatus.submitted),
    );
    expect(result, hasLength(1));
    expect(result.first.id, '1');
  });

  test('sorts by newest first', () {
    final result = service.apply(orders, const OrderQuery());
    expect(result.first.id, '2');
  });

  test('filters by unique source name', () {
    final result = service.apply(orders, const OrderQuery(sourceName: 'Jahez'));
    expect(result, hasLength(1));
    expect(result.first.sourceName, 'Jahez');
  });

  test('lists unique sources alphabetically', () {
    expect(service.uniqueSources(orders), ['HungerStation', 'Jahez']);
    expect(service.sourceCounts(orders)['HungerStation'], 1);
  });

  test('sorts by source', () {
    final result = service.apply(
      orders,
      const OrderQuery(sort: OrderSort.source),
    );
    expect(result.first.sourceName, 'HungerStation');
  });

  test('counts statuses', () {
    final counts = service.counts(orders);
    expect(counts[OrderStatus.pending], 1);
    expect(counts[OrderStatus.submitted], 1);
  });
}
