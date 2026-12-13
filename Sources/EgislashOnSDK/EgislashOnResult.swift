import Foundation

public enum EgislashOnResult: Equatable, Sendable {
  case completed(sessionId: String)

  case cancelled(sessionId: String?)

  case failed(reason: Reason, sessionId: String?)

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

  public var sessionId: String? {
    switch self {
    case .completed(let sessionId): return sessionId
    case .cancelled(let sessionId), .failed(_, let sessionId): return sessionId
    }
  }
}

extension EgislashOnResult {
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

  static let noAbrio = EgislashOnResult.failed(reason: .sdkError, sessionId: nil)
}
