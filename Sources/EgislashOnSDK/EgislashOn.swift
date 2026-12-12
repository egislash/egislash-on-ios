import UIKit

/// Punto de entrada público del SDK de Egislash ON para iOS (ADR-086, plan §3).
///
/// ```swift
/// import EgislashOnSDK
///
/// let result = await EgislashOn.start(from: self, token: hostedLinkToken)
/// if case .completed(let sessionId) = result { esperarWebhook(sessionId) }
/// ```
///
/// El resultado dice cómo terminó la visita, nunca la decisión: esa llega por el webhook (ADR-080).
/// Solo hay una visita abierta a la vez; una segunda llamada mientras tanto devuelve
/// `.failed(reason: .sdkError, sessionId: nil)`.
@MainActor
public enum EgislashOn {
  /// Ambiente al que habla el SDK. Solo hay dos y están compilados en el SDK (plan §6): la app nunca
  /// da una dirección. `sandbox` es QA (mismas reglas, se cobra igual).
  public enum Environment: Sendable {
    case production
    case sandbox
  }

  /// Abre la visita con el `hostedLinkToken` que dio el backend del cliente.
  public static func start(
    from presenter: UIViewController,
    token: String,
    environment: Environment = .production,
    locale: Locale? = nil
  ) async -> EgislashOnResult {
    await start(from: presenter, request: EgislashOnRequest(token: token, environment: environment, locale: locale))
  }

  /// Abre la visita con la liga completa (`https://…/?st=…`), p. ej. la de una *universal link*.
  public static func start(
    from presenter: UIViewController,
    link: URL,
    environment: Environment = .production,
    locale: Locale? = nil
  ) async -> EgislashOnResult {
    await start(from: presenter, request: EgislashOnRequest(link: link, environment: environment, locale: locale))
  }

  /// Abre la visita con una petición ya armada.
  public static func start(from presenter: UIViewController, request: EgislashOnRequest) async -> EgislashOnResult {
    await PresentacionDeLaVisita.presentar(request, desde: presenter)
  }

  /// Variante con *completion* para código que no usa `async`. El bloque corre en el hilo principal.
  public static func start(
    from presenter: UIViewController,
    token: String,
    environment: Environment = .production,
    locale: Locale? = nil,
    completion: @escaping @MainActor (EgislashOnResult) -> Void
  ) {
    start(from: presenter, request: EgislashOnRequest(token: token, environment: environment, locale: locale), completion: completion)
  }

  /// Variante con *completion* de `start(from:link:)`.
  public static func start(
    from presenter: UIViewController,
    link: URL,
    environment: Environment = .production,
    locale: Locale? = nil,
    completion: @escaping @MainActor (EgislashOnResult) -> Void
  ) {
    start(from: presenter, request: EgislashOnRequest(link: link, environment: environment, locale: locale), completion: completion)
  }

  /// Variante con *completion* de `start(from:request:)`.
  public static func start(
    from presenter: UIViewController,
    request: EgislashOnRequest,
    completion: @escaping @MainActor (EgislashOnResult) -> Void
  ) {
    Task { @MainActor in
      completion(await PresentacionDeLaVisita.presentar(request, desde: presenter))
    }
  }
}
