# Estado - PesoCoach iOS

Última actualización: 2026-10-14

## Qué funciona de verdad

- Toda la interfaz del Hito 0 implementada y navegable en SwiftUI (iOS 17+) sobre `AmbientBackground` y con diseño idéntico a las capturas de Figma (pantallas 1-12).
- Contenedor de servicios `ServiceContainer` con alternancia transparente entre datos simulados (`.mock()`) y producción con Firebase (`.live()`).
- Integración completa con Firebase iOS SDK (SPM, v11.0.0+):
  - `FirebaseAuthService`: autenticación (correo/contraseña), listener de estado en tiempo real, persistencia de perfil y eliminación de cuenta.
  - `FirestoreService`: registro y sincronización en tiempo real de mediciones de peso en `users/{uid}/weights/` con actualización de `currentWeight`.
- Inicialización centralizada de Firebase en `PesoCoachApp.swift` (`FirebaseApp.configure()`).
- Proyecto Xcode `PesoCoach.xcodeproj` configurado con dependencias de SPM, `-ObjC` en flags del linker y `GoogleService-Info.plist` enlazado en recursos.
- Cero acoplamiento entre interfaz y backend: las vistas de SwiftUI consumen exclusivamente protocolos inyectados en `@Environment(\.services)`.

## Qué está hecho

- Proyecto Xcode `PesoCoach.xcodeproj` configurado para iOS 17.0+ con SwiftUI y Bundle ID `com.edward.pesocoach`.
- Firebase iOS SDK (`firebase-ios-sdk`) añadido mediante Swift Package Manager (solo `FirebaseAuth` y `FirebaseFirestore`).
- `GoogleService-Info.plist` enlazado al target en `PesoCoach/Resources/`.
- `Theme/` completo (Palette Burdeos, Typography con Instrument Serif embebida, GlassModifiers, ButtonStyles, AmbientBackground).
- Componentes base (`FloatingTabBar`, `NumberCard`, `DayStrip`, `ExerciseRow`, `SetRow`, `RestTimerDisc`, `RangeSegmented`, `WeightChart`, `Chip`, `CoachTip`, `ProgressSegments`, `OptionChip`).
- Modelos `Codable` e `Identifiable` (`UserProfile`, `WorkoutSet`, `Exercise`, `DailyWorkout`, `WorkoutPlan`, `WeightEntry`, `WorkoutSessionState`).
- Protocolos de servicio y Mocks (`AuthServiceProtocol`, `PlanServiceProtocol`, `WeightServiceProtocol`, `WorkoutSessionServiceProtocol`, `ServiceContainer`).
- Implementaciones reales de Firebase (`FirebaseAuthService`, `FirestoreService`).
- Pantallas 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12 implementadas y verificadas visualmente contra sus PNGs en `docs/design/`.
- Diseños de referencia para pantallas 13-17 disponibles en `docs/design/`.
- Enrutador de navegación `ContentView` con máquina de estados de flujo.
- CI/CD: Workflow de GitHub Actions `.github/workflows/build.yml` con trigger manual para runner `macos-latest` y empaquetado de `.ipa` sin firmar.

## Qué no existe todavía

- Endpoint / Cloud Function de Gemini para generación de rutinas con IA en backend (Hito 2).
- Implementación de las pantallas 13-17 en SwiftUI (los diseños de referencia ya están en `docs/design/`).

## Decisiones tomadas

- Dirección visual "Burdeos": oscura, cálida, cristal solo en la capa flotante. Sin verde, índigo ni azul.
- Tipografía: SF Pro del sistema + Instrument Serif embebida solo en titulares (palabra en cursiva color `blush`).
- SwiftUI, iOS 17+, MVVM, Swift Charts, Gemini `gemini-2.5-flash` solo desde backend.
- Distribución por AltStore / SideStore con Bundle Identifier inmutable (`com.edward.pesocoach`).
- Compilación y CI/CD: GitHub Actions (runner macOS `macos-latest` con Xcode 16) bajo demanda manual (`workflow_dispatch`), descartando la VM macOS local. Generación de `.ipa` sin firmar como artefacto de descarga.
- Arquitectura desacoplada: vistas 100 % independientes de Firebase; inyección dinámica en `ServiceContainer`.

## Siguiente

Hito 2 de `ROADMAP.md`: Onboarding y generación de plan con IA (Cloud Function / endpoint backend con Google Gemini API `gemini-2.5-flash`, estructuración de `WorkoutPlan` en Firestore y conexión interactiva del flujo de generación en `GeneratingPlanView`).
