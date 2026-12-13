import UIKit

final class ProteccionDeCaptura {
  typealias Detector = (UIWindow) -> Bool

  private let seGraba: Detector
  private let idioma: String?
  private weak var ventana: UIWindow?
  private var tapa: TapaDeCaptura?
  private var avisos: [NSObjectProtocol] = []
  private var registroDelRasgo: Any?

  init(idioma: String?, seGraba: @escaping Detector = ProteccionDeCaptura.seGrabaDeVerdad) {
    self.idioma = idioma
    self.seGraba = seGraba
  }

  deinit {
    dejar()
  }

  var tapada: Bool { tapa?.superview != nil }

  func vigilar(_ ventana: UIWindow) {
    guard self.ventana == nil else { return revisar() }
    self.ventana = ventana
    if #available(iOS 17.0, *) {
      MainActor.assumeIsolated {
        registroDelRasgo = ventana.registerForTraitChanges([UITraitSceneCaptureState.self]) {
          [weak self] (_: UIWindow, _: UITraitCollection) in self?.revisar()
        }
      }
    } else {
      avisos.append(NotificationCenter.default.addObserver(
        forName: UIScreen.capturedDidChangeNotification, object: nil, queue: .main
      ) { [weak self] _ in self?.revisar() })
    }
    avisos.append(NotificationCenter.default.addObserver(
      forName: UIApplication.userDidTakeScreenshotNotification, object: nil, queue: .main
    ) { _ in registroDelSdk.notice("EgislashOn: se tomó una captura de pantalla con el SDK abierto.") })
    revisar()
  }

  func dejar() {
    for aviso in avisos { NotificationCenter.default.removeObserver(aviso) }
    avisos = []
    if #available(iOS 17.0, *), let registro = registroDelRasgo as? UITraitChangeRegistration, let ventana = ventana {
      MainActor.assumeIsolated { ventana.unregisterForTraitChanges(registro) }
    }
    registroDelRasgo = nil
    ventana = nil
    destapar()
  }

  func revisar() {
    guard let ventana, seGraba(ventana) else { return destapar() }
    let primeraVez = tapa == nil
    let vista = tapa ?? TapaDeCaptura(idioma: idioma)
    vista.frame = ventana.bounds
    vista.autoresizingMask = [.flexibleWidth, .flexibleHeight]
    ventana.addSubview(vista)
    tapa = vista
    if primeraVez {
      ventana.endEditing(true)
      registroDelSdk.notice("EgislashOn: la pantalla se graba o se duplica; el SDK queda tapado.")
    }
  }

  private func destapar() {
    tapa?.removeFromSuperview()
    tapa = nil
  }

  static func seGrabaDeVerdad(_ ventana: UIWindow) -> Bool {
    if #available(iOS 17.0, *) {
      return ventana.traitCollection.sceneCaptureState == .active
    }
    return ventana.windowScene?.screen.isCaptured ?? false
  }
}
