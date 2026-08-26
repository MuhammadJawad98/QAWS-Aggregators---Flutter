class ApiEndpoints {
  ApiEndpoints._();

  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://www.freshhouse.com.sa',
  );

  static const String login = '/api/qaws/recon/login';
  static const String pos = '/api/qaws/recon/pos';
  static const String sessionOrders = '/api/qaws/recon/session/orders';
  static const String uploadImages = '/api/qaws/recon/order/upload';
  static const String orderDetail = '/api/qaws/recon/order/detail';
  static String imageDownload(int imageId) => '/api/qaws/recon/image/$imageId';
}
