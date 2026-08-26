import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:qaws_aggregator/features/auth/data/models/login_response.dart';
import 'package:qaws_aggregator/features/orders/data/models/order_model.dart';
import 'package:qaws_aggregator/features/orders/domain/entities/order_status.dart';
import 'package:qaws_aggregator/features/pos/data/models/pos_config_model.dart';

void main() {
  test('parses jsonrpc login response', () {
    final response = LoginResponse.fromJson(
      jsonDecode('''
{
  "jsonrpc": "2.0",
  "id": null,
  "result": {
    "code": 200,
    "message": "Login successful",
    "user_id": 12761
  }
}
'''),
    );

    expect(response.code, 200);
    expect(response.userId, 12761);
    expect(response.toUser('cashier').id, '12761');
  });

  test('parses jsonrpc pos configs including open sessions', () {
    final response = PosListResponse.fromJson(
      jsonDecode('''
{
  "jsonrpc": "2.0",
  "id": null,
  "result": {
    "code": 200,
    "message": "Pos Configs Found",
    "configs": [
      {
        "config_id": 70,
        "config_name": "[2110] FH - Khobar AlSheikh Avenue",
        "session_id": 6818,
        "session_state": "opened",
        "current_session_state": "opened"
      },
      {
        "config_id": "71",
        "config_name": "Closed register",
        "session_id": false,
        "session_state": false
      }
    ]
  }
}
'''),
    );

    expect(response.configs, hasLength(2));
    expect(response.configs.first.configId, 70);
    expect(response.configs.first.sessionId, 6818);
    expect(response.configs.first.hasOpenSession, isTrue);
    expect(response.configs.last.sessionId, isNull);
    expect(response.configs.last.hasOpenSession, isFalse);
  });

  test('parses jsonrpc session orders and skips invalid rows', () {
    final response = SessionOrdersResponse.fromJson(
      jsonDecode('''
{
  "jsonrpc": "2.0",
  "id": null,
  "result": {
    "code": 200,
    "message": "Orders Found",
    "orders": [
      {
        "order_id": 875503,
        "grub_order_id": "1409864987463901184",
        "grub_displayid": "187159206",
        "grub_source_name": "Ninja",
        "grub_source_id": "187159206",
        "receipt_number": "260-70-081994",
        "amount_total": 43.0,
        "state": "done",
        "date_order": "2026-08-26 11:40:07",
        "session_id": 6818,
        "config_id": 70,
        "branch": "[2110] FH - Khobar AlSheikh Avenue",
        "status": "pending",
        "image_count": 0,
        "image_url": "https://freshhouse.com.sa/logos/ninja.png"
      },
      {
        "order_id": "875440",
        "grub_order_id": 1409863093381160960,
        "grub_displayid": 1096904892,
        "grub_source_name": "HungerStation",
        "grub_source_id": "SFNfU0EtNjQwODU-_-oma_461bc4f6-5ad8-5ca8-a665-6c32248edc59-_-me-sa",
        "receipt_number": "260-70-081990",
        "amount_total": "43",
        "state": "done",
        "date_order": "2026-08-26 11:32:35",
        "session_id": "6818",
        "config_id": "70",
        "branch": "[2110] FH - Khobar AlSheikh Avenue",
        "status": "pending",
        "image_count": "0"
      },
      false,
      {
        "order_id": false
      }
    ]
  }
}
'''),
    );

    expect(response.orders, hasLength(2));
    expect(response.orders.first.id, '875503');
    expect(response.orders.first.displayId, '187159206');
    expect(response.orders.first.sourceName, 'Ninja');
    expect(response.orders.first.amount, 43);
    expect(response.orders.first.status, OrderStatus.pending);
    expect(response.orders.first.sessionId, 6818);
    expect(response.orders.first.createdAt, DateTime(2026, 8, 26, 11, 40, 7));
    expect(response.orders.last.displayId, '1096904892');
    expect(response.orders.last.grubOrderId, '1409863093381160960');
  });

  test('parses order lines from list and detail payloads', () {
    final list = SessionOrdersResponse.fromJson({
      'code': 200,
      'orders': [
        {
          'order_id': 875752,
          'grub_displayid': '2058769474',
          'grub_source_name': 'HungerStation',
          'receipt_number': '260-70-082008',
          'amount_total': 43.0,
          'date_order': '2026-08-26 12:19:50',
          'status': 'pending',
          'order_lines': [
            {
              'product': 'Make your own Bowl',
              'name': 'Make your own Bowl',
              'quantity': 1.0,
              'image_url': 'https://freshhouse.com.sa/web/image/product.product/12/image_128',
            },
            {
              'product': 'Water',
              'quantity': '2',
              'image_url': '/web/image/product.product/44/image_128',
            },
            {'product': 'No photo', 'quantity': 1, 'image_url': false},
            false,
          ],
        },
      ],
    });
    expect(list.orders.first.lines, hasLength(3));
    expect(list.orders.first.lines.first.name, 'Make your own Bowl');
    expect(list.orders.first.lines.first.quantity, 1);
    expect(
      list.orders.first.lines.first.imageUrl,
      'https://freshhouse.com.sa/web/image/product.product/12/image_128',
    );
    expect(
      list.orders.first.lines[1].imageUrl,
      'https://www.freshhouse.com.sa/web/image/product.product/44/image_128',
    );
    expect(list.orders.first.lines.last.imageUrl, isNull);
    expect(list.orders.first.lines[1].quantityLabel, '2');

    final detail = OrderDetailResponse.fromJson({
      'jsonrpc': '2.0',
      'result': {
        'code': 200,
        'message': 'Order Found',
        'order': {
          'order_id': 875752,
          'grub_displayid': '2058769474',
          'grub_source_name': 'HungerStation',
          'receipt_number': '260-70-082008',
          'amount_total': 43.0,
          'status': 'pending',
          'order_lines': [
            {
              'product': 'Make your own Bowl',
              'name': 'Make your own Bowl',
              'quantity': 1.0,
            },
          ],
          'images': [],
        },
      },
    });
    expect(detail.order.lines.single.name, 'Make your own Bowl');
  });

  test('parses order detail images and download URLs', () {
    final detail = OrderDetailResponse.fromJson({
      'jsonrpc': '2.0',
      'result': {
        'code': 200,
        'message': 'Order Found',
        'order': {
          'order_id': 99102,
          'status': 'submitted',
          'image_count': 3,
          'images': [
            {
              'id': 1,
              'filename': '1.jpg',
              'mimetype': 'image/jpeg',
              'download_url':
                  'https://freshhouse.com.sa/api/qaws/recon/image/1',
            },
            {
              'id': 2,
              'filename': '2.jpg',
              'download_url': '/api/qaws/recon/image/2',
            },
            {'id': 3, 'filename': '3.jpg'},
            false,
            {'id': false},
          ],
        },
      },
    });

    expect(detail.order.id, '99102');
    expect(detail.order.status, OrderStatus.submitted);
    expect(detail.order.imageCount, 3);
    expect(detail.order.images, hasLength(3));
    expect(
      detail.order.images[0].downloadUrl,
      'https://freshhouse.com.sa/api/qaws/recon/image/1',
    );
    expect(
      detail.order.images[1].downloadUrl,
      'https://www.freshhouse.com.sa/api/qaws/recon/image/2',
    );
    expect(
      detail.order.images[2].downloadUrl,
      'https://www.freshhouse.com.sa/api/qaws/recon/image/3',
    );
    expect(
      OrderModel.resolveImageUrl(
        imageId: 1,
        downloadUrl: 'https://YOUR_ODOO_HOST/api/qaws/recon/image/1',
      ),
      'https://www.freshhouse.com.sa/api/qaws/recon/image/1',
    );
  });

  test('treats empty orders envelope as an empty list', () {
    final response = SessionOrdersResponse.fromJson({
      'code': 204,
      'message': 'No Orders Found',
      'orders': [],
    });
    expect(response.orders, isEmpty);
    expect(response.orderCount, 0);
    expect(response.sources, isEmpty);
  });

  test('parses session order_count and aggregator sources', () {
    final response = SessionOrdersResponse.fromJson({
      'code': 200,
      'message': 'Orders Found',
      'order_count': 64,
      'sources': [
        {
          'name': 'HungerStation',
          'count': 38,
          'image_url': 'https://freshhouse.com.sa/logos/hungerstation.png',
        },
        {'name': 'KeeTa', 'count': 10, 'image_url': false},
        {'name': 'Ninja', 'count': 10},
        {'name': 'Jahez', 'count': 6, 'image_url': '/logos/jahez.png'},
        false,
      ],
      'orders': [],
    });
    expect(response.orderCount, 64);
    expect(response.sources, hasLength(4));
    expect(response.sources.first.name, 'HungerStation');
    expect(response.sources.first.count, 38);
    expect(
      response.sources.first.imageUrl,
      'https://freshhouse.com.sa/logos/hungerstation.png',
    );
    expect(response.sources[1].imageUrl, isNull);
    expect(
      response.sources.last.imageUrl,
      'https://www.freshhouse.com.sa/logos/jahez.png',
    );
    expect(response.sources.last.name, 'Jahez');
    expect(response.sources.last.count, 6);
  });
}
