import 'package:flutter_test/flutter_test.dart';
import 'package:qaws_aggregator/core/networking/api_debug_logger.dart';

void main() {
  final debugLogger = ApiDebugLogger(maxValueChars: 20);

  test('builds a copy-paste curl for JSON posts', () {
    final curl = debugLogger.toCurl(
      method: 'POST',
      uri: Uri.parse('https://www.freshhouse.com.sa/api/qaws/recon/login'),
      headers: const {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      },
      body: const {'email': 'cashier', 'password': 'secret'},
    );

    expect(
      curl,
      contains(
        "curl -s -X POST 'https://www.freshhouse.com.sa/api/qaws/recon/login'",
      ),
    );
    expect(curl, contains("-H 'Content-Type: application/json'"));
    expect(curl, contains('cashier'));
    expect(curl, contains('secret'));
    expect(curl.contains('\n'), isFalse);
  });

  test('prints response JSON as a single copyable line', () {
    final line = debugLogger.toJsonLine({
      'jsonrpc': '2.0',
      'id': null,
      'result': {'code': 201, 'message': 'Invalid username or password:'},
    });

    expect(
      line,
      '{"jsonrpc":"2.0","id":null,"result":{"code":201,"message":"Invalid username or password:"}}',
    );
    expect(line.contains('\n'), isFalse);
  });

  test('truncates long base64-style values in curls', () {
    final curl = debugLogger.toCurl(
      method: 'POST',
      uri: Uri.parse('https://host/api/qaws/recon/order/upload'),
      body: {
        'images': [
          {'filename': '1.jpg', 'data': 'a' * 80},
        ],
      },
    );

    expect(curl, contains('1.jpg'));
    expect(curl, contains('80 chars'));
    expect(curl, isNot(contains('a' * 80)));
  });

  test('summarizes binary image downloads instead of dumping bytes', () {
    expect(
      debugLogger.toJsonLine(List<int>.filled(12, 255)),
      '<binary 12 bytes>',
    );
  });
}
