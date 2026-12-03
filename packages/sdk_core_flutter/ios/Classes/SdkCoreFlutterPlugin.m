#import "SdkCoreFlutterPlugin.h"
#if __has_include(<sdk_core_flutter/sdk_core_flutter-Swift.h>)
#import <sdk_core_flutter/sdk_core_flutter-Swift.h>
#else
// Support project import fallback if the generated compatibility header
// is not copied when this plugin is created as a library.
// https://forums.swift.org/t/swift-static-libraries-dont-copy-generated-objective-c-header/19816
#import "sdk_core_flutter-Swift.h"
#endif

@implementation SdkCoreFlutterPlugin
+ (void)registerWithRegistrar:(NSObject<FlutterPluginRegistrar>*)registrar {
  [SwiftSdkCoreFlutterPlugin registerWithRegistrar:registrar];
}
@end
