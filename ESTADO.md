# Estado - PesoCoach iOS

Última actualización: 2026-10-13

## Qué funciona de verdad

Toda la interfaz del Hito 0 implementada y navegable en SwiftUI (iOS 17+) sobre `AmbientBackground` y con diseño idéntico a las capturas de Figma:
- **Acceso (9):** formulario de login/registro en tarjeta de cristal, botón primario y botón Apple.
- **Onboarding (1, 10, 11):** selección de objetivo con cristal destacado, rejilla 2x2 de `NumberCard` con microajustes y consejo del coach, selector de días (2-6), experiencia y material en `FlowLayout`.
- **Creando tu plan (6):** animación secuencial de progreso de la IA y transición fluida.
- **MainTabView con FloatingTabBar de cristal (34 pt radio):**
  - **Hoy (2):** tarjeta hero con anillo de progreso 1/4 y lista mate de ejercicios con check tachado.
  - **Plan (3):** tira `DayStrip` de 7 días, tarjeta hero del día con grupos musculares y botón "Rehacer la semana".
  - **Progreso (4):** cifra protagonista 78,4 kg con chip de variación, gráfica con `Swift Charts` (`LineMark`, `AreaMark` degradado y `PointMark` halo) y selector de rango.
  - **Hoja Registrar peso (12):** `BottomSheet` con valor de 88 pt, regla interactiva con selector rojo y microajustes de ±0,1 kg.
  - **Perfil (5):** avatar burdeos con inicial "E" en serif itálica, 3 estadísticas, resumen de entrenamiento y botón destructivo de contorno.
- **Sesión (7) y Descanso (8):** cronómetro real de entrenamiento, marcado de series con kilos y reps, tarjeta de consejo del coach y disco de descanso `RestTimerDisc` con anillo decreciente y ajuste de ±15 s.
- **Arquitectura desacoplada:** todas las vistas interactúan exclusivamente con protocolos (`AuthServiceProtocol`, `PlanServiceProtocol`, `WeightServiceProtocol`, `WorkoutSessionServiceProtocol`) inyectados vía `@Environment(\.services)`.

## Qué está hecho

- Proyecto Xcode `PesoCoach.xcodeproj` configurado para iOS 17.0+ con SwiftUI y Bundle ID `com.edward.pesocoach`.
- `Theme/` completo (Palette Burdeos, Typography con Instrument Serif embebida, GlassModifiers, ButtonStyles, AmbientBackground).
- Componentes base (`FloatingTabBar`, `NumberCard`, `DayStrip`, `ExerciseRow`, `SetRow`, `RestTimerDisc`, `RangeSegmented`, `WeightChart`, `Chip`, `CoachTip`, `ProgressSegments`, `OptionChip`).
- Modelos `Codable` e `Identifiable` (`UserProfile`, `WorkoutSet`, `Exercise`, `DailyWorkout`, `WorkoutPlan`, `WeightEntry`, `WorkoutSessionState`).
- Protocolos de servicio y Mocks con datos reales de las capturas (Eduardo, 78,4 kg, meta 73,0 kg, 4 días de entrenamiento).
- Pantallas 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12 implementadas y verificadas visualmente contra sus PNGs en `docs/design/`.
- Enrutador de navegación `ContentView` con máquina de estados de flujo.
- CI/CD: Workflow de GitHub Actions `.github/workflows/build.yml` con trigger manual para runner `macos-latest` y empaquetado de `.ipa` sin firmar.

## Qué no existe todavía

- Conexión real con Firebase SDK (FirebaseAuth, FirebaseFirestore) y `GoogleService-Info.plist` enlazado (Hito 1).
- Cloud Function de Gemini para generación de rutinas en backend (Hito 2).
- Implementación de las pantallas 13-17 en SwiftUI (los diseños de referencia ya están en `docs/design/`).

## Decisiones tomadas

- Dirección visual "Burdeos": oscura, cálida, cristal solo en la capa flotante. Sin verde, índigo ni azul.
- Tipografía: SF Pro del sistema + Instrument Serif embebida solo en titulares (palabra en cursiva color `blush`).
- SwiftUI, iOS 17+, MVVM, Swift Charts, Gemini `gemini-2.5-flash` solo desde backend.
- Distribución por AltStore / SideStore con Bundle Identifier inmutable (`com.edward.pesocoach`).
- Compilación y CI/CD: GitHub Actions (runner macOS `macos-latest` con Xcode 16) bajo demanda manual (`workflow_dispatch`), descartando la VM macOS local. Generación de `.ipa` sin firmar como artefacto de descarga.

## Siguiente

Hito 1 de `ROADMAP.md`: Conectar Firebase (SPM con FirebaseAuth y FirebaseFirestore, enlazar `GoogleService-Info.plist` e implementar `AuthService` y `FirestoreService` reales detrás de los protocolos ya existentes, sin modificar las vistas).
