Pod::Spec.new do |s|
  s.name         = "react-native-qrcode-scanner"
  s.version      = "1.0.0"
  s.summary      = "Native iOS QR code scanner for React Native with SwiftUI Dynamic Island animation."
  s.homepage     = "https://github.com/ismnoiet/react-native-qrcode-scanner"
  s.license      = "MIT"
  s.author       = { "ismnoiet" => "ismnoiet@users.noreply.github.com" }
  s.platforms    = { :ios => "17.0" }
  s.source       = { :git => "https://github.com/ismnoiet/react-native-qrcode-scanner.git", :tag => "#{s.version}" }

  s.source_files = "ios/**/*.{swift,m,h}"

  s.dependency "React-Core"

  # Required so consumers don't need a separate bridging header
  s.pod_target_xcconfig = {
    "SWIFT_VERSION" => "5.0",
    "DEFINES_MODULE"  => "YES"
  }
end
