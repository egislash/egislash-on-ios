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
    .binaryTarget(name: "App", url: "https://github.com/egislash/egislash-on-ios/releases/download/v1.0.2/App.xcframework.zip", checksum: "7e1a65694b8e6f83c7c2ee09aa9d1b44c287a532cb709c2e687c45d22e20cda7"),
    .binaryTarget(name: "camera_avfoundation", url: "https://github.com/egislash/egislash-on-ios/releases/download/v1.0.2/camera_avfoundation.xcframework.zip", checksum: "d947fa551d095a4c2625e0723879c6b21e7d6f3306aff25218387ddb52624bd7"),
    .binaryTarget(name: "egislash_on_dispositivo", url: "https://github.com/egislash/egislash-on-ios/releases/download/v1.0.2/egislash_on_dispositivo.xcframework.zip", checksum: "a8e9be4bd4050080ef03d4a56e09a43c4c9ebbf8c19ca5bf6a56b1d5f70435ec"),
    .binaryTarget(name: "Flutter", url: "https://github.com/egislash/egislash-on-ios/releases/download/v1.0.2/Flutter.xcframework.zip", checksum: "829ca14aa206e6cd14f120f7d6d7447b6c32a576e9b22232c1063ce66c66f228"),
    .binaryTarget(name: "FlutterPluginRegistrant", url: "https://github.com/egislash/egislash-on-ios/releases/download/v1.0.2/FlutterPluginRegistrant.xcframework.zip", checksum: "9d797ff57b96e76e08c7e2484f66c2198115fed7975abb945863ae9189680b2e"),
    .binaryTarget(name: "geolocator_apple", url: "https://github.com/egislash/egislash-on-ios/releases/download/v1.0.2/geolocator_apple.xcframework.zip", checksum: "96628ffb0ef1298f26081fb1aa242130b08cf296e80c69603118b0fe0bd2d2a4"),
    .binaryTarget(name: "pdfx", url: "https://github.com/egislash/egislash-on-ios/releases/download/v1.0.2/pdfx.xcframework.zip", checksum: "d7a5126c96945b168faa1894204fb8f9530c82543e066955611defbe3ad208e0"),
    .binaryTarget(name: "url_launcher_ios", url: "https://github.com/egislash/egislash-on-ios/releases/download/v1.0.2/url_launcher_ios.xcframework.zip", checksum: "8efe5bb80c3d984fcdf1981de894ff89fd33f56255d5e8c06a44cf083d0da68b"),
    .binaryTarget(name: "webview_flutter_wkwebview", url: "https://github.com/egislash/egislash-on-ios/releases/download/v1.0.2/webview_flutter_wkwebview.xcframework.zip", checksum: "84e295da78c2d097d63d5a60312d6f4dcfacc8e4c1d0ca74f3868f4dd4533211"),
  ]
)
