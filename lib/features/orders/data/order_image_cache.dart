import 'dart:typed_data';

import '../domain/entities/order_photo.dart';
import '../domain/repositories/order_repository.dart';

class OrderImageCache {
  OrderImageCache(this._repository);

  final OrderRepository _repository;
  final Map<int, Uint8List> _bytes = {};
  final Map<int, Future<Uint8List>> _inflight = {};

  Uint8List? peek(int imageId) => _bytes[imageId];

  Future<Uint8List> load(OrderPhoto photo) {
    final cached = _bytes[photo.id];
    if (cached != null) return Future.value(cached);

    return _inflight.putIfAbsent(photo.id, () async {
      try {
        final data = await _repository.downloadImage(photo);
        _bytes[photo.id] = data;
        return data;
      } finally {
        _inflight.remove(photo.id);
      }
    });
  }

  void evict(int imageId) {
    _bytes.remove(imageId);
    _inflight.remove(imageId);
  }
}
