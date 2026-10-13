# Estado - PesoCoach iOS

Última actualización: 2026-10-13

## Qué funciona de verdad

Estructura de proyecto y target Xcode para iOS 17.0+ con SwiftUI. `Theme/` completo (`Palette`, `Typography`, `GlassModifiers`, `ButtonStyles`, `AmbientBackground`) y vista `ThemePreview`. Modelos de datos (`Codable`, `Identifiable`) y protocolos de servicios (`AuthServiceProtocol`, `PlanServiceProtocol`, `WeightServiceProtocol`, `WorkoutSessionServiceProtocol`) con implementaciones `Mock` operativas y contenedor de dependencias `ServiceContainer` listo para inyección en SwiftUI.

## Qué está hecho

- Proyecto de Firebase `peso-coach` (plan Spark) con Auth (correo y anónimo), Firestore con reglas por usuario y la app iOS `com.edward.pesocoach` registrada. El `GoogleService-Info.plist` está en la raíz del repo, sin usar todavía.
- Diseño de interfaz v1 en Figma: pantallas 1-12. PNGs disponibles en `docs/design/`.
- Documentación del proyecto: `GEMINI.md`, `CONVENCIONES.md`, `ROADMAP.md`, `guia-diseño.md`, `docs/decisiones.md`.
- Proyecto Xcode `PesoCoach.xcodeproj` (SwiftUI, iOS 17+, Bundle ID `com.edward.pesocoach`) con la estructura de carpetas de `CONVENCIONES.md §1`.
- Fuentes `InstrumentSerif-Regular.ttf` e `InstrumentSerif-Italic.ttf` descargadas en `PesoCoach/Resources/Fonts/` y registradas en `Info.plist` (`UIAppFonts`).
- Catálogo de assets `Assets.xcassets` con `AccentColor` y configuración de esquema compartido `PesoCoach.xcscheme`.
- `Theme/` completo (`Palette`, `Typography`, `GlassModifiers`, `ButtonStyles`, `AmbientBackground`) y galería `ThemePreview`.
- Componentes base (`Chip`, `CoachTip`, `ProgressSegments`, `OptionChip`).
- Modelos (`PesoCoach/Models/`):
  - `UserProfile.swift`: datos de Eduardo (78,4 kg actual, 73,0 kg meta, 178 cm, 32 años, 4 días/sem).
  - `WorkoutSet.swift`: series con kilos, reps, target vs actual, estado completado y tiempo de descanso.
  - `Exercise.swift`: ejercicios con `coachTip` estructurado y array de series.
  - `DailyWorkout.swift`: jornada diaria con estado (Hecho, Hoy, Plan, Descanso), minutos, kcal y músculos.
  - `WorkoutPlan.swift`: semana completa de 4 días de entreno ("Pierna y glúteo" hoy, "Torso y empuje", "Tracción y core", "Full body") y 3 descansos.
  - `WeightEntry.swift`: histórico de peso y variación mensual (−2,1 kg este mes).
  - `WorkoutSession.swift`: estado de sesión activa, ejercicio actual, serie actual y cálculo de siguiente serie para descanso.
- Protocolos de servicio y Mocks (`PesoCoach/Services/`):
  - `AuthServiceProtocol` y `MockAuthService`.
  - `PlanServiceProtocol` y `MockPlanService` (simula retardo de IA).
  - `WeightServiceProtocol` y `MockWeightService`.
  - `WorkoutSessionServiceProtocol` y `MockWorkoutSessionService` (con cronómetro de sesión y cuenta atrás de descanso reales).
  - `ServiceContainer.swift`: inyección mediante `@Environment(\.services)`.
- CI/CD: Workflow `.github/workflows/build.yml` para compilar con Xcode 16 en GitHub Actions bajo demanda y empaquetar `.ipa` sin firmar para AltStore/SideStore.

## Qué no existe todavía

- Pantallas y navegación del Hito 0 (Paso 4).
- Cloud Function de Gemini y conexión con Firebase.

## Decisiones tomadas

- Dirección visual "Burdeos": oscura, cálida, cristal solo en la capa flotante. Sin verde, índigo ni azul.
- Tipografía: SF Pro del sistema + Instrument Serif embebida solo en titulares (palabra en cursiva color `blush`).
- SwiftUI, iOS 17+, MVVM, Firebase, Swift Charts, Gemini `gemini-2.5-flash` solo desde backend.
- Distribución por AltStore / SideStore, con Bundle Identifier inmutable (`com.edward.pesocoach`).
- Compilación y CI/CD: GitHub Actions (runner macOS `macos-latest` con Xcode 16) bajo demanda manual (`workflow_dispatch`), descartando la VM macOS local. Generación de `.ipa` sin firmar como artefacto de descarga.

## Siguiente

Paso 4 del Hito 0 de `ROADMAP.md`: Pantallas con su navegación, en este orden: Acceso (9), Onboarding (1, 10, 11), Creando tu plan (6, simulando la espera con un retardo), tab bar con Hoy (2), Plan (3), Progreso (4) y Perfil (5), hoja Registrar peso (12), Sesión (7) y Descanso (8) con temporizador real.
