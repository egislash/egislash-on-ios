import UIKit

/// Lo que se ve (y lo que sale en la grabación) mientras la pantalla se graba o se duplica: negro,
/// como la ventana con `FLAG_SECURE` en Android, y una sola frase que dice qué hacer para seguir.
/// La pone y la quita `ProteccionDeCaptura`.
final class TapaDeCaptura: UIView {
  /// Para las pruebas de UI y el lector de pantalla.
  static let identificador = "egislash-on.tapa-de-captura"

  private static let margen: CGFloat = 32

  /// Una frase por idioma que pinta el SDK; otro idioma usa el español, como el SDK.
  private static let frases = [
    "es": "Detén la grabación o la duplicación de la pantalla para continuar.",
    "en": "Stop screen recording or mirroring to continue.",
    "pt": "Pare a gravação ou o espelhamento da tela para continuar.",
  ]
  private static let idiomaPorOmision = "es"

  init(idioma: String?) {
    super.init(frame: .zero)
    backgroundColor = .black
    accessibilityIdentifier = Self.identificador
    // El lector de pantalla no debe llegar a lo que quedó debajo.
    accessibilityViewIsModal = true

    let texto = UILabel()
    texto.text = Self.frase(para: idioma ?? Locale.preferredLanguages.first)
    texto.textColor = .white
    texto.textAlignment = .center
    texto.numberOfLines = 0
    texto.font = .preferredFont(forTextStyle: .body)
    texto.adjustsFontForContentSizeCategory = true
    texto.translatesAutoresizingMaskIntoConstraints = false
    addSubview(texto)
    NSLayoutConstraint.activate([
      texto.centerYAnchor.constraint(equalTo: centerYAnchor),
      texto.leadingAnchor.constraint(equalTo: layoutMarginsGuide.leadingAnchor, constant: Self.margen),
      texto.trailingAnchor.constraint(equalTo: layoutMarginsGuide.trailingAnchor, constant: -Self.margen),
    ])
  }

  @available(*, unavailable)
  required init?(coder: NSCoder) {
    fatalError("TapaDeCaptura no se crea desde un storyboard.")
  }

  /// La frase para un idioma BCP 47 (`es-MX`, `en_US`, `pt`).
  static func frase(para idioma: String?) -> String {
    let base = idioma?.lowercased().split(whereSeparator: { $0 == "-" || $0 == "_" }).first.map(String.init)
    return frases[base ?? idiomaPorOmision] ?? frases[idiomaPorOmision] ?? ""
  }
}
