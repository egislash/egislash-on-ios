import Flutter
import FlutterPluginRegistrant
import UIKit

final class EgislashOnViewController: FlutterViewController {
  static let entrypoint = "egislashNativo"

  private let motor: FlutterEngine
  private var canal: CanalEgislash?
  private var alTerminar: ((EgislashOnResult) -> Void)?
  private var resultado: EgislashOnResult?
  private let proteccion: ProteccionDeCaptura

  init?(request: EgislashOnRequest, alTerminar: @escaping (EgislashOnResult) -> Void) {
    let motor = FlutterEngine(name: "egislash", project: nil, allowHeadlessExecution: false)
    guard motor.run(withEntrypoint: Self.entrypoint) else { return nil }
    GeneratedPluginRegistrant.register(with: motor)
    self.motor = motor
    self.alTerminar = alTerminar
    proteccion = ProteccionDeCaptura(idioma: request.idiomaBCP47)
    super.init(engine: motor, nibName: nil, bundle: nil)
    canal = CanalEgislash(messenger: motor.binaryMessenger, request: request) { [weak self] resultado in
      self?.cerrar(con: resultado)
    }
  }

  @available(*, unavailable)
  required init(coder: NSCoder) {
    fatalError("EgislashOnViewController no se crea desde un storyboard.")
  }

  private func cerrar(con resultado: EgislashOnResult) {
    guard alTerminar != nil, self.resultado == nil else { return }
    self.resultado = resultado
    if !isBeingPresented { irse() }
  }

  private func irse() {
    if let presentador = presentingViewController, !isBeingDismissed {
      presentador.dismiss(animated: true)
    } else {
      entregar()
    }
  }

  override func viewDidAppear(_ animated: Bool) {
    super.viewDidAppear(animated)
    if let ventana = viewIfLoaded?.window { proteccion.vigilar(ventana) }
    if resultado != nil, alTerminar != nil { irse() }
  }

  override func viewDidDisappear(_ animated: Bool) {
    super.viewDidDisappear(animated)
    let seFue = isBeingDismissed || presentingViewController == nil
      || (presentingViewController?.isBeingDismissed ?? false)
    if seFue { entregar() }
  }

  private func entregar() {
    guard let alTerminar else { return }
    self.alTerminar = nil
    proteccion.dejar()
    canal?.desconectar()
    canal = nil
    motor.destroyContext()
    alTerminar(resultado ?? .cancelled(sessionId: nil))
  }
}
