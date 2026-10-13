# Estado - PesoCoach iOS

Última actualización: 2026-10-13

## Qué funciona de verdad

Estructura de proyecto y target Xcode para iOS 17.0+ con SwiftUI. `Theme/` completo (`Palette`, `Typography`, `GlassModifiers`, `ButtonStyles`, `AmbientBackground`) y vista `ThemePreview` con todos los tokens visuales, tipografía con Instrument Serif, componentes base y superficies sobre el fondo ambiental.

## Qué está hecho

- Proyecto de Firebase `peso-coach` (plan Spark) con Auth (correo y anónimo), Firestore con reglas por usuario y la app iOS `com.edward.pesocoach` registrada. El `GoogleService-Info.plist` está en la raíz del repo, sin usar todavía.
- Diseño de interfaz v1 en Figma: pantallas 1-12. PNGs disponibles en `docs/design/`.
- Documentación del proyecto: `GEMINI.md`, `CONVENCIONES.md`, `ROADMAP.md`, `guia-diseño.md`.
- Proyecto Xcode `PesoCoach.xcodeproj` (SwiftUI, iOS 17+, Bundle ID `com.edward.pesocoach`) con la estructura de carpetas de `CONVENCIONES.md §1`.
- Fuentes `InstrumentSerif-Regular.ttf` e `InstrumentSerif-Italic.ttf` descargadas en `PesoCoach/Resources/Fonts/` y registradas en `Info.plist` (`UIAppFonts`).
- Catálogo de assets `Assets.xcassets` con `AccentColor` y configuración de esquema compartido `PesoCoach.xcscheme`.
- `Theme/` completo:
  - `Palette.swift`: tokens `ink`, `matte`, `burgundy`, `red`, `redHi`, `redDeep`, `redText`, `blush`, `paper`, `textSecondary`, `textTertiary`.
  - `Typography.swift`: `Instrument Serif` (regular y cursiva en `blush`) + escala tipográfica SF Pro.
  - `GlassModifiers.swift`: `.glassCard()` (con soporte de accesibilidad reduceTransparency y estado seleccionado) y `.matteCard()`.
  - `ButtonStyles.swift`: `PrimaryButtonStyle`, `SecondaryButtonStyle`, `DestructiveButtonStyle` (contorno).
  - `AmbientBackground.swift`: fondo con manchas desenfocadas de burdeos y rojo estáticas.
- Componentes base en `PesoCoach/Views/Components/`: `Chip`, `CoachTip`, `ProgressSegments`, `OptionChip`.
- Galería `ThemePreview` en `PesoCoach/Views/ThemePreview.swift` visualizando todos los tokens y componentes.

## Qué no existe todavía

- Modelos de datos y protocolos de repositorio/servicio con implementaciones Mock (Paso 3).
- Pantallas y navegación del Hito 0 (Paso 4).
- Cloud Function de Gemini y conexión con Firebase.

## Decisiones tomadas

- Dirección visual "Burdeos": oscura, cálida, cristal solo en la capa flotante. Sin verde, índigo ni azul.
- Tipografía: SF Pro del sistema + Instrument Serif embebida solo en titulares (palabra en cursiva color `blush`).
- SwiftUI, iOS 17+, MVVM, Firebase, Swift Charts, Gemini `gemini-2.5-flash` solo desde backend.
- Distribución por AltStore / SideStore, con Bundle Identifier inmutable (`com.edward.pesocoach`).
- Compilación y CI/CD: GitHub Actions (runner macOS `macos-14` con Xcode 16) bajo demanda manual (`workflow_dispatch`), descartando la VM macOS local. Generación de `.ipa` sin firmar como artefacto de descarga.

## Siguiente

Paso 3 del Hito 0 de `ROADMAP.md`: Modelos y protocolos de repositorio/servicio (autenticación, plan, sesiones, peso) con implementaciones Mock que devuelvan datos iguales a los de las capturas (Eduardo, 78,4 kg, meta 73,0, plan de 4 días con “Pierna y glúteo” hoy). Las vistas solo hablan con los protocolos.
