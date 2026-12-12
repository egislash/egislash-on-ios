import Foundation
import os

/// Las llaves de `Info.plist` que un flujo puede necesitar (plan §3, «Permisos»). El SDK es
/// backend-driven y no sabe qué nodos trae el flujo; cada permiso se pide solo al llegar al paso.
///
/// Sin la llave, iOS CIERRA la app al pedir el permiso. Por eso se revisa al abrir la visita:
/// - en *debug* se detiene con un mensaje que dice qué llave falta y un texto de ejemplo;
/// - en *release* solo se registra (sin datos de la persona) y el paso muestra el rescate.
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

  /// Las que faltan o están en blanco en [info].
  static func faltantes(en info: [String: Any]) -> [Llave] {
    requeridas.filter { llave in
      let texto = (info[llave.nombre] as? String)?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
      return texto.isEmpty
    }
  }

  /// El mensaje para quien integra, con lo que hay que agregar. `nil` si no falta nada.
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
