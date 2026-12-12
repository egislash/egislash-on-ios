import Foundation

/// Lo que la app del cliente le pide al SDK. Lleva una de dos cosas:
/// - `token`: el `hostedLinkToken` (`st_…`) que su backend recibe en `POST /identity/sessions`;
/// - `link`: la liga completa (`https://…/?st=…`), tal como llega por una *universal link*. Dart
///   rechaza la de un host que no sea de Egislash ON y deduce el ambiente de su origen (plan §6).
///
/// No hay colores, textos ni URL del API: la marca sale de la consola y el API es uno de los dos
/// ambientes compilados en el SDK.
public struct EgislashOnRequest: Equatable, Sendable {
  public let token: String?
  public let link: URL?
  public let environment: EgislashOn.Environment
  public let locale: Locale?

  public init(token: String, environment: EgislashOn.Environment = .production, locale: Locale? = nil) {
    self.token = token
    self.link = nil
    self.environment = environment
    self.locale = locale
  }

  public init(link: URL, environment: EgislashOn.Environment = .production, locale: Locale? = nil) {
    self.token = nil
    self.link = link
    self.environment = environment
    self.locale = locale
  }

  /// `true` si dice qué abrir: un token o una liga que no estén en blanco. La forma del token y el
  /// host de la liga los valida Dart, que es quien conoce los ambientes.
  var esValida: Bool {
    !(token?.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ?? true)
      || !(link?.absoluteString.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ?? true)
  }

  /// El idioma en BCP 47 (`es-MX`), como lo espera el canal. `Locale.identifier` usa `_` y puede
  /// traer palabras clave (`@calendar=…`); `identifier(.bcp47)` pide iOS 16.
  var idiomaBCP47: String? {
    guard let locale else { return nil }
    let base = locale.identifier.split(separator: "@", maxSplits: 1).first.map(String.init) ?? ""
    let etiqueta = base.replacingOccurrences(of: "_", with: "-")
    return etiqueta.isEmpty ? nil : etiqueta
  }
}
