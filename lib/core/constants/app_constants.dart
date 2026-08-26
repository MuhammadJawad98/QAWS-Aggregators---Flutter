class AppConstants {
  AppConstants._();

  static const String appName = 'QAWS Aggregators';
  static const String appTagline = 'Aggregator Reconciliation';
  static const String riyalAsset = 'assets/riyal.png';
  static const String appIconAsset = 'assets/app_icon.png';

  static const int minImageCount = 3;
  static const int maxImageCount = 6;
  static const int requiredImageCount = minImageCount;
  static const int maxImageWidth = 1600;
  static const int maxImageHeight = 1600;
  static const int imageQuality = 82;
  static const int maxImageSizeBytes = 8 * 1024 * 1024;

  static const Duration splashMinDuration = Duration(milliseconds: 2200);

  static const Duration animationFast = Duration(milliseconds: 200);
  static const Duration animationMedium = Duration(milliseconds: 360);
  static const Duration animationSlow = Duration(milliseconds: 560);

  static const double minTouchTarget = 48;
}
