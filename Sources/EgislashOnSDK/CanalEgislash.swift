import Flutter
import Foundation

/// El canal `egislash` entre la fachada y Dart (plan §4), sobre el contrato Pigeon `EgislashHostApi`
/// (`CanalEgislash.g.swift`, generado; no se edita). Dart llama a la fachada:
/// - `iniciar()` → la petición de la app; Dart la valida (token `st_…` o liga de un host permitido).
/// - `terminar(fin:)` → cómo terminó la visita; la fachada cierra la pantalla.
///
/// Es el ÚNICO archivo que traduce entre los tipos públicos (`EgislashOnRequest`, `EgislashOnResult`) y
/// los generados: si el contrato cambia, ni `EgislashOnViewController` ni la API pública se enteran.
/// Nunca registra el token.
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

  /// Quita los manejadores del motor; después de esto Dart ya no puede hablar con la fachada.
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
