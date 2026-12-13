import Foundation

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

  var esValida: Bool {
    !(token?.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ?? true)
      || !(link?.absoluteString.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ?? true)
  }

  var idiomaBCP47: String? {
    guard let locale else { return nil }
    let base = locale.identifier.split(separator: "@", maxSplits: 1).first.map(String.init) ?? ""
    let etiqueta = base.replacingOccurrences(of: "_", with: "-")
    return etiqueta.isEmpty ? nil : etiqueta
  }
}
