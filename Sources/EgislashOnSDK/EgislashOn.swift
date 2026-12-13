import UIKit

@MainActor
public enum EgislashOn {
  public enum Environment: Sendable {
    case production
    case sandbox
  }

  public static func start(
    from presenter: UIViewController,
    token: String,
    environment: Environment = .production,
    locale: Locale? = nil
  ) async -> EgislashOnResult {
    await start(from: presenter, request: EgislashOnRequest(token: token, environment: environment, locale: locale))
  }

  public static func start(
    from presenter: UIViewController,
    link: URL,
    environment: Environment = .production,
    locale: Locale? = nil
  ) async -> EgislashOnResult {
    await start(from: presenter, request: EgislashOnRequest(link: link, environment: environment, locale: locale))
  }

  public static func start(from presenter: UIViewController, request: EgislashOnRequest) async -> EgislashOnResult {
    await PresentacionDeLaVisita.presentar(request, desde: presenter)
  }

  public static func start(
    from presenter: UIViewController,
    token: String,
    environment: Environment = .production,
    locale: Locale? = nil,
    completion: @escaping @MainActor (EgislashOnResult) -> Void
  ) {
    start(from: presenter, request: EgislashOnRequest(token: token, environment: environment, locale: locale), completion: completion)
  }

  public static func start(
    from presenter: UIViewController,
    link: URL,
    environment: Environment = .production,
    locale: Locale? = nil,
    completion: @escaping @MainActor (EgislashOnResult) -> Void
  ) {
    start(from: presenter, request: EgislashOnRequest(link: link, environment: environment, locale: locale), completion: completion)
  }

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
