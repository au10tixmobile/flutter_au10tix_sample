#
# To learn more about a Podspec see http://guides.cocoapods.org/syntax/podspec.html.
# Run `pod lib lint sdk_sdc_flutter.podspec` to validate before publishing.
#
Pod::Spec.new do |s|
  s.name             = 'sdk_sdc_flutter'
  s.version          = '0.0.1'
  s.summary          = 'A new flutter plugin project.'
  s.description      = <<-DESC
A new flutter plugin project.
                       DESC
  s.homepage         = 'http://example.com'
  s.license          = { :file => '../LICENSE' }
  s.author           = { 'Your Company' => 'email@example.com' }
  s.source           = { :path => '.' }
  s.source_files = "Classes/**/*.{h,c,m,swift}"
  s.dependency 'Flutter'
  s.dependency 'Au10tixProofOfAddressUI', '4.8.0'
  s.dependency 'Au10tixSmartDocumentCaptureKit', '4.8.0'
  s.dependency 'Au10tixSmartDocumentCaptureUI', '4.8.0'
  s.dependency 'Au10tixLocalDataInferenceKit', '4.8.0'
  s.dependency 'sdk_core_flutter'
  s.platform = :ios, '13.0'

  # Flutter.framework does not contain a i386 slice.
  s.pod_target_xcconfig = { 'DEFINES_MODULE' => 'YES', 'EXCLUDED_ARCHS[sdk=iphonesimulator*]' => 'i386' }
  s.swift_version = '5.0'
end
