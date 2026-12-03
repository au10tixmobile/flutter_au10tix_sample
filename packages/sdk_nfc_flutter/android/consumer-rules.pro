# ML Kit reflection rules for Au10MrzDetector
# These rules ensure that ML Kit classes accessed via reflection are retained

# Keep TextRecognition static methods accessed by reflection
-keep class com.google.mlkit.vision.text.TextRecognition {
    public static com.google.mlkit.vision.text.TextRecognizer getClient();
    public static com.google.mlkit.vision.text.TextRecognizer getClient(com.google.mlkit.vision.text.TextRecognizerOptionsInterface);
}

# Keep TextRecognizerOptions and DEFAULT_OPTIONS field
-keep class com.google.mlkit.vision.text.latin.TextRecognizerOptions {
    public static final com.google.mlkit.vision.text.latin.TextRecognizerOptions DEFAULT_OPTIONS;
}

# Keep TextRecognizerOptionsInterface for reflection
-keep interface com.google.mlkit.vision.text.TextRecognizerOptionsInterface

# Keep all ML Kit text recognition classes that might be accessed via reflection
-keep class com.google.mlkit.vision.text.** { *; }
-keep class com.google.mlkit.vision.text.latin.** { *; }

# Keep ReflectionHelper methods used by MRZ detector
-keep class com.au10tix.sdk.helpers.ReflectionHelper {
    public static java.lang.Object callStaticMethod(java.lang.String, java.lang.String, java.lang.Class[], java.lang.Object[]);
    public static java.lang.Object getStaticObject(java.lang.String, java.lang.String);
}
-keep class com.au10tix.nfc.** { *; }
-keep class com.au10tix.sdk.** { *; }

# Keep MRZ detector classes
-keep class com.au10tix.nfc.detector.mrz.** { *; }
