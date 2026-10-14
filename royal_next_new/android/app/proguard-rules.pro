# Flutter ProGuard Rules
# Keep Flutter classes
-keep class io.flutter.** { *; }
-keep class io.flutter.plugins.** { *; }
-keep class io.flutter.embedding.** { *; }

# Keep GetX classes and methods
-keep class com.get.** { *; }
-keep class get.** { *; }
-keep class androidx.lifecycle.** { *; }
-keep class * extends androidx.lifecycle.ViewModel { 
    public <init>(...); 
}

# Keep Dart Interop
-keep interface com.example.** { *; }
-keep class * implements java.io.Serializable { *; }

# Keep model classes
-keep class **.model.** { *; }
-keep class **.models.** { *; }
-keep class com.royalcapitalbd.** { *; }
-keep class **.cdbl_bulk_model.** { *; }
-keep class **.user_codes_model.** { *; }
-keep class **.cbbl_payment.** { *; }
-keep class **.eft_status_model.** { *; }

# Keep all constructors
-keepclasseswithmembernames class * {
    native <methods>;
}

-keepclasseswithmembers class * {
    public <init>(...);
}

# Keep Reflection-based methods
-keep class * {
    @**.annotations.Keep <methods>;
}

-keep interface **.annotations.Keep

# Keep enum values
-keepclassmembers enum * {
    public static **[] values();
    public static ** valueOf(java.lang.String);
}

# Keep parcelable implementations
-keep class * implements android.os.Parcelable {
    public static final android.os.Parcelable$Creator *;
}

# Keep SharedPreferences and related
-keep class androidx.work.** { *; }
-keep interface androidx.work.** { *; }

# Keep SSL Commerz
-keep class **.flutter_sslcommerz.** { *; }
-keep class com.sslcommerz.** { *; }
-keep interface **.flutter_sslcommerz.** { *; }

# Keep GetX Bindings
-keep class **.bindings.** { *; }
-keep class * extends **.GetxController { *; }
-keep class * extends **.GetxService { *; }

# Keep View/Widget related classes
-keep class **.widget.** { *; }
-keep class **.widgets.** { *; }
-keep class **.view.** { *; }
-keep class **.views.** { *; }

# Allow optimization but keep public API
-optimizationpasses 5
-dontusemixedcaseclassnames
-verbose

# Remove logging in release builds
-assumenosideeffects class android.util.Log {
    public static *** d(...);
    public static *** v(...);
    public static *** i(...);
}
