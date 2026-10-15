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
- **Sprint 1 — Bloque A (A1 a A10 de REVISION-BUILD-1.md) completado y verificado:**
  - **A1:** `AmbientBackground` encapsulado en `GeometryReader` con `.clipped()`, asegurando que los círculos de 440 pt no ensanchen el layout. Todas las pantallas raíz aplican el fondo en `.background` y respetan `.padding(.horizontal, 20)`.
  - **A2:** Titulares `Instrument Serif` protegidos de colisiones con la Dynamic Island mediante `.safeAreaInset(edge: .top)` con degradado y `.ultraThinMaterial` en `HoyView`, `HoyDescansoView`, `PlanView`, `ProgressView` y `ProfileView` (sin usar `.navigationTitle`).
  - **A3 & C8:** `FloatingTabBar` reposicionado dentro de `.safeAreaInset(edge: .bottom)` en `MainTabView` con degradado `Palette.ink`, evitando solapamientos al final de los `ScrollView`.
  - **A4:** Truncados `...` eliminados por completo: `SerifHeadline` refactorizado con concatenación de `Text` multilínea, `minimumScaleFactor(0.85)` y `fixedSize(horizontal: false, vertical: true)`; `CoachTip`, `ConfirmDeleteAccountSheet` y `ConfirmDiscardSessionSheet` con `lineLimit(nil)`.
  - **A5:** Márgenes y safe area superior corregidos en `SessionView` y `RestView` (`.padding(.top, 12)` y `.padding(.horizontal, 20)`).
  - **A6:** `DayStrip` con 7 cápsulas flexibles (`maxWidth: .infinity, minHeight: 78`) en `HStack(spacing: 8)` sin cortar la "D".
  - **A7:** Paso 3 de Onboarding adaptado a `ScrollView` vertical, botones fijados abajo con `.safeAreaInset(edge: .bottom)` y botón "Atrás" como enlace de texto ligero (`Palette.textSecondary`).
  - **A8:** `AuthView` optimizado para teclado: `ScrollView` interactivo, `@FocusState` entre email y password, submit labels `.next`/`.go` y flags de autocorrección/tipo de teclado.
  - **A9:** Eliminada vista fantasma "Tu peso 7 kg 8" y fondos transparentes en transiciones de `ContentView` y `GeneratingPlanView` mediante IDs únicos por flujo y bases opacas `Palette.ink`.
  - **A10:** Hoja modal de exportación RGPD en `ProfileView` corregida mediante generación asíncrona de archivo temporal JSON, spinner de actividad y presentación exclusiva vía `.sheet(item: $exportedItem)`.

- **Sprint 2 — Bloque B (B1 a B15 de REVISION-BUILD-1.md) completado y verificado:**
  - **B1 & B2:** Fuente única de verdad reactiva para el peso corporal entre `ProfileView`, `ProgressView` y `OnboardingView`. Actualización inmediata en `@MainActor` en `FirestoreService.addEntry`, creando el primer `WeightEntry` en `OnboardingView` y eliminando desincronizaciones entre pestañas.
  - **B3:** Fechas dinámicas coherentes con `Calendar.current` y `Locale(identifier: "es_ES")`. Día de la semana real marcado como `HOY` en `PlanView` y `HoyView`, y selector de fecha dinámico en `RegisterWeightSheet`.
  - **B4 & B5:** Respeto estricto del perfil de usuario en `GeneratingPlanView`, `WorkoutPlan` y servicios: soporte para planes de 2 a 6 días, nivel de experiencia y rutinas estrictamente con ejercicios corporales (`"Corporal"`) si se selecciona "Solo peso corporal". Todos los días cuentan con ejercicios (eliminados días con "0 ejercicios") y la sección "DESPUÉS" lista únicamente días posteriores con selección interactiva.
  - **B6 & B8:** `HoyView` sincronizado con el entrenamiento del día según el plan activo. Minutos restantes recalculados dinámicamente según ejercicios pendientes y botón CTA adaptativo ("Empezar entrenamiento ->", "Continuar entrenamiento ->", "¡Entrenamiento completado!").
  - **B7 & B9:** Todo plan inicia con `isCompleted = false` en todos sus ejercicios y series. `SessionView` arranca en la primera serie no completada. `ConfirmDiscardSessionSheet` recibe minutos reales (`max(0, ...)`) y series completadas con gramática singular/plural exacta ("menos de 1 minuto", "1 minuto", "X minutos", "1 serie completada", "Y series completadas").
  - **B10 & B11:** `RegisterWeightSheet` acotado entre 30,0 y 250,0 kg, con feedback háptico, cálculo dinámico de variación respecto al último registro y alerta de confirmación para saltos > 5,0 kg. En `ProgressView`, chip neutral "Sin cambios" sin flecha para variación cero o menos de 2 registros, y escala dinámica en `WeightChart`.
  - **B12 & B13:** Validaciones completas en los 3 pasos de Onboarding: Paso 1 con selección obligatoria y checkmark visible; Paso 2 con selección reactiva al tocar `+` o `-`, `.buttonRepeatBehavior(.enabled)`, advertencia en `CoachTip` si el plazo supera 52 semanas y estado inicial limpio (75 kg, 170 cm, 30 años, meta 70 kg); Paso 3 con exclusividad mutua para "Solo peso corporal" e impedimento de avance sin equipamiento.
  - **B14 & B15:** Validaciones de credenciales en `AuthView` (contraseña >= 8 caracteres), diferenciación clara de errores entre registro e inicio de sesión sin borrar la contraseña, limpieza de error al cambiar pestaña y diálogo de confirmación para cerrar sesión en `ProfileView` y para "Rehacer la semana" en `PlanView`.

## Qué no existe todavía

- Bloque C de `REVISION-BUILD-1.md`: Ajustes visuales finos y tokens de `guia-diseño.md` (opacidad de tarjetas, escala de componentes y microinteracciones).

## Decisiones tomadas

- Dirección visual "Burdeos": oscura, cálida, cristal solo en la capa flotante. Sin verde, índigo ni azul.
- Tipografía: SF Pro del sistema + Instrument Serif embebida solo en titulares (palabra en cursiva color `blush`).
- SwiftUI, iOS 17+, MVVM, Swift Charts, Gemini `gemini-2.5-flash` solo desde backend con secreto `GEMINI_API_KEY`.
- Distribución por AltStore / SideStore con Bundle Identifier inmutable (`com.edward.pesocoach`).
- Compilación y CI/CD: GitHub Actions (runner macOS `macos-latest` con Xcode 16) bajo demanda manual (`workflow_dispatch`), descartando la VM macOS local. Generación de `.ipa` sin firmar como artefacto de descarga.
- Arquitectura desacoplada: vistas 100 % independientes de Firebase; inyección dinámica en `ServiceContainer`.
- Seguridad y RGPD: exportación de datos en JSON legible y borrado en cascada de subcolecciones antes de eliminar el usuario en Auth. Reglas de Firestore autorizadas mediante subagente especialista.

## Siguiente

Ejecución del Sprint 3: Bloque C de `REVISION-BUILD-1.md` (Estilo, Tokens y Fidelidad a guia-diseño.md C1–C9).
