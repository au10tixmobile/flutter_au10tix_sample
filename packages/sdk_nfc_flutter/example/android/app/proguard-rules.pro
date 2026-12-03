# Keep Au10tix SDK classes
-keep class com.au10tix.** { *; }
-keepclassmembers class com.au10tix.** { *; }

# Keep NFC related classes - be extra specific about session classes
-keep class * implements com.au10tix.sdk.abstractions.FeatureManager { *; }
-keep class com.au10tix.nfc.** { *; }
-keep class com.au10tix.nfc.session.** { *; }
-keepclassmembers class com.au10tix.nfc.session.** { *; }

# Prevent any obfuscation of critical NFC session classes
-keep,allowobfuscation class com.au10tix.nfc.session.c { *; }
-keep,allowobfuscation class com.au10tix.nfc.session.a { *; }
-keep,allowobfuscation class com.au10tix.nfc.session.b { *; }

# Force keep all inner classes of session package
-keep class com.au10tix.nfc.session.c$* { *; }
-keep class com.au10tix.nfc.session.a$* { *; }
-keep class com.au10tix.nfc.session.b$* { *; }

# Dex splitting and multidex specific rules
-keepattributes *Annotation*
-dontwarn com.au10tix.nfc.session.**
-dontwarn com.au10tix.sdk.abstractions.**
-dontskipnonpubliclibraryclasses

# Keep SDK abstractions (for stub classes)
-keep class com.au10tix.sdk.abstractions.** { *; }
-keepclassmembers class com.au10tix.sdk.abstractions.** { *; }

# Keep reflection-based instantiation
-keepclassmembers class * {
    public <init>(android.content.Context, androidx.lifecycle.LifecycleOwner);
}

# ML Kit ProGuard Rules - Fix signature verification issues
-keep class com.google.mlkit.** { *; }
-keep class com.google.android.gms.internal.mlkit_** { *; }
-keep class com.google.android.gms.vision.** { *; }
-dontwarn com.google.mlkit.**
-dontwarn com.google.android.gms.internal.mlkit_**

# Keep TextRecognizer specifically
-keep class com.google.mlkit.vision.text.TextRecognizer { *; }
-keep class com.google.mlkit.vision.text.** { *; }
-keep class com.google.android.gms.internal.mlkit_vision_text_common.** { *; }

# CRITICAL: Keep specific ML Kit reflection targets for MRZ detector
# These are the exact classes and methods accessed by Au10MrzDetector reflection calls
-keep class com.google.mlkit.vision.text.TextRecognition {
    public static com.google.mlkit.vision.text.TextRecognizer getClient();
    public static com.google.mlkit.vision.text.TextRecognizer getClient(com.google.mlkit.vision.text.TextRecognizerOptionsInterface);
}

-keep class com.google.mlkit.vision.text.latin.TextRecognizerOptions {
    public static final com.google.mlkit.vision.text.latin.TextRecognizerOptions DEFAULT_OPTIONS;
}

-keep interface com.google.mlkit.vision.text.TextRecognizerOptionsInterface

# Keep all ML Kit text recognition related classes that might be accessed via reflection
-keep class com.google.mlkit.vision.text.latin.** { *; }
-keep class com.google.mlkit.vision.text.TextRecognizerOptionsInterface { *; }

# Keep ReflectionHelper and its methods
-keep class com.au10tix.sdk.helpers.ReflectionHelper {
    public static java.lang.Object callStaticMethod(java.lang.String, java.lang.String, java.lang.Class[], java.lang.Object[]);
    public static java.lang.Object getStaticObject(java.lang.String, java.lang.String);
}

# Prevent signature verification issues
-keep class sun.security.util.** { *; }
-dontwarn sun.security.**

# Keep signature verification classes
-keep class java.util.jar.** { *; }
-keep class sun.security.util.SignatureFileVerifier { *; }

# NFC and crypto libraries
-keep class org.jmrtd.** { *; }
-keep class net.sf.scuba.** { *; }
-dontwarn org.jmrtd.**
-dontwarn net.sf.scuba.**

# Spongy Castle
-keep class org.spongycastle.** { *; }
-dontwarn org.spongycastle.**
-dontwarn com.madgag.spongycastle.**
