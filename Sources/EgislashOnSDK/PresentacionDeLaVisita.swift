import os
import UIKit

/// El registro del SDK. Solo frases fijas: nunca el token, la liga ni datos de la persona.
let registroDelSdk = Logger(subsystem: "com.egislash.on.sdk", category: "EgislashOnSDK")

/// Presenta UNA visita y espera su resultado (plan §2: un motor por visita, destruido al salir).
///
/// Antes de crear el motor descarta lo que no puede abrir y devuelve `sdkError` sin pantalla:
/// una petición en blanco, otra visita abierta o un presentador fuera de la ventana (UIKit
/// ignoraría el `present` y la llamada no terminaría nunca).
@MainActor
enum PresentacionDeLaVisita {
  private static var abierta = false

  static func presentar(_ request: EgislashOnRequest, desde presenter: UIViewController) async -> EgislashOnResult {
    guard request.esValida else {
      registroDelSdk.error("EgislashOn: la petición no trae token ni liga.")
      return .noAbrio
    }
    guard !abierta else {
      registroDelSdk.error("EgislashOn: ya hay una visita abierta.")
      return .noAbrio
    }
    let superior = controladorSuperior(desde: presenter)
    guard superior.viewIfLoaded?.window != nil, !superior.isBeingDismissed else {
      registroDelSdk.error("EgislashOn: el controlador que presenta no está en pantalla.")
      return .noAbrio
    }
    PermisosDelInfoPlist.revisar(Bundle.main.infoDictionary ?? [:])

    abierta = true
    defer { abierta = false }
    return await withCheckedContinuation { continuacion in
      guard let pantalla = EgislashOnViewController(request: request, alTerminar: { continuacion.resume(returning: $0) }) else {
        registroDelSdk.error("EgislashOn: el motor no arrancó.")
        continuacion.resume(returning: .noAbrio)
        return
      }
      pantalla.modalPresentationStyle = .fullScreen
      superior.present(pantalla, animated: true)
    }
  }

  /// El que está al frente: si el presentador ya presenta algo, se presenta encima de eso.
  static func controladorSuperior(desde controlador: UIViewController) -> UIViewController {
    var actual = controlador
    while let presentado = actual.presentedViewController, !presentado.isBeingDismissed {
      actual = presentado
    }
    return actual
  }
}
