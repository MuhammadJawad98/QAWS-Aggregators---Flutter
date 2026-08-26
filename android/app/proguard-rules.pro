# Flutter / embedding
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.** { *; }
-keep class io.flutter.util.** { *; }
-keep class io.flutter.view.** { *; }
-keep class io.flutter.** { *; }
-keep class io.flutter.plugins.** { *; }
-dontwarn io.flutter.embedding.**

# Keep JNI / native method names
-keepclasseswithmembernames class * {
    native <methods>;
}

# Google Fonts runtime lookup
-keep class com.google.fonts.** { *; }
-dontwarn com.google.fonts.**
