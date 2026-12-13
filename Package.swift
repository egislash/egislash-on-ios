// swift-tools-version: 5.9
import PackageDescription

let package = Package(
  name: "EgislashOnSDK",
  platforms: [.iOS(.v15)],
  products: [
    .library(name: "EgislashOnSDK", targets: ["EgislashOnSDK"])
  ],
  targets: [
    .target(
      name: "EgislashOnSDK",
      dependencies: [
        "App",
        "camera_avfoundation",
        "egislash_on_dispositivo",
        "Flutter",
        "FlutterPluginRegistrant",
        "geolocator_apple",
        "pdfx",
        "url_launcher_ios",
        "webview_flutter_wkwebview",
      ],
      path: "Sources/EgislashOnSDK",
      resources: [.copy("Resources/PrivacyInfo.xcprivacy")]
    ),
    .binaryTarget(name: "App", url: "https://github.com/egislash/egislash-on-ios/releases/download/v1.0.4/App.xcframework.zip", checksum: "0d3840f00b924c860014b2fd658b24600b7f9dfd15993590b315a7a08540356c"),
    .binaryTarget(name: "camera_avfoundation", url: "https://github.com/egislash/egislash-on-ios/releases/download/v1.0.4/camera_avfoundation.xcframework.zip", checksum: "5dd7e0f3e9ca3c20754df907526556517bbdccda7fd00754ee120892be206ba5"),
    .binaryTarget(name: "egislash_on_dispositivo", url: "https://github.com/egislash/egislash-on-ios/releases/download/v1.0.4/egislash_on_dispositivo.xcframework.zip", checksum: "397a73db29c84750c76dfa37e9c85a126a26b376755e99e064e73c5a49e2960c"),
    .binaryTarget(name: "Flutter", url: "https://github.com/egislash/egislash-on-ios/releases/download/v1.0.4/Flutter.xcframework.zip", checksum: "78c4067811e3c8aba0dada6164ad69cccf0c25e7682927cc893bd130d805e041"),
    .binaryTarget(name: "FlutterPluginRegistrant", url: "https://github.com/egislash/egislash-on-ios/releases/download/v1.0.4/FlutterPluginRegistrant.xcframework.zip", checksum: "e352c98acec104e87dda6f54fdc115843b09d63f68e5781f1199db2ee2e327eb"),
    .binaryTarget(name: "geolocator_apple", url: "https://github.com/egislash/egislash-on-ios/releases/download/v1.0.4/geolocator_apple.xcframework.zip", checksum: "da8d76102e897d87d2b852646ce630ce4326da9a9212988e5b30ffb37107e82d"),
    .binaryTarget(name: "pdfx", url: "https://github.com/egislash/egislash-on-ios/releases/download/v1.0.4/pdfx.xcframework.zip", checksum: "dfd91ccd9f45155ef653a340ec0dcb7a5e091bce57cbeb7be5113df8122fcab2"),
    .binaryTarget(name: "url_launcher_ios", url: "https://github.com/egislash/egislash-on-ios/releases/download/v1.0.4/url_launcher_ios.xcframework.zip", checksum: "ede26d3bdd71860d2a50e3060f966f6d92f60921e4fe372255862d71d8e770e7"),
    .binaryTarget(name: "webview_flutter_wkwebview", url: "https://github.com/egislash/egislash-on-ios/releases/download/v1.0.4/webview_flutter_wkwebview.xcframework.zip", checksum: "2233384f0e58dce689ffc73b973b67328c3a733ac25a9344d40cc8a82603f918"),
  ]
)
