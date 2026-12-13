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
    .binaryTarget(name: "App", url: "https://github.com/egislash/egislash-on-ios/releases/download/v1.0.3/App.xcframework.zip", checksum: "1a0c270a8d4f78db58a2442cc44a6267234c1b3de06e0e14ebb04c9b0bfc0a94"),
    .binaryTarget(name: "camera_avfoundation", url: "https://github.com/egislash/egislash-on-ios/releases/download/v1.0.3/camera_avfoundation.xcframework.zip", checksum: "379c106617da9b06b7765ac233e75b15d59494eb5eb2858d9c4135f3cd424e5d"),
    .binaryTarget(name: "egislash_on_dispositivo", url: "https://github.com/egislash/egislash-on-ios/releases/download/v1.0.3/egislash_on_dispositivo.xcframework.zip", checksum: "865051436926605ab981c75adfef180919d227b69050cf4a9e018add5b3b4ac9"),
    .binaryTarget(name: "Flutter", url: "https://github.com/egislash/egislash-on-ios/releases/download/v1.0.3/Flutter.xcframework.zip", checksum: "37a8281f282e68c43021499ee40b027b8ed3a303462d2656736d35d458526c46"),
    .binaryTarget(name: "FlutterPluginRegistrant", url: "https://github.com/egislash/egislash-on-ios/releases/download/v1.0.3/FlutterPluginRegistrant.xcframework.zip", checksum: "c4140aac7106e95f1c8db56cee5703e4f671664c1e8adbc8e008bf8dfee3e4ff"),
    .binaryTarget(name: "geolocator_apple", url: "https://github.com/egislash/egislash-on-ios/releases/download/v1.0.3/geolocator_apple.xcframework.zip", checksum: "14e1381e5e7db6142e408448bae37ee999096563d1e74c8a90ea0c5bc1c89c46"),
    .binaryTarget(name: "pdfx", url: "https://github.com/egislash/egislash-on-ios/releases/download/v1.0.3/pdfx.xcframework.zip", checksum: "9f9f42ce2a433d24240f027a87e166b11d0768486b75831e6cb47f907def346e"),
    .binaryTarget(name: "url_launcher_ios", url: "https://github.com/egislash/egislash-on-ios/releases/download/v1.0.3/url_launcher_ios.xcframework.zip", checksum: "eb43cff8eaedc5f5da83dc30eafa9de081ade0183b6c362dbebe2d80503075a5"),
    .binaryTarget(name: "webview_flutter_wkwebview", url: "https://github.com/egislash/egislash-on-ios/releases/download/v1.0.3/webview_flutter_wkwebview.xcframework.zip", checksum: "2426b021dc8cab8b843858e3cee26b96c8a7336abdfabe8230a8557362d7418b"),
  ]
)
