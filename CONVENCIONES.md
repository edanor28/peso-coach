# Convenciones de código - PesoCoach iOS

## 1. Arquitectura

Arquitectura **Service-Driven Views** adaptada a SwiftUI moderno (iOS 17+):

```
PesoCoach/
├── App/                  # Punto de entrada de la app y configuración de Firebase
├── Models/               # Structs inmutables, Codable, Identifiable
├── Views/                # SwiftUI Views declarativas que consumen @Environment(\.services)
│   ├── Auth/             # Acceso y autenticación (correo/contraseña, recuperación)
│   ├── Onboarding/       # Cuestionario inicial (3 pasos)
│   ├── PlanGeneration/   # GeneratingPlanView: la IA creando el plan
│   ├── Home/             # HoyView y HoyDescansoView
│   ├── Session/          # SessionView (sesión en curso) y RestView (descanso)
│   ├── Plan/             # PlanView
│   ├── Progress/         # ProgressView
│   ├── Profile/          # ProfileView
│   └── Components/       # Componentes reutilizables (GlassCard, MatteCard, FloatingTabBar...)
├── ViewModels/           # Reserva arquitectónica (vacío en PMV actual; lógica en Servicios y Vistas)
├── Services/             # Lógica de negocio y clientes de Firebase con @Observable y protocolos
│   ├── AuthServiceProtocol.swift / FirebaseAuthService.swift
│   ├── PlanServiceProtocol.swift / FirestorePlanService.swift
│   ├── WeightServiceProtocol.swift / FirestoreService.swift
│   ├── WorkoutSessionServiceProtocol.swift / FirestoreWorkoutSessionService.swift
│   ├── NotificationService.swift
│   ├── FirestoreWrite.swift (helper de carrera con timeout offline)
│   └── ServiceContainer.swift (inyección de dependencias .live() / .mock())
├── Theme/                # Única fuente de colores, tipografías y estilos
│   ├── Palette.swift
│   ├── Typography.swift
│   ├── GlassModifiers.swift      # .glassCard() y .matteCard()
│   ├── ButtonStyles.swift
│   └── AmbientBackground.swift
├── Resources/Fonts/      # InstrumentSerif-Regular.ttf, InstrumentSerif-Italic.ttf
└── Utils/                # Extensiones, formateadores y helpers puros
```

- **Vistas (`Views/`):** Vistas declarativas de SwiftUI que consumen directamente los protocolos de servicio inyectados mediante `@Environment(\.services)` (`ServiceContainer`). Manejan estado local efímero de UI mediante `@State` (hojas modales, selecciones temporales, animaciones).
- **Servicios (`Services/`):** Clases `@Observable` y `@MainActor` que implementan los protocolos (`AuthServiceProtocol`, `PlanServiceProtocol`, `WeightServiceProtocol`, `WorkoutSessionServiceProtocol`) encapsulando la lógica de negocio, clientes de Firebase (Auth, Firestore, Functions) y persistencia offline. Cuentan con implementaciones duales (`.live()` para producción y `.mock()` para previsualizaciones/pruebas).
- **ViewModels (`ViewModels/`):** En el PMV actual, la lógica reactiva está centralizada en los Servicios y en el estado `@State` de las Vistas (`ViewModels/` permanece vacío como reserva arquitectónica). Si una pantalla futura requiere agregaciones complejas que no pertenezcan a los servicios globales ni a la vista, se creará un ViewModel `@Observable` dedicado.

La referencia visual completa está en `guia-diseño.md` y en el archivo de Figma que enlaza. Esta sección solo fija **cómo se implementa**.

## 2. Reglas de interfaz y Glassmorphism (dirección "Obsidian Carmine & Champagne")

- **Tokens, nunca valores sueltos.** Las vistas no contienen hex, `Color(red:...)`, ni colores del sistema (`.red`, `.green`, `.blue`). Todo sale de `Palette`. Los tamaños de fuente, radios y espaciados repetidos van a constantes en `Theme/`.
- **Paleta:** Obsidian puro OLED (`ink #0A0A0C`), carbón satinado (`matte #131418`), Carmine Hyper-Red (`red #E63946`), Crimson Deep (`burgundy #9B111E`), y acento secundario de IA en Champagne Platinum (`champagne #F3E5AB`) y Molten Gold (`gold #E5C07B`).
- **Cristal solo en la capa flotante.** `.glassCard(cornerRadius:padding:)` se usa en: tab bar, una tarjeta hero por pantalla, el disco del temporizador, la opción seleccionada del onboarding y el día seleccionado del plan. Listas, filas y tarjetas de apoyo usan `.matteCard(cornerRadius:)`.
- **Fondo ambiental obligatorio.** Toda vista raíz va sobre `AmbientBackground`: negro obsidian con manchas desenfocadas de crimson profundo, carmine y sutil halo champagne para el Coach IA. Sin él, `.ultraThinMaterial` se ve gris plano. El fondo es **estático**: no animar el blur.
- **Botones:** `PrimaryButtonStyle` (degradado carmine redHi -> redDeep, cápsula), `SecondaryButtonStyle`, `DestructiveButtonStyle` (contorno, nunca relleno carmín).
- **Tipografía:** SF Pro del sistema para la interfaz; **Instrument Serif** solo en titulares (con una palabra en cursiva color `blush` o `primary`). Registrar las fuentes en `Info.plist` (`UIAppFonts`) y verificar el nombre PostScript real en el `.ttf`.
- **Iconos:** SF Symbols. Sin emojis en la interfaz.
- **Accesibilidad:** el cristal respeta `accessibilityReduceTransparency` (cae a superficie mate) y las animaciones respetan Reduce Motion. Áreas táctiles de 44 pt como mínimo.
- **Gráficas:** se emplea exclusivamente `Swift Charts` (`import Charts`) respetando la paleta del proyecto.
- **Pantallas sin diseño:** no se inventan. Las pendientes están listadas en `guia-diseño.md` §7; si hace falta una, se anota en `PENDIENTES.md`.

### Esqueleto del Theme (punto de partida)

```swift
// Palette.swift
import SwiftUI

extension Color {
    init(hex: UInt32, opacity: Double = 1) {
        self.init(
            .sRGB,
            red: Double((hex >> 16) & 0xFF) / 255,
            green: Double((hex >> 8) & 0xFF) / 255,
            blue: Double(hex & 0xFF) / 255,
            opacity: opacity
        )
    }
}

enum Palette {
    static let ink = Color(hex: 0x0A0A0C)
    static let matte = Color(hex: 0x131418)
    static let surfaceElevated = Color(hex: 0x1B1D24)
    static let burgundy = Color(hex: 0x9B111E)
    static let red = Color(hex: 0xE63946)
    static let redHi = Color(hex: 0xFF535B)
    static let redDeep = Color(hex: 0x9B111E)
    static let redText = Color(hex: 0xFF8576)
    static let blush = Color(hex: 0xF2B3A9)
    static let champagne = Color(hex: 0xF3E5AB)
    static let gold = Color(hex: 0xE5C07B)
    static let paper = Color(hex: 0xF7F7F8)
    static let textSecondary = Color(hex: 0x9E9EA7)
    static let textTertiary = Color(hex: 0x62646F)
}
```

```swift
// GlassModifiers.swift
import SwiftUI

struct GlassCardModifier: ViewModifier {
    var cornerRadius: CGFloat = 28
    var padding: CGFloat = 20
    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency

    func body(content: Content) -> some View {
        let shape = RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
        content
            .padding(padding)
            .background {
                if reduceTransparency {
                    shape.fill(Palette.matte)
                } else {
                    shape.fill(.ultraThinMaterial)
                    shape.fill(
                        LinearGradient(
                            colors: [.white.opacity(0.15), .white.opacity(0.05)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                }
            }
            .overlay {
                shape.strokeBorder(
                    LinearGradient(
                        stops: [
                            .init(color: .white.opacity(0.40), location: 0),
                            .init(color: .white.opacity(0.06), location: 0.5),
                            .init(color: .white.opacity(0.18), location: 1)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 1
                )
            }
            .shadow(color: .black.opacity(0.3), radius: 14, x: 0, y: 10)
    }
}

struct MatteCardModifier: ViewModifier {
    var cornerRadius: CGFloat = 22

    func body(content: Content) -> some View {
        let shape = RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
        content
            .background(Palette.matte, in: shape)
            .overlay { shape.strokeBorder(.white.opacity(0.06), lineWidth: 1) }
    }
}

extension View {
    func glassCard(cornerRadius: CGFloat = 28, padding: CGFloat = 20) -> some View {
        modifier(GlassCardModifier(cornerRadius: cornerRadius, padding: padding))
    }

    func matteCard(cornerRadius: CGFloat = 22) -> some View {
        modifier(MatteCardModifier(cornerRadius: cornerRadius))
    }
}
```

```swift
// AmbientBackground.swift
import SwiftUI

struct AmbientBackground: View {
    var body: some View {
        ZStack {
            Palette.ink
            Circle()
                .fill(Palette.burgundy.opacity(0.9))
                .frame(width: 440, height: 440)
                .blur(radius: 110)
                .offset(x: -120, y: -300)
            Circle()
                .fill(Palette.red.opacity(0.28))
                .frame(width: 320, height: 320)
                .blur(radius: 120)
                .offset(x: 110, y: 260)
        }
        .ignoresSafeArea()
    }
}
```

Estos fragmentos son un punto de partida, no la versión final. Ajustar blur, tamaños y posiciones contra las capturas de Figma. Cada pantalla coloca las manchas en sitios distintos.

## 3. Código Swift

- **Concurrencia:** Uso estricto de `async/await` estructurado. Las operaciones de UI y los `ViewModels` van marcados con `@MainActor`.
- **Seguridad en tipos:**
  - Prohibido el force unwrap (`!`). Usar `guard let` o `if let` con retornos tempranos.
  - No usar `try!` ni `fatalError()` en flujos de datos normales.
- **Modelos y Datos:**
  - Todos los modelos sincronizados con Firestore conforman con `Codable` e `Identifiable`.
  - Usar `@DocumentID` para los identificadores de Firestore.
  - El plan generado por la IA llega como JSON estructurado. Incluye, por ejercicio, el consejo del coach que muestra la sesión (`CoachTip`).
- **Manejo de errores:**
  - Errores tipados mediante un `enum AppError: LocalizedError` con mensajes comprensibles para el usuario.
  - Ningún error crudo de red o Firebase se muestra sin procesar en la interfaz.
- **Vistas:** sin llamadas de red ni consultas a Firestore dentro de una `View`; todo pasa por ViewModels y Servicios inyectados.
- **Previews:** cada vista tiene `#Preview` sobre `AmbientBackground`, con datos de ejemplo.

## 4. Git y Commits

- Mensajes con formato convencional: `feat:`, `fix:`, `refactor:`, `docs:`, `chore:`.
- En español o inglés consistente en el cuerpo explicando el **porqué** del cambio.
