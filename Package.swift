// swift-tools-version: 5.9
// GENERADO (publicado) por tool/package-swift.sh desde ios/Package.swift.plantilla. No se edita.
// SDK de Egislash ON para iOS (ADR-086, plan §3 y §7). PLANTILLA: `tool/package-swift.sh` la llena
// con los XCFrameworks que deja `flutter build ios-framework` (el motor `Flutter`, el AOT del SDK
// `App`, `FlutterPluginRegistrant` y uno por plugin) y escribe el Package.swift:
//   - local:     binaryTarget(path:) a ios/Frameworks, más las pruebas (tool/construir-ios.sh);
//   - publicado: binaryTarget(url:checksum:) a los zips firmados de la Release de egislash-on-ios
//                (.github/workflows/sdk-publicar.yml).
// El Package.swift que resulta no se edita a mano: se cambia esta plantilla.
import PackageDescription

let package = Package(
  name: "EgislashOnSDK",
  platforms: [.iOS(.v15)],
  products: [
    .library(name: "EgislashOnSDK", targets: ["EgislashOnSDK"])
  ],
  targets: [
    // La fachada, de fuente abierta: la API pública (`EgislashOn.start`) y la pantalla del SDK.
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
    .binaryTarget(name: "App", url: "https://github.com/egislash/egislash-on-ios/releases/download/v1.0.1/App.xcframework.zip", checksum: "a740f8fbf1706f01a7348b17f51974af102b2734181f208e8823851321fa5240"),
    .binaryTarget(name: "camera_avfoundation", url: "https://github.com/egislash/egislash-on-ios/releases/download/v1.0.1/camera_avfoundation.xcframework.zip", checksum: "305427045e3ff684fa8ea9ff2624bc3b973db2c72d8a1a02bad640813c29c99c"),
    .binaryTarget(name: "egislash_on_dispositivo", url: "https://github.com/egislash/egislash-on-ios/releases/download/v1.0.1/egislash_on_dispositivo.xcframework.zip", checksum: "edbf3a059fcbd1f114cf9f6baac1ecef898abd203ced960f959b74487fc31744"),
    .binaryTarget(name: "Flutter", url: "https://github.com/egislash/egislash-on-ios/releases/download/v1.0.1/Flutter.xcframework.zip", checksum: "f70f537039ffcc7b123b6681f8154349f25b74d4b4aae03a8a40408ab842ab52"),
    .binaryTarget(name: "FlutterPluginRegistrant", url: "https://github.com/egislash/egislash-on-ios/releases/download/v1.0.1/FlutterPluginRegistrant.xcframework.zip", checksum: "366855940567b32822a5e6a1b2bcb957bffc50a0145aa0eb0d07a9dd896014dd"),
    .binaryTarget(name: "geolocator_apple", url: "https://github.com/egislash/egislash-on-ios/releases/download/v1.0.1/geolocator_apple.xcframework.zip", checksum: "9e7bae3548dd1f6130e4f5613f3ea11b81562e3906e07bd3b02249d5db5099eb"),
    .binaryTarget(name: "pdfx", url: "https://github.com/egislash/egislash-on-ios/releases/download/v1.0.1/pdfx.xcframework.zip", checksum: "6d7f2ef7416b2fea211be54befe088537d5ab72a6d7a9224696f7ef392b817b2"),
    .binaryTarget(name: "url_launcher_ios", url: "https://github.com/egislash/egislash-on-ios/releases/download/v1.0.1/url_launcher_ios.xcframework.zip", checksum: "7ddd1875a8884385c191c5b6eaa856d58536d84b5ee62bbdb5e79d01fbd8ccfc"),
    .binaryTarget(name: "webview_flutter_wkwebview", url: "https://github.com/egislash/egislash-on-ios/releases/download/v1.0.1/webview_flutter_wkwebview.xcframework.zip", checksum: "c7a85d356530e28a15340c7529212de5ed7bbdf92d08472e2f148016444df2d7"),
  ]
)
