# Google ML Kit Text Recognition (usamos apenas TextRecognitionScript.latin no Brasil).
# Os scripts opcionais CJK/Devanagari nao sao empacotados no APK para manter o binario leve,
# mas com.google_mlkit_text_recognition.TextRecognizer.initialize() referencia suas classes.
-dontwarn com.google.mlkit.vision.text.chinese.**
-dontwarn com.google.mlkit.vision.text.devanagari.**
-dontwarn com.google.mlkit.vision.text.japanese.**
-dontwarn com.google.mlkit.vision.text.korean.**

# --- Google ML Kit (Face Detection, Text Recognition Latin, Barcode Scanning) ---
-keep class com.google.mlkit.** { *; }
-dontwarn com.google.mlkit.**

# Preserva todos os ComponentRegistrars do ML Kit / Firebase (evita NoSuchMethodException em R8 Full Mode)
-keep class * implements com.google.firebase.components.ComponentRegistrar {
    public <init>();
}
-keep class com.google.firebase.components.** { *; }

# Preserva classes internas JNI / Vision / modelos embarcados do ML Kit
-keep class com.google.android.gms.vision.** { *; }
-keep class com.google.android.gms.internal.mlkit_vision_face.** { *; }
-keep class com.google.android.gms.internal.mlkit_vision_text_common.** { *; }
-keep class com.google.android.gms.internal.mlkit_vision_text_bundled_common.** { *; }
-keep class com.google.android.gms.internal.mlkit_vision_barcode.** { *; }
-keep class com.google.android.gms.internal.mlkit_vision_barcode_bundled.** { *; }
-keep class com.google.android.gms.internal.mlkit_vision_common.** { *; }
-keep class com.google.android.gms.internal.mlkit_common.** { *; }
-keep class com.google.android.libraries.vision.** { *; }
-keep class com.google.android.odml.** { *; }
-keep class com.google_mlkit_commons.** { *; }
-keep class com.google_mlkit_face_detection.** { *; }
-keep class com.google_mlkit_text_recognition.** { *; }
-keep class com.google_mlkit_barcode_scanning.** { *; }

-dontwarn com.google.android.gms.internal.mlkit_**
-dontwarn com.google.android.libraries.vision.**

# CameraX & Flutter Camera Plugin
-keep class androidx.camera.** { *; }
-keep class io.flutter.plugins.camerax.** { *; }

# Flutter Engine, Plugins, Geolocator, Record, OkHttp / Coroutines (seguro com isMinifyEnabled = true)
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.** { *; }
-keep class io.flutter.util.** { *; }
-keep class io.flutter.view.** { *; }
-keep class io.flutter.** { *; }
-keep class io.flutter.plugins.** { *; }
-keep class br.com.desperrengue.app.** { *; }
-keep class com.baseflow.geolocator.** { *; }
-keep class com.llfbandit.record.** { *; }
-dontwarn okhttp3.**
-dontwarn okio.**
-dontwarn javax.annotation.**
-dontwarn org.conscrypt.**
-dontwarn org.bouncycastle.**
-dontwarn org.openjsse.**

# Atributos necessarios para reflection / JNI / Pigeon
-keepattributes *Annotation*,Signature,InnerClasses,EnclosingMethod

# AndroidX Security Crypto & Google Tink (`flutter_secure_storage` / Cofre Soberano CEO)
-keep class com.google.crypto.tink.** { *; }
-dontwarn com.google.crypto.tink.**
-keep class androidx.security.crypto.** { *; }
-keep class com.it_nomads.fluttersecurestorage.** { *; }

# Flutter Play Store Deferred Components (referenciado opcionalmente por PlayStoreDeferredComponentManager no R8)
-dontwarn com.google.android.play.core.**

# Plugins Nativos sem consumer-rules completas (android_file_picker 2.2.0 possui proguard-rules.pro vazio,
# app_links, permission_handler, package_info_plus, Dart JNI/FFI e Google Sign-In Credential Manager)
-keep class com.mr.flutter.plugin.filepicker.** { *; }
-keep class com.llfbandit.app_links.** { *; }
-keep class com.baseflow.permissionhandler.** { *; }
-keep class dev.fluttercommunity.plus.** { *; }
-keep class com.github.dart_lang.jni.** { *; }
-keep class com.github.dart_lang.jni_flutter.** { *; }
-keep class androidx.credentials.** { *; }
-keep class com.google.android.libraries.identity.googleid.** { *; }
