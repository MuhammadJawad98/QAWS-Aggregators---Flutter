# Qaws Aggregator Reconciliation APIs
 
Flutter module for collecting **3–6 photos** per aggregator order (HungerStation, Jahez, ToYou, Keeta, Grub, etc.).
 
**Install:** Apps → search `Qaws Aggregator Reconciliation` → Install.  
Depends on `pos_extended` (grub fields). Does **not** change `qaws_pos`.
 
Base URL example: `https://YOUR_ODOO_HOST`
 
All write APIs use **JSON-RPC style** like `qaws_pos` (`type=jsonrpc`).  
Send a **flat JSON body**. Odoo may wrap the response as:
 
```json
{ "jsonrpc": "2.0", "id": null, "result": { "code": 200, ... } }
```
 
Flutter: always read `json['result'] ?? json`.
 
---
 
## Flow
 
1. Login → store `user_id`
2. List POS → pick one with non-null `session_id`
3. List pending aggregator orders for that `session_id`
4. Take 3–6 photos → upload base64
5. Order disappears from pending list (`status: submitted`)
6. Open order detail to get `download_url` for each image
 
---
 
## API reference
 
### 1. Login
 
`POST /api/qaws/recon/login`
 
```json
{ "email": "cashier@example.com", "password": "secret" }
```
 
Success:
 
```json
{ "code": 200, "message": "Login successful", "user_id": 42 }
```
 
| code | meaning |
|------|---------|
| 200 | ok |
| 201 | bad password |
| 204 | missing / user not found |
| 401 | auth exception |
 
Same username/password as POS (`res.users.login`).
 
---
 
### 2. Available POS (+ session)
 
`POST /api/qaws/recon/pos`
 
```json
{ "user_id": 42 }
```
 
Success:
 
```json
{
  "code": 200,
  "message": "Pos Configs Found",
  "configs": [
    {
      "config_id": 7,
      "config_name": "Branch 12",
      "session_id": 43128,
      "session_state": "opened",
      "current_session_state": "opened"
    }
  ]
}
```
 
If POS has no open session, `session_id` is `null` — do not call session orders until POS opens a session.
 
---
 
### 3. Pending session aggregator orders
 
`POST /api/qaws/recon/session/orders`
 
```json
{ "session_id": 43128 }
```
 
Only orders with `grub_order_id` set, not cancelled, and **no photos yet**.
 
```json
{
  "code": 200,
  "message": "Orders Found",
  "orders": [
    {
      "order_id": 99102,
      "grub_order_id": "abc-uuid",
      "grub_displayid": "HS-12345",
      "grub_source_name": "HungerStation",
      "grub_source_id": "HS12345",
      "receipt_number": "Order 00012-001",
      "amount_total": 85.5,
      "state": "paid",
      "date_order": "2026-08-25 14:02:00",
      "session_id": 43128,
      "config_id": 7,
      "branch": "Branch 12",
      "status": "pending",
      "image_count": 0
    }
  ]
}
```
 
Empty → `code: 204`, `"orders": []`.
 
---
 
### 4. Upload images (3–6)
 
`POST /api/qaws/recon/order/upload`
 
```json
{
  "user_id": 42,
  "order_id": 99102,
  "images": [
    { "filename": "1.jpg", "data": "<BASE64>" },
    { "filename": "2.jpg", "data": "<BASE64>" },
    { "filename": "3.jpg", "data": "<BASE64>" }
  ]
}
```
 
- `data` may be raw base64 or `data:image/jpeg;base64,...`
- Second upload for the same order is rejected (`Images already submitted`)
- After success the order **leaves** the pending list
 
```json
{
  "code": 200,
  "message": "Images submitted",
  "order_id": 99102,
  "status": "submitted",
  "image_count": 3,
  "image_ids": [1, 2, 3]
}
```
 
---
 
### 5. Order detail (+ download URLs)
 
`POST /api/qaws/recon/order/detail`
 
```json
{ "order_id": 99102 }
```
 
```json
{
  "code": 200,
  "message": "Order Found",
  "order": {
    "order_id": 99102,
    "status": "submitted",
    "image_count": 3,
    "images": [
      {
        "id": 1,
        "filename": "1.jpg",
        "mimetype": "image/jpeg",
        "download_url": "https://YOUR_ODOO_HOST/api/qaws/recon/image/1"
      }
    ]
  }
}
```
 
---
 
### 6. Download image bytes (HTTP GET)
 
`GET /api/qaws/recon/image/<image_id>`
 
Returns raw JPEG/PNG. Use with `Image.network(download_url)` or save-to-gallery.
 
---
 
## curl examples
 
Replace `HOST`, credentials, and IDs.
 
```bash
# 1. Login
curl -s -X POST "https://HOST/api/qaws/recon/login" \
  -H "Content-Type: application/json" \
  -d '{"email":"cashier@example.com","password":"secret"}'
 
# 2. POS list
curl -s -X POST "https://HOST/api/qaws/recon/pos" \
  -H "Content-Type: application/json" \
  -d '{"user_id":42}'
 
# 3. Pending orders
curl -s -X POST "https://HOST/api/qaws/recon/session/orders" \
  -H "Content-Type: application/json" \
  -d '{"session_id":43128}'
 
# 4. Upload (3 images — truncate base64 in this example)
curl -s -X POST "https://HOST/api/qaws/recon/order/upload" \
  -H "Content-Type: application/json" \
  -d '{
    "user_id":42,
    "order_id":99102,
    "images":[
      {"filename":"1.jpg","data":"/9j/4AAQ..."},
      {"filename":"2.jpg","data":"/9j/4AAQ..."},
      {"filename":"3.jpg","data":"/9j/4AAQ..."}
    ]
  }'
 
# 5. Detail
curl -s -X POST "https://HOST/api/qaws/recon/order/detail" \
  -H "Content-Type: application/json" \
  -d '{"order_id":99102}'
 
# 6. Download
curl -s -o photo1.jpg "https://HOST/api/qaws/recon/image/1"
```
 
---
 
## Flutter snippet (Dart)
 
```dart
import 'dart:convert';
import 'package:http/http.dart' as http;
 
class ReconApi {
  ReconApi(this.baseUrl);
  final String baseUrl;
 
  Future<Map<String, dynamic>> _post(String path, Map body) async {
    final res = await http.post(
      Uri.parse('$baseUrl$path'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(body),
    );
    final decoded = jsonDecode(res.body);
    // jsonrpc wrapper OR flat
    final Map<String, dynamic> data =
        (decoded is Map && decoded['result'] is Map)
            ? Map<String, dynamic>.from(decoded['result'])
            : Map<String, dynamic>.from(decoded);
    return data;
  }
 
  Future<int> login(String email, String password) async {
    final r = await _post('/api/qaws/recon/login', {
      'email': email,
      'password': password,
    });
    if (r['code'] != 200) throw Exception(r['message']);
    return r['user_id'] as int;
  }
 
  Future<List> posList(int userId) async {
    final r = await _post('/api/qaws/recon/pos', {'user_id': userId});
    if (r['code'] != 200) throw Exception(r['message']);
    return List.from(r['configs'] ?? []);
  }
 
  Future<List> pendingOrders(int sessionId) async {
    final r = await _post('/api/qaws/recon/session/orders', {
      'session_id': sessionId,
    });
    // 204 = empty list is fine
    return List.from(r['orders'] ?? []);
  }
 
  Future<Map> upload({
    required int userId,
    required int orderId,
    required List<Map<String, String>> images, // filename + base64 data
  }) async {
    final r = await _post('/api/qaws/recon/order/upload', {
      'user_id': userId,
      'order_id': orderId,
      'images': images,
    });
    if (r['code'] != 200) throw Exception(r['message']);
    return r;
  }
 
  Future<Map> orderDetail(int orderId) async {
    final r = await _post('/api/qaws/recon/order/detail', {
      'order_id': orderId,
    });
    if (r['code'] != 200) throw Exception(r['message']);
    return Map<String, dynamic>.from(r['order']);
  }
}
 
// Example: file → base64
// final b64 = base64Encode(await file.readAsBytes());
```
 
**UI tips**
 
- Show `grub_displayid` + `grub_source_name` in the list (what cashiers recognize).
- Enforce camera count 3–6 on the client before calling upload.
- After upload 200, remove that `order_id` from the local list.
- Prefer `session_id` from POS list; do not invent sessions.
 
---
 
## Backend (Odoo UI)
 
- **Point of Sale → Reporting → Aggregator Photos** — all submissions
- Open any aggregator `pos.order` → tab **Aggregator Photos** — download/view images
- Field **Photo Status**: `Pending` / `Submitted`
 
---
 
## Notes
 
- Aggregator orders = `pos.order` with `grub_order_id` set (Grubtech webhook).
- Submitted = at least one `aggregator.recon.image` row for that order.
- Auth style matches POS public APIs (`user_id` in body after login). No Bearer token.
 