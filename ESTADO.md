# Estado - PesoCoach iOS

Última actualización: 2026-10-14

## Qué funciona de verdad

- Toda la interfaz de los Hitos 0, 1, 2 y 3 implementada y navegable en SwiftUI (iOS 17+) sobre `AmbientBackground` y con diseño idéntico a las capturas de Figma y `docs/design/` (pantallas 1-16).
- Contenedor de servicios `ServiceContainer` con alternancia transparente entre datos simulados (`.mock()`) y producción con Firebase (`.live()`).
- Integración completa con Firebase iOS SDK (SPM, v11.0.0+):
  - `FirebaseAuthService`: autenticación (correo/contraseña), registro (`signUp`), listener de estado en tiempo real, persistencia de perfil y eliminación de cuenta.
  - `FirestoreService`: registro y sincronización en tiempo real de mediciones de peso en `users/{uid}/weights/` con actualización de `currentWeight`.
  - `FirestorePlanService`: persistencia y lectura en tiempo real del plan de entrenamiento en `users/{uid}/plans/current` y llamada a la Cloud Function de generación.
  - `FirestoreWorkoutSessionService`: gestión en vivo de sesiones de entrenamiento, cronómetros de trabajo y descanso, persistencia en subcolección `users/{uid}/sessions/{sessionId}` y actualización del estado del plan semanal a "Hecho".
- Flujo interactivo de entrenamiento:
  - `HoyView` con anillo de progreso dinámico, cálculo de tiempo restante y soporte automático para día de descanso (`HoyDescansoView`, pantalla 14).
  - `SessionView` con series interactivas, cronómetro real, consejo del coach y confirmación al salir (`ConfirmDiscardSessionSheet`, pantalla 16).
  - `RestView` con temporizador circular de cuenta atrás, microajuste de ±15 s y vista previa de la siguiente serie.
  - `SessionSummaryView` (pantalla 13) con métricas hero (minutos, series, ejercicios), evolución por ejercicio, retroalimentación del coach y registro de esfuerzo percibido.
- Módulo de "Progreso" con `Swift Charts`: evolución del peso con área degradada, punto destacado en el último registro, selector de rango temporal (`1S`, `1M`, `3M`, `6M`, `Todo`) con filtrado dinámico y cálculo de variación.
- Hoja modal "Registrar peso" (`RegisterWeightSheet`, pantalla 12) conectada a Firestore.
- Flujo de Onboarding en 3 pasos (edad, peso, objetivo, días, experiencia, material) con persistencia de perfil de usuario.
- Generación de rutinas de entrenamiento con IA mediante Google Gemini (`gemini-2.5-flash`) en Cloud Functions (`functions/src/index.ts`) con validación y esquema JSON estricto.
- Pantalla `GeneratingPlanView` (pantalla 6) interactiva y pantalla de error con recuperación `PlanGenerationErrorView` (pantalla 15).
- Inicialización centralizada de Firebase en `PesoCoachApp.swift` (`FirebaseApp.configure()`).
- Proyecto Xcode `PesoCoach.xcodeproj` configurado con dependencias de SPM, `-ObjC` en flags del linker y `GoogleService-Info.plist` enlazado en recursos.
- Cero acoplamiento entre interfaz y backend: las vistas de SwiftUI consumen exclusivamente protocolos inyectados en `@Environment(\.services)`.

- Implementación de la pantalla 17 (`ConfirmDeleteAccountSheet.swift`, según `docs/design/17-confirmar-eliminar-cuenta.jpg`): diálogo modal de confirmación para eliminación definitiva de cuenta, exigiendo escribir "ELIMINAR" textualmente, con botón destructivo de contorno (`.destructiveButton`) y opción de exportación de datos RGPD previa.
- Flujo de portabilidad y eliminación RGPD completo en `FirebaseAuthService`:
  - `exportUserData()`: genera un volcado JSON formateado de perfil, mediciones de peso, rutinas y sesiones completadas para descarga o compartición vía `ShareSheet`.
  - `deleteAccount()`: borrado atómico/recursivo de todas las subcolecciones de Firestore (`weights`, `plans`, `sessions`), del documento de perfil `/users/{uid}` y de la cuenta en `FirebaseAuth`.
- Reglas de seguridad estrictas de Cloud Firestore (`firestore.rules`) y configuración en `firebase.json`:
  - Default Deny en toda la base de datos (`match /{document=**} { allow read, write: if false; }`).
  - Restricción estricta de propiedad `isOwner(userId)` (`request.auth != null && request.auth.uid == userId`) en `/users/{userId}` y todas sus subcolecciones.
  - Funciones de validación de esquema, tipos y rangos de datos (`isValidUser`, `isValidWeightEntry`, `isValidWorkoutPlan`, `isValidWorkoutSessionRecord`).
  - Inmutabilidad de claves primarias y marcas temporales de creación en actualizaciones.
- Configuración de persistencia y caché offline en Firestore (`PersistentCacheSettings(sizeBytes: 100MB)`) en `PesoCoachApp.swift`.
- Accesibilidad completa:
  - Soporte de Dynamic Type en fuentes personalizadas Instrument Serif (`relativeTo: .largeTitle` y `.title`).
  - Soporte de "Reducir transparencia" adaptando `.glassCard` a `.matteCard`.
  - Etiquetas descriptivas de VoiceOver en `WeightChart` (evolución de peso) y `RestTimerDisc` (tiempo de descanso).

## Qué está hecho

- Proyecto Xcode `PesoCoach.xcodeproj` configurado para iOS 17.0+ con SwiftUI y Bundle ID `com.edward.pesocoach`.
- Firebase iOS SDK (`firebase-ios-sdk`) añadido mediante Swift Package Manager (solo `FirebaseAuth` y `FirebaseFirestore`).
- `GoogleService-Info.plist` enlazado al target en `PesoCoach/Resources/`.
- `Theme/` completo (Palette Burdeos, Typography con Instrument Serif embebida, GlassModifiers, ButtonStyles, AmbientBackground).
- Componentes base (`FloatingTabBar`, `NumberCard`, `DayStrip`, `ExerciseRow`, `SetRow`, `RestTimerDisc`, `RangeSegmented`, `WeightChart`, `Chip`, `CoachTip`, `ProgressSegments`, `OptionChip`).
- Modelos `Codable` e `Identifiable` (`UserProfile`, `WorkoutSet`, `Exercise`, `DailyWorkout`, `WorkoutPlan`, `WeightEntry`, `WorkoutSessionState`, `WorkoutSessionRecord`).
- Protocolos de servicio y Mocks (`AuthServiceProtocol`, `PlanServiceProtocol`, `WeightServiceProtocol`, `WorkoutSessionServiceProtocol`, `ServiceContainer`).
- Implementaciones reales de Firebase (`FirebaseAuthService`, `FirestoreService`, `FirestorePlanService`, `FirestoreWorkoutSessionService`).
- Backend en TypeScript (`functions/`) para Cloud Functions con endpoint `generateWorkoutPlan` que invoca `gemini-2.5-flash` y devuelve rutinas personalizadas estructuradas.
- Pantallas 1 a 17 implementadas y verificadas contra sus diseños en Figma y `docs/design/`.
- Reglas de seguridad `firestore.rules` y enlace en `firebase.json`.
- Enrutador de navegación `ContentView` con máquina de estados de flujo (incluye resumen de fin de sesión).
- CI/CD: Workflow de GitHub Actions `.github/workflows/build.yml` con trigger manual para runner `macos-latest` y empaquetado de `.ipa` sin firmar.

- Primera compilación en Xcode 16 vía GitHub Actions completada y .ipa generado como artefacto descargable.
- Sideloading e instalación exitosa del `.ipa` sin firmar mediante AltStore / SideStore en el iPhone físico personal del usuario.

## Qué no existe todavía

- Ajustes visuales finos tras el primer feedback de uso real en dispositivo físico.
- Verificación del coste de renderizado del blur y contraste de materiales en uso diario prolongado.

## Decisiones tomadas

- Dirección visual "Burdeos": oscura, cálida, cristal solo en la capa flotante. Sin verde, índigo ni azul.
- Tipografía: SF Pro del sistema + Instrument Serif embebida solo en titulares (palabra en cursiva color `blush`).
- SwiftUI, iOS 17+, MVVM, Swift Charts, Gemini `gemini-2.5-flash` solo desde backend con secreto `GEMINI_API_KEY`.
- Distribución por AltStore / SideStore con Bundle Identifier inmutable (`com.edward.pesocoach`).
- Compilación y CI/CD: GitHub Actions (runner macOS `macos-latest` con Xcode 16) bajo demanda manual (`workflow_dispatch`), descartando la VM macOS local. Generación de `.ipa` sin firmar como artefacto de descarga.
- Arquitectura desacoplada: vistas 100 % independientes de Firebase; inyección dinámica en `ServiceContainer`.
- Seguridad y RGPD: exportación de datos en JSON legible y borrado en cascada de subcolecciones antes de eliminar el usuario en Auth. Reglas de Firestore autorizadas mediante subagente especialista.

## Siguiente

Revisión del feedback del usuario tras la primera ejecución en su iPhone físico: ajustes visuales, ergonomía de interacción, contraste del cristal y mejoras detectadas.
