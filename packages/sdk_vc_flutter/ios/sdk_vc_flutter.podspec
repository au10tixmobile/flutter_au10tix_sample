#
# To learn more about a Podspec see http://guides.cocoapods.org/syntax/podspec.html.
# Run `pod lib lint sdk_vc_flutter.podspec` to validate before publishing.
#
Pod::Spec.new do |s|
  s.name             = 'sdk_vc_flutter'
  s.version          = '2.4.0'
  s.summary          = 'A flutter plugin for the Au10tix Voice Consent module SDK'
  s.description      = <<-DESC
A flutter plugin for the Au10tix Voice Consent module SDK
                       DESC
  s.homepage         = 'https://github.com/au10tixmobile/flutter_au10tix_sample'
  s.license          = { :file => '../LICENSE' }
  s.author           = { 'Au10tix' => 'mobile.support@au10tix.com' }
  s.source           = { :path => '.' }
  s.source_files = "Classes/**/*.{h,c,m,swift}"
  s.dependency 'Flutter'
  s.dependency 'sdk_core_flutter'
  s.dependency 'Au10tixVoiceConsentUI', '4.8.0'
  s.platform = :ios, '13.0'

  # Flutter.framework does not contain a i386 slice.
  s.pod_target_xcconfig = { 'DEFINES_MODULE' => 'YES', 'EXCLUDED_ARCHS[sdk=iphonesimulator*]' => 'i386' }
  s.swift_version = '5.0'
end
