Pod::Spec.new do |s|
  s.name = 'NenChartsTrading'
  s.version = '0.1.0-rc.2'
  s.summary = 'Nencharts Trading charts for iOS.'
  s.homepage = 'https://github.com/nencharts/nencharts-ios'
  s.license = { :type => 'Commercial', :file => 'EULA.md' }
  s.authors = 'Nencharts'
  s.platforms = { :ios => '15.0' }
  s.source = { :http => 'https://registry.nencharts.com/ios/0.1.0-rc.2/NenChartsTrading-pod.zip', :sha256 => '344db3698c919e458c72cba788fbe0e4b9d8c5e13b207be6a60bf88c2c348b62' }
  s.swift_version = '5.9'
  s.source_files = 'NenChartsTrading/**/*.swift'
  s.resource_bundles = { 'NenChartsTrading' => ['NenChartsTrading/Resources/Inter-Regular.ttf', 'NenChartsTrading/Resources/Inter-Bold.ttf', 'NenChartsTrading/Resources/Inter-Italic.ttf'] }
  s.preserve_paths = 'FFI/*'
  s.vendored_frameworks = 'NenChartBindings.xcframework'
  s.frameworks = 'Accelerate', 'CoreGraphics', 'CoreText', 'ImageIO', 'Metal', 'MetalKit', 'QuartzCore', 'UIKit'
  s.libraries = 'c++'
  s.pod_target_xcconfig = { 'OTHER_SWIFT_FLAGS' => '$(inherited) -Xcc -fmodule-map-file="${PODS_TARGET_SRCROOT}/FFI/nencharts_bindingsFFI.modulemap" -Xcc -fmodule-map-file="${PODS_TARGET_SRCROOT}/FFI/nencharts_datafeedFFI.modulemap" -Xcc -fmodule-map-file="${PODS_TARGET_SRCROOT}/FFI/nencharts_tradingFFI.modulemap"' }
  s.user_target_xcconfig = { 'OTHER_SWIFT_FLAGS' => '$(inherited) -Xcc -fmodule-map-file="${PODS_ROOT}/NenChartsTrading/FFI/nencharts_bindingsFFI.modulemap" -Xcc -fmodule-map-file="${PODS_ROOT}/NenChartsTrading/FFI/nencharts_datafeedFFI.modulemap" -Xcc -fmodule-map-file="${PODS_ROOT}/NenChartsTrading/FFI/nencharts_tradingFFI.modulemap"' }
  s.dependency 'NenChartsChrome', '0.1.0-rc.2'
end
