import Foundation

/// Cómo terminó la visita (plan §3). Nunca trae la decisión del trámite: esa llega al backend del
/// cliente por el webhook `egislash.onboarding.v1.result` (ADR-080). Mismos casos que
/// `EgislashOnResult` en Kotlin y en Dart.
public enum EgislashOnResult: Equatable, Sendable {
  /// La persona llegó al final.
  case completed(sessionId: String)

  /// La persona salió. `sessionId` es `nil` si la liga ni abrió.
  case cancelled(sessionId: String?)

  /// La liga no sirve (motivos de `access_rejected`) o hubo un error técnico.
  case failed(reason: Reason, sessionId: String?)

  /// Mismos nombres que `MotivoDeLiga` en Dart, en camelCase. El valor crudo es el que viaja por el
  /// canal `egislash`.
  public enum Reason: String, CaseIterable, Sendable {
    case expired
    case opensExhausted
    case completed
    case cancelled
    case deviceLocked
    case surfaceNotAllowed
    case notFound
    case network
    case sdkError
  }

  /// La sesión de la visita, si la liga llegó a abrir.
  public var sessionId: String? {
    switch self {
    case .completed(let sessionId): return sessionId
    case .cancelled(let sessionId), .failed(_, let sessionId): return sessionId
    }
  }
}

extension EgislashOnResult {
  /// Lo que Dart manda en `terminar({kind, sessionId?, reason?})`, al tipo público. Lo que no se
  /// entiende (un tipo o un motivo nuevo, un `completed` sin sesión) es `sdkError`: nunca un éxito.
  static func desdeElCanal(kind: String?, sessionId: String?, reason: String?) -> EgislashOnResult {
    switch kind {
    case "completed":
      guard let sessionId else { return .failed(reason: .sdkError, sessionId: nil) }
      return .completed(sessionId: sessionId)
    case "cancelled":
      return .cancelled(sessionId: sessionId)
    case "failed":
      return .failed(reason: reason.flatMap(Reason.init(rawValue:)) ?? .sdkError, sessionId: sessionId)
    default:
      return .failed(reason: .sdkError, sessionId: sessionId)
    }
  }

  /// La visita no llegó a abrir: petición inválida, otra visita abierta o nadie que la presente.
  static let noAbrio = EgislashOnResult.failed(reason: .sdkError, sessionId: nil)
}
