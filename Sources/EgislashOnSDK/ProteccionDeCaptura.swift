import UIKit

/// Lo que iOS sí deja hacer contra la captura mientras el SDK está abierto (plan §6). iOS no tiene
/// equivalente a `FLAG_SECURE` de Android ni una API pública para impedir capturas, así que:
///
/// - **Grabación o duplicado de pantalla** (grabación del sistema, AirPlay, cable, QuickTime): mientras
///   dura, la ventana queda tapada con `TapaDeCaptura` y el teclado se guarda; la grabación sale en
///   negro con una frase. Se detecta con el rasgo `sceneCaptureState` (iOS 17+) o con
///   `UIScreen.isCaptured` y su aviso (iOS 15-16). Lo que ya estaba en pantalla en el instante en que
///   empezó la grabación puede quedar en el primer cuadro: es reacción, no prevención.
/// - **Captura suelta**: iOS avisa (`userDidTakeScreenshotNotification`) cuando la imagen ya se guardó.
///   No se puede evitar; solo se registra, sin datos de la persona.
///
/// No usa la capa de un `UITextField` con `isSecureTextEntry`: es un efecto secundario sin garantía que
/// Apple no soporta (ver la sección de privacidad del README de iOS).
final class ProteccionDeCaptura {
  /// ¿Se graba o se duplica la pantalla de esta ventana? Las pruebas lo cambian.
  typealias Detector = (UIWindow) -> Bool

  private let seGraba: Detector
  private let idioma: String?
  private weak var ventana: UIWindow?
  private var tapa: TapaDeCaptura?
  private var avisos: [NSObjectProtocol] = []
  /// iOS 17+: el registro del rasgo (`UITraitChangeRegistration`, que no existe antes).
  private var registroDelRasgo: Any?

  /// [idioma]: el que pidió la app (BCP 47) para la frase de la tapa; sin él, el del teléfono.
  init(idioma: String?, seGraba: @escaping Detector = ProteccionDeCaptura.seGrabaDeVerdad) {
    self.idioma = idioma
    self.seGraba = seGraba
  }

  deinit {
    dejar()
  }

  /// `true` mientras la tapa está puesta.
  var tapada: Bool { tapa?.superview != nil }

  /// Empieza a vigilar la ventana donde se ve el SDK. Llamarla otra vez solo vuelve a revisar.
  func vigilar(_ ventana: UIWindow) {
    guard self.ventana == nil else { return revisar() }
    self.ventana = ventana
    if #available(iOS 17.0, *) {
      // Las APIs de rasgos de iOS 17 son del hilo principal sin `@preconcurrency`; esta clase siempre
      // corre ahí (la llama UIKit o el canal del motor).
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

  /// Deja de vigilar y quita la tapa: la ventana de la app queda como estaba.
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

  /// Tapa o destapa según se grabe o no. Si ya estaba tapada, la vuelve a poner al frente por si
  /// algo se agregó encima mientras tanto.
  func revisar() {
    guard let ventana, seGraba(ventana) else { return destapar() }
    let primeraVez = tapa == nil
    let vista = tapa ?? TapaDeCaptura(idioma: idioma)
    vista.frame = ventana.bounds
    vista.autoresizingMask = [.flexibleWidth, .flexibleHeight]
    ventana.addSubview(vista)
    tapa = vista
    if primeraVez {
      // El teclado vive en otra ventana y la tapa no lo cubre: se guarda para que la grabación no
      // muestre las teclas que se tocan.
      ventana.endEditing(true)
      registroDelSdk.notice("EgislashOn: la pantalla se graba o se duplica; el SDK queda tapado.")
    }
  }

  private func destapar() {
    tapa?.removeFromSuperview()
    tapa = nil
  }

  /// Lo que dice iOS de la escena de esta ventana.
  static func seGrabaDeVerdad(_ ventana: UIWindow) -> Bool {
    if #available(iOS 17.0, *) {
      return ventana.traitCollection.sceneCaptureState == .active
    }
    return ventana.windowScene?.screen.isCaptured ?? false
  }
}
