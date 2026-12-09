# Keep Flutter wrapper classes during R8 code shrinking.
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.** { *; }
-keep class io.flutter.util.** { *; }
-keep class io.flutter.view.** { *; }
-keep class io.flutter.** { *; }
-keep class io.flutter.plugins.** { *; }

# Flutter embedding optionally references Play Core deferred components
# which are unused in this app.
-dontwarn com.google.android.play.core.**
