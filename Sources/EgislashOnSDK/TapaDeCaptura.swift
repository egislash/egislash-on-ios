import UIKit

final class TapaDeCaptura: UIView {
  static let identificador = "egislash-on.tapa-de-captura"

  private static let margen: CGFloat = 32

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

  static func frase(para idioma: String?) -> String {
    let base = idioma?.lowercased().split(whereSeparator: { $0 == "-" || $0 == "_" }).first.map(String.init)
    return frases[base ?? idiomaPorOmision] ?? frases[idiomaPorOmision] ?? ""
  }
}
