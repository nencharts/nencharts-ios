Pod::Spec.new do |s|
  s.name = 'NenCharts'
  s.version = '0.1.0-rc.1'
  s.summary = 'Nencharts Pro charts for iOS.'
  s.homepage = 'https://github.com/nencharts/nencharts-ios'
  s.license = { :type => 'Commercial', :file => 'EULA.md' }
  s.authors = 'Nencharts'
  s.platforms = { :ios => '15.0' }
  s.source = { :http => 'https://registry.nencharts.workers.dev/ios/0.1.0-rc.1/NenCharts-pod.zip', :sha256 => '20535bf04b547d98b1d8fdf420e40921aeabd2b5ce20eadf58055ba0f97803ee' }
  s.swift_version = '5.9'
  s.source_files = 'NenCharts/**/*.swift'
  s.resource_bundles = { 'NenCharts' => ['NenCharts/Resources/Inter-Regular.ttf', 'NenCharts/Resources/Inter-Bold.ttf', 'NenCharts/Resources/Inter-Italic.ttf'] }
  s.preserve_paths = 'FFI/*'
  s.vendored_frameworks = 'NenChartBindings.xcframework'
  s.frameworks = 'Accelerate', 'CoreGraphics', 'CoreText', 'ImageIO', 'Metal', 'MetalKit', 'QuartzCore', 'UIKit'
  s.libraries = 'c++'
  s.pod_target_xcconfig = { 'OTHER_SWIFT_FLAGS' => '$(inherited) -Xcc -fmodule-map-file="${PODS_TARGET_SRCROOT}/FFI/nencharts_bindingsFFI.modulemap" -Xcc -fmodule-map-file="${PODS_TARGET_SRCROOT}/FFI/nencharts_datafeedFFI.modulemap"' }
  s.user_target_xcconfig = { 'OTHER_SWIFT_FLAGS' => '$(inherited) -Xcc -fmodule-map-file="${PODS_ROOT}/NenCharts/FFI/nencharts_bindingsFFI.modulemap" -Xcc -fmodule-map-file="${PODS_ROOT}/NenCharts/FFI/nencharts_datafeedFFI.modulemap"' }
  s.dependency 'NenChartsChrome', '0.1.0-rc.1'
end
