# Egislash ON SDK para iOS

Swift Package del SDK del participante de Egislash ON (versión 1.0.4). Es el mismo SDK que corre
en web y Android: se ve y se mueve igual, y la marca, los colores y los textos salen de la consola.

## Integración en 5 minutos

**1. Backend.** Crea la sesión con tu llave secreta. La respuesta trae `hostedLinkToken` (`st_…`):

```bash
curl -X POST https://<api>/identity/sessions \
  -H "Authorization: Bearer sk_…" -H "Idempotency-Key: $(uuidgen)" \
  -H "Content-Type: application/json" -d '{"flowId":"…"}'
```

La llave `sk_` vive solo en tu backend. La app recibe únicamente el `hostedLinkToken`.

**2. App.** En Xcode, *File → Add Package Dependencies…* y pega:

```
https://github.com/egislash/egislash-on-ios
```

con la regla *Up to Next Major Version* desde `1.0.4`. O en un `Package.swift`:

```swift
.package(url: "https://github.com/egislash/egislash-on-ios", from: "1.0.4")
```

Mínimo iOS 15. Agrega al `Info.plist` de tu app las tres llaves que un flujo puede pedir (cada
permiso se pide solo al llegar al paso que lo usa; sin la llave, iOS cierra la app al pedirlo y el
SDK te lo avisa en *debug*):

| Llave | Ejemplo de texto | Lo usa |
|---|---|---|
| `NSCameraUsageDescription` | Usamos la cámara para fotografiar tu identificación y comprobar que eres tú. | Documento, prueba de vida, videoacuerdo |
| `NSMicrophoneUsageDescription` | Usamos el micrófono para grabar tu aceptación en video. | Videoacuerdo |
| `NSLocationWhenInUseUsageDescription` | Usamos tu ubicación para registrar dónde completas el trámite. | Ubicación del dispositivo |

**3. Una línea.**

```swift
import EgislashOnSDK

// UIKit
let result = await EgislashOn.start(from: self, token: hostedLinkToken)
if case .completed(let sessionId) = result { esperarWebhook(sessionId) }

// Sin async
EgislashOn.start(from: self, token: hostedLinkToken) { result in /* … */ }

// SwiftUI
.egislashOn(isPresented: $verificando, token: hostedLinkToken) { result in
    if case .completed(let sessionId) = result { esperarWebhook(sessionId) }
}
```

Opcionales: `environment: .sandbox` (QA; por omisión `.production`) y `locale: Locale(identifier:
"en")` (por omisión, el idioma de la sesión o el del teléfono). En lugar de `token:` puedes pasar
`link:` con la liga completa (`URL`, p. ej. la de una *universal link*); el ambiente sale de su origen
y una liga de otro sitio se rechaza. La app nunca le pasa una URL del API al SDK.

Mientras no haya producción, las versiones publicadas traen solo sandbox y el valor por omisión
(`.production`) usa sandbox. Cuando una versión traiga producción, ese mismo código pasa a producción.

Solo puede haber una visita abierta a la vez; una segunda llamada mientras tanto devuelve
`.failed(reason: .sdkError, sessionId: nil)`.

## El resultado

Dice cómo terminó la visita, **nunca la decisión del trámite**: esa llega a tu backend por el
webhook `egislash.onboarding.v1.result`.

| `reason` (`.failed`) | Qué pasó | Qué hacer |
|---|---|---|
| `.expired` | La liga venció | Crear una sesión nueva |
| `.opensExhausted` | Se abrió más veces de las permitidas | Crear una sesión nueva |
| `.completed` | Esa sesión ya terminó | Consultar el resultado por webhook |
| `.cancelled` | La sesión se canceló | Crear una sesión nueva |
| `.deviceLocked` | La sesión vive en otro teléfono | Pedir que siga en ese teléfono |
| `.surfaceNotAllowed` | La política no permite esta superficie | Revisar la política de la liga |
| `.notFound` | Token con otra forma, de otro sitio o inexistente | Revisar qué token se pasó |
| `.network` | Sin conexión al abrir | Reintentar |
| `.sdkError` | El SDK no pudo arrancar | Revisar la integración |

`.completed(sessionId:)` es que la persona llegó al final; `.cancelled(sessionId:)`, que salió
(`nil` si la liga ni abrió).

## Firma y privacidad

Los XCFrameworks del SDK están firmados con el certificado de Egislash (autofirmado; Xcode registra
la huella la primera vez y avisa si cambia):

```
CN=Egislash ON SDK, O=Egislash, C=MX
SHA-256: F0:76:19:8B:75:73:0C:37:2B:3E:53:4E:F5:AB:CB:A5:90:21:DE:EF:AC:B9:C0:BA:1D:CE:01:96:26:27:4D:BF
```

`Flutter.xcframework` conserva la firma de su autor (FLUTTER.IO LLC). Cada zip se verifica además
con su checksum en `Package.swift`.

El paquete trae su `PrivacyInfo.xcprivacy` (sin rastreo) y cada componente binario el suyo.

### Capturas y grabación de pantalla

iOS no tiene una API pública para impedir capturas (no hay equivalente a `FLAG_SECURE` de Android).
Mientras el SDK está abierto hace lo que iOS sí permite:

- **Grabación o duplicado de pantalla** (grabación del sistema, AirPlay, cable o QuickTime): mientras
  dura, el SDK tapa la pantalla con un fondo negro y una frase que pide detenerla, y guarda el
  teclado. La grabación sale en negro. Al detenerla, la persona sigue donde estaba; al cerrar el
  SDK, tu app queda como estaba. Lo detecta con `sceneCaptureState` (iOS 17+) o
  `UIScreen.isCaptured` (iOS 15-16).
- **Captura de pantalla suelta**: no se puede impedir. iOS avisa cuando la imagen ya se guardó; el
  SDK solo lo anota en su registro, sin datos de la persona.

Límites: es una reacción, no un bloqueo. El cuadro que ya estaba en pantalla cuando empezó la
grabación puede quedar en ella, y una cámara externa siempre puede fotografiar la pantalla. Si iOS
reporta una grabación que no existe, el SDK queda tapado hasta que iOS deje de reportarla.

El SDK no usa el truco de meter la pantalla en la capa de un campo de contraseña
(`isSecureTextEntry`) para que las capturas salgan en negro. Apple dice que es un efecto secundario
sin garantía entre versiones de iOS, depende de vistas internas de UIKit que ya cambiaron entre
iOS 15 y 18, y envolver la vista de Flutter así pone en riesgo los toques, la accesibilidad y la
cámara del SDK.

## Versiones

| Versión | Estado |
|---|---|
| 1.0.3 | Funciona. Mientras la pantalla se graba o se duplica, el SDK queda tapado; las capturas sueltas se registran. |
| 1.0.4 | Vigente. La cámara (documento y prueba de vida) toma los colores, la forma y los textos de la marca configurada en la consola, en el idioma de la sesión. |
| 1.0.2 | Funciona. Sin producción en el SDK, el valor por omisión (`production`) usa sandbox. |
| 1.0.1 | Funciona; pedir `production` (el valor por omisión) responde `failed(sdkError)` mientras no haya producción. |
| 1.0.0 | **Retirada: no usar.** La captura de documento abría una página equivocada. |

## Licencia

Uso sujeto al contrato con Egislash: ver `LICENSE`. Los componentes de código abierto que incluye
el SDK y sus licencias están en `THIRD-PARTY-NOTICES`.

Contacto: sdk@egislash.com
