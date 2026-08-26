import 'dart:typed_data';

import '../entities/order.dart';
import '../entities/order_photo.dart';
import '../entities/session_orders.dart';

abstract class OrderRepository {
  Future<SessionOrders> getOrders(int sessionId);

  Future<Order> getOrder(String id);

  Future<Uint8List> downloadImage(OrderPhoto photo);
}
