class AppConstants {
  AppConstants._();

  static const String appName = 'QAWS Aggregators';
  static const String appTagline = 'Aggregator Reconciliation';
  static const String riyalAsset = 'assets/riyal.png';
  static const String appIconAsset = 'assets/app_icon.png';

  static const int minImageCount = 3;
  static const int maxImageCount = 6;
  static const int requiredImageCount = minImageCount;
  /// Longest side kept high enough for ticket text to stay readable.
  static const int maxImageWidth = 1600;
  static const int maxImageHeight = 1600;
  /// High JPEG quality — visually near-original for receipt photos.
  static const int imageQuality = 88;
  /// Never go below this when shrinking for upload speed.
  static const int imageQualityFloor = 80;
  /// Soft size target per photo (~750 KB) for faster uploads.
  static const int targetImageSizeBytes = 750 * 1024;
  /// Hard size cap per photo.
  static const int maxImageSizeBytes = 1500 * 1024;

  static const Duration splashMinDuration = Duration(milliseconds: 2200);

  static const Duration animationFast = Duration(milliseconds: 200);
  static const Duration animationMedium = Duration(milliseconds: 360);
  static const Duration animationSlow = Duration(milliseconds: 560);

  static const double minTouchTarget = 48;
}
