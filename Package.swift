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
    .binaryTarget(name: "App", url: "https://github.com/egislash/egislash-on-ios/releases/download/v1.0.0/App.xcframework.zip", checksum: "2c6dce4dfb89b79974bdb6fef0a5a8c6086646ffe3344cbf661463c64010efa7"),
    .binaryTarget(name: "camera_avfoundation", url: "https://github.com/egislash/egislash-on-ios/releases/download/v1.0.0/camera_avfoundation.xcframework.zip", checksum: "925a13513a044ca2334a65ee062e3fecc4f0d7a5c5f35101d224f6c62cf12c6e"),
    .binaryTarget(name: "egislash_on_dispositivo", url: "https://github.com/egislash/egislash-on-ios/releases/download/v1.0.0/egislash_on_dispositivo.xcframework.zip", checksum: "4560fdf8a96d3ecb429b8dfbefb217836356d3e077f300d08dd5c4c4d63cb4ca"),
    .binaryTarget(name: "Flutter", url: "https://github.com/egislash/egislash-on-ios/releases/download/v1.0.0/Flutter.xcframework.zip", checksum: "4ff902183b16c1de7bbd25c3b545789e8c7dfab137bc2b7d30fb639f6ed4227e"),
    .binaryTarget(name: "FlutterPluginRegistrant", url: "https://github.com/egislash/egislash-on-ios/releases/download/v1.0.0/FlutterPluginRegistrant.xcframework.zip", checksum: "900650ea19bae730fb4b1c890af282ecd0c64fcc8a0d26459628fdd79dc526a8"),
    .binaryTarget(name: "geolocator_apple", url: "https://github.com/egislash/egislash-on-ios/releases/download/v1.0.0/geolocator_apple.xcframework.zip", checksum: "f7733a05bdc4decf2ae8b7f4c19c7926edafb4a14a871b017430b02d0dcbf744"),
    .binaryTarget(name: "pdfx", url: "https://github.com/egislash/egislash-on-ios/releases/download/v1.0.0/pdfx.xcframework.zip", checksum: "97d6b8cfb6154f5821b36ad4ba5d656a24d8646fd9a6af3f22fe93520e22775f"),
    .binaryTarget(name: "url_launcher_ios", url: "https://github.com/egislash/egislash-on-ios/releases/download/v1.0.0/url_launcher_ios.xcframework.zip", checksum: "110ef196e27619f1999d391730ff9d127b4cb9f6a375a2bdc66ff368343570ba"),
    .binaryTarget(name: "webview_flutter_wkwebview", url: "https://github.com/egislash/egislash-on-ios/releases/download/v1.0.0/webview_flutter_wkwebview.xcframework.zip", checksum: "3e2cfd39b6bd87925da3d36345aa4ae3324b774ccbd14164543c4113b5e7e6e2"),
  ]
)
