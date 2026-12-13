import os
import UIKit

let registroDelSdk = Logger(subsystem: "com.egislash.on.sdk", category: "EgislashOnSDK")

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

  static func controladorSuperior(desde controlador: UIViewController) -> UIViewController {
    var actual = controlador
    while let presentado = actual.presentedViewController, !presentado.isBeingDismissed {
      actual = presentado
    }
    return actual
  }
}
