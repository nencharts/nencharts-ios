Pod::Spec.new do |s|
  s.name = 'NenChartsChrome'
  s.version = '0.1.0-rc.2'
  s.summary = 'Nencharts toolbar and dialog views for iOS.'
  s.homepage = 'https://github.com/nencharts/nencharts-ios'
  s.license = { :type => 'Commercial', :file => 'EULA.md' }
  s.authors = 'Nencharts'
  s.platforms = { :ios => '15.0' }
  s.source = { :http => 'https://registry.nencharts.com/ios/0.1.0-rc.2/NenChartsChrome-pod.zip', :sha256 => '68a00854a1d3b9895540187ef7813811ebcf220bdf5bd68a9b70220b4389e841' }
  s.swift_version = '5.9'
  s.source_files = 'NenChartsChrome/**/*.swift'
  s.resource_bundles = { 'NenChartsChrome' => ['NenChartsChrome/Resources/NenIcons.json'] }
end
