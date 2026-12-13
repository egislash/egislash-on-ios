import Flutter
import Foundation

final class CanalEgislash: EgislashHostApi {
  private let messenger: FlutterBinaryMessenger
  private let request: EgislashOnRequest
  private let alTerminar: (EgislashOnResult) -> Void

  init(
    messenger: FlutterBinaryMessenger,
    request: EgislashOnRequest,
    alTerminar: @escaping (EgislashOnResult) -> Void
  ) {
    self.messenger = messenger
    self.request = request
    self.alTerminar = alTerminar
    EgislashHostApiSetup.setUp(binaryMessenger: messenger, api: self)
  }

  func desconectar() {
    EgislashHostApiSetup.setUp(binaryMessenger: messenger, api: nil)
  }

  func iniciar() throws -> EgislashInicio {
    EgislashInicio(
      token: request.token,
      link: request.link?.absoluteString,
      environment: Self.ambiente(request.environment),
      locale: request.idiomaBCP47
    )
  }

  func terminar(fin: EgislashFin) throws {
    alTerminar(EgislashOnResult.desdeElCanal(kind: Self.tipo(fin.kind), sessionId: fin.sessionId, reason: fin.reason))
  }

  static func ambiente(_ environment: EgislashOn.Environment) -> EgislashAmbiente {
    switch environment {
    case .production: return .production
    case .sandbox: return .sandbox
    }
  }

  static func tipo(_ kind: EgislashFinTipo) -> String {
    switch kind {
    case .completed: return "completed"
    case .cancelled: return "cancelled"
    case .failed: return "failed"
    }
  }
}
