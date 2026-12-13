import Foundation
import os

enum PermisosDelInfoPlist {
  struct Llave: Equatable {
    let nombre: String
    let ejemplo: String
  }

  static let requeridas: [Llave] = [
    Llave(
      nombre: "NSCameraUsageDescription",
      ejemplo: "Usamos la cámara para fotografiar tu identificación y comprobar que eres tú."
    ),
    Llave(
      nombre: "NSMicrophoneUsageDescription",
      ejemplo: "Usamos el micrófono para grabar tu aceptación en video."
    ),
    Llave(
      nombre: "NSLocationWhenInUseUsageDescription",
      ejemplo: "Usamos tu ubicación para registrar dónde completas el trámite."
    ),
  ]

  static func faltantes(en info: [String: Any]) -> [Llave] {
    requeridas.filter { llave in
      let texto = (info[llave.nombre] as? String)?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
      return texto.isEmpty
    }
  }

  static func mensaje(para faltantes: [Llave]) -> String? {
    guard !faltantes.isEmpty else { return nil }
    let lineas = faltantes.map { "  <key>\($0.nombre)</key>\n  <string>\($0.ejemplo)</string>" }
    return "EgislashOnSDK: faltan llaves en el Info.plist de la app; sin ellas iOS cierra la app al "
      + "pedir el permiso. Agrega:\n" + lineas.joined(separator: "\n")
  }

  static func revisar(_ info: [String: Any]) {
    guard let mensaje = mensaje(para: faltantes(en: info)) else { return }
    registroDelSdk.fault("\(mensaje, privacy: .public)")
    assertionFailure(mensaje)
  }
}
