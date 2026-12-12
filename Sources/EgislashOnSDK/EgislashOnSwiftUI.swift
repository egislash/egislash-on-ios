import SwiftUI
import UIKit

extension View {
  /// Presenta el SDK cuando `isPresented` pasa a `true` y lo regresa a `false` al terminar (plan §3).
  ///
  /// ```swift
  /// .egislashOn(isPresented: $verificando, token: hostedLinkToken) { result in
  ///     if case .completed(let sessionId) = result { esperarWebhook(sessionId) }
  /// }
  /// ```
  public func egislashOn(
    isPresented: Binding<Bool>,
    token: String,
    environment: EgislashOn.Environment = .production,
    locale: Locale? = nil,
    onResult: @escaping @MainActor (EgislashOnResult) -> Void
  ) -> some View {
    egislashOn(
      isPresented: isPresented,
      request: EgislashOnRequest(token: token, environment: environment, locale: locale),
      onResult: onResult
    )
  }

  /// Como `egislashOn(isPresented:token:…)`, con la liga completa (`https://…/?st=…`).
  public func egislashOn(
    isPresented: Binding<Bool>,
    link: URL,
    environment: EgislashOn.Environment = .production,
    locale: Locale? = nil,
    onResult: @escaping @MainActor (EgislashOnResult) -> Void
  ) -> some View {
    egislashOn(
      isPresented: isPresented,
      request: EgislashOnRequest(link: link, environment: environment, locale: locale),
      onResult: onResult
    )
  }

  /// Como `egislashOn(isPresented:token:…)`, con una petición ya armada.
  public func egislashOn(
    isPresented: Binding<Bool>,
    request: EgislashOnRequest,
    onResult: @escaping @MainActor (EgislashOnResult) -> Void
  ) -> some View {
    background(PresentadorEgislash(isPresented: isPresented, request: request, onResult: onResult))
  }
}

/// Un controlador invisible en la jerarquía de la vista: es desde donde UIKit presenta el SDK.
private struct PresentadorEgislash: UIViewControllerRepresentable {
  @Binding var isPresented: Bool
  let request: EgislashOnRequest
  let onResult: @MainActor (EgislashOnResult) -> Void

  func makeCoordinator() -> Coordinador { Coordinador() }

  func makeUIViewController(context: Context) -> UIViewController {
    let ancla = UIViewController()
    ancla.view.isHidden = true
    ancla.view.isUserInteractionEnabled = false
    return ancla
  }

  func updateUIViewController(_ ancla: UIViewController, context: Context) {
    guard isPresented, !context.coordinator.abierta else { return }
    context.coordinator.abierta = true
    let cerrar = $isPresented
    let peticion = request
    let entregar = onResult
    let coordinador = context.coordinator
    // Fuera del ciclo de actualización: presentar dentro de él lo rechaza UIKit.
    Task { @MainActor in
      let resultado = await EgislashOn.start(from: ancla, request: peticion)
      coordinador.abierta = false
      cerrar.wrappedValue = false
      entregar(resultado)
    }
  }

  final class Coordinador {
    var abierta = false
  }
}
