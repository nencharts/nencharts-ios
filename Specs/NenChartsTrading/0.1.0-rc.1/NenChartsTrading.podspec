Pod::Spec.new do |s|
  s.name = 'NenChartsTrading'
  s.version = '0.1.0-rc.1'
  s.summary = 'Nencharts Trading charts for iOS.'
  s.homepage = 'https://github.com/nencharts/nencharts-ios'
  s.license = { :type => 'Commercial', :file => 'EULA.md' }
  s.authors = 'Nencharts'
  s.platforms = { :ios => '15.0' }
  s.source = { :http => 'https://registry.nencharts.workers.dev/ios/0.1.0-rc.1/NenChartsTrading-pod.zip', :sha256 => '46ba2163f6fd6aa1efa4a02acf9c676f46f3e5db9a0d31172a5b5790270131e8' }
  s.swift_version = '5.9'
  s.source_files = 'NenChartsTrading/**/*.swift'
  s.resource_bundles = { 'NenChartsTrading' => ['NenChartsTrading/Resources/Inter-Regular.ttf', 'NenChartsTrading/Resources/Inter-Bold.ttf', 'NenChartsTrading/Resources/Inter-Italic.ttf'] }
  s.preserve_paths = 'FFI/*'
  s.vendored_frameworks = 'NenChartBindings.xcframework'
  s.frameworks = 'Accelerate', 'CoreGraphics', 'CoreText', 'ImageIO', 'Metal', 'MetalKit', 'QuartzCore', 'UIKit'
  s.libraries = 'c++'
  s.pod_target_xcconfig = { 'OTHER_SWIFT_FLAGS' => '$(inherited) -Xcc -fmodule-map-file="${PODS_TARGET_SRCROOT}/FFI/nencharts_bindingsFFI.modulemap" -Xcc -fmodule-map-file="${PODS_TARGET_SRCROOT}/FFI/nencharts_datafeedFFI.modulemap" -Xcc -fmodule-map-file="${PODS_TARGET_SRCROOT}/FFI/nencharts_tradingFFI.modulemap"' }
  s.user_target_xcconfig = { 'OTHER_SWIFT_FLAGS' => '$(inherited) -Xcc -fmodule-map-file="${PODS_ROOT}/NenChartsTrading/FFI/nencharts_bindingsFFI.modulemap" -Xcc -fmodule-map-file="${PODS_ROOT}/NenChartsTrading/FFI/nencharts_datafeedFFI.modulemap" -Xcc -fmodule-map-file="${PODS_ROOT}/NenChartsTrading/FFI/nencharts_tradingFFI.modulemap"' }
  s.dependency 'NenChartsChrome', '0.1.0-rc.1'
end
