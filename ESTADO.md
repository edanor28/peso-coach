# Estado - PesoCoach iOS

Última actualización: 2026-10-13

## Qué funciona de verdad

Estructura de proyecto y target Xcode configurados para iOS 17.0+ con SwiftUI. La app arranca con ventana raíz en ContentView.

## Qué está hecho

- Proyecto de Firebase `peso-coach` (plan Spark) con Auth (correo y anónimo), Firestore con reglas por usuario y la app iOS `com.edward.pesocoach` registrada. El `GoogleService-Info.plist` está en la raíz del repo, sin usar todavía.
- Diseño de interfaz v1 en Figma: pantallas 1-12. PNGs disponibles en `docs/design/`.
- Documentación del proyecto: `GEMINI.md`, `CONVENCIONES.md`, `ROADMAP.md`, `guia-diseño.md`.
- Proyecto Xcode `PesoCoach.xcodeproj` (SwiftUI, iOS 17+, Bundle ID `com.edward.pesocoach`) con la estructura de carpetas de `CONVENCIONES.md §1`.
- Fuentes `InstrumentSerif-Regular.ttf` e `InstrumentSerif-Italic.ttf` descargadas en `PesoCoach/Resources/Fonts/` y registradas en `Info.plist` (`UIAppFonts`).
- Catálogo de assets `Assets.xcassets` con `AccentColor` y configuración de esquema compartido `PesoCoach.xcscheme`.

## Qué no existe todavía

- `Theme/` completo (Palette, Typography, GlassModifiers, ButtonStyles, AmbientBackground) y `ThemePreview`.
- Modelos de datos y protocolos de repositorio/servicio con implementaciones Mock.
- Pantallas y navegación del Hito 0.
- Cloud Function de Gemini y conexión con Firebase.

## Decisiones tomadas

- Dirección visual "Burdeos": oscura, cálida, cristal solo en la capa flotante. Sin verde, índigo ni azul.
- Tipografía: SF Pro del sistema + Instrument Serif embebida solo en titulares.
- SwiftUI, iOS 17+, MVVM, Firebase, Swift Charts, Gemini `gemini-2.5-flash` solo desde backend.
- Distribución por AltStore / SideStore, con Bundle Identifier inmutable (`com.edward.pesocoach`).

## Siguiente

Paso 2 del Hito 0 de `ROADMAP.md`: `Theme/` completo y la vista `ThemePreview` con todos los tokens y componentes sobre el fondo ambiental.
