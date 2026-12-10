Pod::Spec.new do |s|
  s.name = 'NenChartsChrome'
  s.version = '0.1.0-rc.1'
  s.summary = 'Nencharts toolbar and dialog views for iOS.'
  s.homepage = 'https://github.com/nencharts/nencharts-ios'
  s.license = { :type => 'Commercial', :file => 'EULA.md' }
  s.authors = 'Nencharts'
  s.platforms = { :ios => '15.0' }
  s.source = { :http => 'https://registry.nencharts.workers.dev/ios/0.1.0-rc.1/NenChartsChrome-pod.zip', :sha256 => 'b767cc0dd25c097a5da79d9eb0a80b0c0603b6ed987abd321ff2a4337ab7808d' }
  s.swift_version = '5.9'
  s.source_files = 'NenChartsChrome/**/*.swift'
  s.resource_bundles = { 'NenChartsChrome' => ['NenChartsChrome/Resources/NenIcons.json'] }
end
