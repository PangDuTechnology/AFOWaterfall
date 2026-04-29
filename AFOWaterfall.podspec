Pod::Spec.new do |s|
  s.name             = 'AFOWaterfall'
  s.version          = '0.1.0'
  s.summary          = 'Generic UICollectionView waterfall layout with pull-to-refresh hosting controller.'
  s.description      = <<-DESC
    AFOWaterfall provides a Pinterest-style waterfall UICollectionViewLayout with a delegate API
    similar to UICollectionViewDelegateFlowLayout, plus an optional UIViewController base class that
    wires UIRefreshControl to the collection view.
  DESC
  s.homepage         = 'https://github.com/PangDuTechnology/AFOWaterfall'
  s.license          = { :type => 'MIT', :file => 'LICENSE' }
  s.author           = { 'PangDu' => 'xian312117@gmail.com' }
  s.source           = { :git => 'https://github.com/PangDuTechnology/AFOWaterfall.git', :tag => s.version.to_s }

  s.ios.deployment_target = '13.0'
  s.requires_arc = true

  s.source_files = 'AFOWaterfall/**/*.{h,m}'
  s.public_header_files = 'AFOWaterfall/**/*.h'
  s.frameworks = 'UIKit'
end
