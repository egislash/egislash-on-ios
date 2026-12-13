import Flutter
import FlutterPluginRegistrant
import UIKit

/// La pantalla del SDK: un `FlutterViewController` con motor NUEVO por visita, destruido al salir
/// (plan §2). Se presenta a pantalla completa y respeta la orientación de la app que lo presenta.
///
/// - Arranca la entrada `egislashNativo` del módulo (`egislash-on-nativo/modulo/lib/main.dart`).
/// - Registra los plugins del módulo (cámara, WebView, llave del dispositivo…) en ESE motor.
/// - Conecta el canal `egislash`: Dart pide la petición y, al terminar, la fachada cierra.
/// - Entrega el resultado UNA sola vez. Si la app la cierra por su cuenta, es `cancelled`.
/// - Capturas: iOS no tiene `FLAG_SECURE` (plan §6). Mientras la pantalla se graba o se duplica, la
///   tapa `ProteccionDeCaptura`; una captura suelta no se puede impedir.
/// - No registra el token en ningún log.
final class EgislashOnViewController: FlutterViewController {
  /// Nombre de la entrada Dart (`@pragma('vm:entry-point')`), el mismo que en Android.
  static let entrypoint = "egislashNativo"

  private let motor: FlutterEngine
  private var canal: CanalEgislash?
  private var alTerminar: ((EgislashOnResult) -> Void)?
  private var resultado: EgislashOnResult?
  private let proteccion: ProteccionDeCaptura

  init?(request: EgislashOnRequest, alTerminar: @escaping (EgislashOnResult) -> Void) {
    let motor = FlutterEngine(name: "egislash", project: nil, allowHeadlessExecution: false)
    // Los manejadores de mensajes solo se pueden poner con el motor corriendo.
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

  /// Dart avisó cómo terminó: se guarda el resultado y se cierra la pantalla; se entrega al
  /// desaparecer (`viewDidDisappear` llega antes que el bloque de `dismiss`).
  private func cerrar(con resultado: EgislashOnResult) {
    guard alTerminar != nil, self.resultado == nil else { return }
    self.resultado = resultado
    // UIKit ignora un `dismiss` a media animación de entrada (p. ej. una liga con otra forma, que
    // Dart rechaza enseguida): en ese caso cierra `viewDidAppear`.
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
    // Se fue de verdad (no la tapó otra pantalla): con lo que dijo Dart o, si la app la cerró por su
    // cuenta sin aviso, como `cancelled`.
    let seFue = isBeingDismissed || presentingViewController == nil
      || (presentingViewController?.isBeingDismissed ?? false)
    if seFue { entregar() }
  }

  /// Entrega una sola vez y destruye el motor: no queda estado de una visita para la siguiente.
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
