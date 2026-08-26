import 'package:flutter_test/flutter_test.dart';
import 'package:qaws_aggregator/core/utils/json_values.dart';

void main() {
  test('treats Odoo false as null', () {
    expect(JsonValues.asIntOrNull(false), isNull);
    expect(JsonValues.asIntOrNull(null), isNull);
    expect(JsonValues.asIntOrNull('43128'), 43128);
    expect(JsonValues.asString(false), '');
    expect(JsonValues.asStringOrNull(false), isNull);
    expect(JsonValues.asMap(false), isNull);
    expect(JsonValues.asList(false), isEmpty);
  });

  test('unwraps jsonrpc result envelopes', () {
    final data = JsonValues.unwrapRpc({
      'jsonrpc': '2.0',
      'id': null,
      'result': {'code': 200, 'user_id': 12761},
    });
    expect(data['code'], 200);
    expect(data['user_id'], 12761);
  });
}
