import 'package:flutter_test/flutter_test.dart';

import 'package:qaws_aggregator/core/utils/validators.dart';

void main() {
  group('Validators.orderId', () {
    test('rejects empty and non-numeric values', () {
      expect(Validators.orderId(null), isNotNull);
      expect(Validators.orderId(''), isNotNull);
      expect(Validators.orderId('abc'), isNotNull);
      expect(Validators.orderId('0'), isNotNull);
    });

    test('accepts a positive integer order id', () {
      expect(Validators.orderId('875503'), isNull);
      expect(Validators.orderId(' 875503 '), isNull);
    });
  });
}
