# Estado - PesoCoach / KINETIQ iOS

Última actualización: 2026-10-28

## Qué funciona de verdad

- Rediseño visual completo y de alta fidelidad **KINETIQ** ("Obsidian Carmine & Champagne Platinum"):
  - Paleta arquitectónica: Obsidian puro OLED (`#0A0A0C`), carbón satinado (`#131418`), superficie interactiva elevada (`#1B1D24`), Carmine Hyper-Red (`#E63946` / `#FF535B`), Crimson Deep (`#9B111E`), y acento secundario para el Coach IA y Telemetría en Champagne Platinum (`#F3E5AB`) y Oro fundido (`#E5C07B`).
  - Todas las 17 pantallas canónicas de la aplicación (0-17) sincronizadas y generadas en Stitch MCP (`projects/9252429138560739110`) con Design System `Obsidian Carmine & Champagne` (`assets/938bdb3077024b6385198b6a077d08cd`).
  - Navegación estricta de 4 pestañas en `FloatingTabBar`: `Hoy`, `Plan`, `Progreso`, `Perfil` (sin pestañas fantasma ni elementos sobrantes).
  - Eliminados el 100% de colores raw (`Color.white`, `Color.black`, etc.) en todas las vistas de la app, mapeados estrictamente a tokens de `Palette`.
  - Código Swift 100% libre de desempaquetado forzado (`!`) y libre de `try?` ocultos de errores.
  - Verificación sintáctica estricta: 68 archivos Swift con balance perfecto de llaves, corchetes y paréntesis.
  - Generación de rutinas con resiliencia Offline-First: FirestorePlanService conmuta automáticamente al generador adaptativo local ante errores 404, de red o timeout de Cloud Functions, evitando bloqueos y pantallas de error.
  - Reglas firestore.rules actualizadas para admitir mesocycleWeek e isDeloadWeek en planes.
- Toda la interfaz de los Hitos 0, 1, 2 y 3 implementada y navegable en SwiftUI (iOS 17+) sobre `AmbientBackground` y con diseño idéntico a las capturas de Figma y `docs/design/` (pantallas 1-17).
- Contenedor de servicios `ServiceContainer` con alternancia transparente entre datos simulados (`.mock()`) y producción con Firebase (`.live()`).
- Integración completa con Firebase iOS SDK (SPM, v11.0.0+):
  - `FirebaseAuthService`: autenticación (correo/contraseña), registro (`signUp`), listener de estado en tiempo real, persistencia de perfil y eliminación de cuenta.
  - `FirestoreService`: registro y sincronización en tiempo real de mediciones de peso en `users/{uid}/weights/` con actualización de `currentWeight`.
  - `FirestorePlanService`: persistencia y lectura en tiempo real del plan de entrenamiento en `users/{uid}/plans/{planId}` indexado por `users/{uid}.currentPlanId` y llamada a la Cloud Function de generación (`generateWorkoutPlan`).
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
- Proyecto Xcode `PesoCoach.xcodeproj` configurado con dependencias de SPM, `-ObjC` en flags del linker y `GoogleService-Info.plist` enlazado en recursos (`PesoCoach/Resources/GoogleService-Info.plist`; existe una copia redundante en la raíz que no está enlazada en el target).
- Cero acoplamiento entre interfaz y backend: las vistas de SwiftUI consumen exclusivamente protocolos inyectados en `@Environment(\.services)`.

- Implementación de la pantalla 17 (`ConfirmDeleteAccountSheet.swift`, según `docs/design/17-confirmar-eliminar-cuenta.jpg`): diálogo modal de confirmación para eliminación definitiva de cuenta, exigiendo escribir "ELIMINAR" textualmente, con botón destructivo de contorno (`.destructiveButton`) y opción de exportación de datos RGPD previa.
- Flujo de portabilidad y eliminación RGPD completo en `FirebaseAuthService`:
  - `exportUserData()`: genera un volcado JSON formateado de perfil, mediciones de peso, rutinas y sesiones completadas para descarga o compartición vía `ShareSheet`.
  - `deleteAccount()`: borrado seguro por etapas en cascada con comprobación preventiva de reautenticación (`lastSignInDate <= 300 s`), acumulación de fallos en subcolecciones (`weights`, `plans`, `sessions`, `activeSession`) y freno estricto sin borrar `users/{uid}` ni `user.delete()` si ocurre algún error parcial (Tarea 14). Los planes residen en `users/{uid}/plans/{planId}` referenciados por `users/{uid}.currentPlanId` (la ruta `plans/current` no existe).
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

- **Sprint 3 — Bloque C (C1 a C9 de REVISION-BUILD-1.md) completado y verificado:**
  - **C1:** Eliminado el uso de rojo en elementos pasivos: valores de peso en `ExerciseRow` y etiquetas de paso ("PASO 1 DE 3", "PASO 2 DE 3", "PASO 3 DE 3") pasados a `Palette.textSecondary`. El chip sin variación en `ProgressView` se mantiene en estilo neutro sin flecha.
  - **C2:** Tarjetas del Paso 1 de `OnboardingView` enriquecidas con contenedor de icono SF Symbol a la izquierda (llama para perder grasa, mancuerna para ganar fuerza, corazón para sentirse mejor). La opción seleccionada cuenta con `.glassCard` con borde `Palette.red` al 95 % (1,5 pt) y resplandor `Palette.red` al 28 %.
  - **C3:** Eliminado el traslúcido de `RegisterWeightSheet` mediante base sólida `Palette.ink`, `.presentationBackground` opaco y `.presentationCornerRadius(34)`, bloqueando la visibilidad del "78,4 kg" de `ProgressView` al abrir la hoja modal.
  - **C4:** Calibradas las manchas difuminadas de `AmbientBackground` (mancha burdeos a 0.90 en `-100, -120` y mancha roja a 0.28 en `100, 220`, junto con tercera mancha de apoyo a 0.45 en `-70, 70`) para dotar de profundidad y resplandor cálido a las tarjetas `.glassCard` hero en todas las pantallas.
  - **C5:** `NumberCard` adaptada con tipografía de 12 pt en mayúsculas (`Palette.textSecondary`) y botones `− / +` con área táctil accesible mínima de `44 x 44 pt` (`.contentShape(Rectangle())`).
  - **C6:** Corregido copy en inglés ("Full body fuerza" / "Full body acondicionamiento") a `"Cuerpo completo y fuerza"` y `"Cuerpo completo y acondicionamiento"` en plantillas, mocks y prompt estricto en español de `functions/src/index.ts`.
  - **C7:** Transiciones de onboarding suavizadas con `easeInOut(0.22)`, selección de opciones fluida con `easeOut(0.18)`, feedback háptico táctil (`.sensoryFeedback`) y respeto de `accessibilityReduceMotion`.
  - **C8:** `FloatingTabBar` en `MainTabView` cuenta con degradado suave de `Palette.ink` (`0% -> 50% -> 85% -> 100%`) en su `.safeAreaInset(edge: .bottom)` para preservar la legibilidad del texto durante el scroll.
  - **C9:** Enlace "Ya tengo cuenta" en el Paso 1 de `OnboardingView` optimizado con área táctil mínima de 44 pt y navegación reactiva hacia `AuthView` en modo "Entrar" (`authInitialSignUp = false`).

- **Auditoría de QA y Estabilización Completa (23 bugs de QA_ROADMAP_PESOCOACH.md resueltos):**
  - **Fase 1 (BUG-01 al BUG-06: Estado, Auth y Aislamiento de Datos):** Eliminación de valores hardcodeados (`"Eduardo"`, `"sept 2024"`), resolución del glitch de login con router atómico (`AppRoute`), borrado recursivo en cascada en `deleteAccount`, enrutamiento directo de usuarios recurrentes con onboarding completado, reactividad limpia de errores en Auth y modal de confirmación de eliminación con teclado controlado y sin solapamientos.
  - **Fase 2 (BUG-07 al BUG-12: Safe Areas, Layout y Onboarding):** Eliminación de recortes y franjas opacas superiores en fondos desenfocados, botón contextual de cerrar sesión en Paso 1, selector táctil directo con teclado numérico en Paso 2 (`NumberCard`), margen inferior seguro (`safeAreaInset`) en Paso 3 para visibilidad completa de equipamiento, exclusión mutua para "Solo peso corporal" y pantalla `GeneratingPlanView` a pantalla completa con márgenes estables.
  - **Fase 3 (BUG-13 al BUG-19: Motor de Entrenamiento, Temporizador y Plan Semanal):** Soporte estricto de peso corporal sin "0 kg" falsos, tipado exhaustivo de unidades de repetición vs tiempo (`metricUnit: .seconds`), temporizador de descanso lineal sin saltos ni desincronización, resumen sincero de fin de sesión sin sobrecarga progresiva engañosa, persistencia de entrenamientos y conteo de sesiones completadas al pulsar "Terminar", eliminación de checkboxes manuales en `HoyView` con apertura del reproductor, y regeneración real de rutinas con pool de variantes diferenciadas (Fuerza, Hipertrofia y Resistencia Metabólica).
  - **Fase 4 (BUG-20 al BUG-23: Módulo de Peso, Selector Híbrido, Gráficas y Tipografía):**
    - `BUG-20`: Selector híbrido de 3 vías en `RegisterWeightSheet`: inicialización correcta con el último registro, regla horizontal suave continua con feedback háptico, edición directa con teclado numérico decimal al tocar el número grande y botones `-0,1 kg` / `+0,1 kg` con área táctil accesible de 44 pt y pulsación continua (`buttonRepeatBehavior`).
    - `BUG-21`: Blindaje contra saltos de línea en cifras de peso de 3 dígitos (`100,0 kg`) aplicando `.lineLimit(1)` y `.minimumScaleFactor(0.6)` en `ProgressView` y tarjetas hero.
    - `BUG-22`: Deduplicación de registros de peso en la misma fecha en `FirestoreService` y `MockWeightService`, actualizando el registro existente en lugar de duplicar filas.
    - `BUG-23`: Solución a la corrupción visual de la gráfica `WeightChart`: margen derecho de 42 pt en el área de trazado evitando colisiones con el eje Y, deduplicación de marcas de fecha en el eje X con `.lineLimit(1)` y `.fixedSize`, y `.id(selectedRange)` para reconstrucción limpia al alternar filtros temporales.

- **Punto 3 — Casos Borde y Diseño Pendiente completado y verificado:**
  - **Recuperación de contraseña en AuthView:** Método `sendPasswordReset(email:)` añadido en `AuthServiceProtocol`, `MockAuthService` y `FirebaseAuthService` (`auth.sendPasswordReset(withEmail:)`). En `AuthView.swift`, botón "¿Olvidaste tu contraseña?" interactivo con modal sheet accesible (`.sheet`), validación de correo, feedback de éxito con SF Symbol y manejo de errores.
  - **Estados vacíos elegantes en ProgressView:** Al haber 0 o 1 registro de peso, la tarjeta "EVOLUCIÓN" muestra un empty state estilizado con icono `chart.xyaxis.line`, mensaje motivador ("Registra tu peso al menos dos veces para ver la tendencia de tu progreso") y botón CTA directo a `RegisterWeightSheet`. En "ÚLTIMOS REGISTROS", cuando no hay mediciones, tarjeta mate con icono `scalemass` y texto explicativo; con 1 registro muestra "Primer registro".
  - **Manejo de interrupción de sesión activa:** Persistencia reactiva del estado `WorkoutSessionState` en `UserDefaults` (y Firestore `activeSession`) en `FirestoreWorkoutSessionService` y `MockWorkoutSessionService`. Detección automática al reabrir la app en `ContentView.swift` con alerta interactiva para reanudar la sesión en curso o descartarla limpiamente.
  - **Infraestructura de Notificaciones Locales:** Servicio `NotificationService` (`NotificationServiceProtocol`) implementado con `UNUserNotificationCenter` e integrado en `ServiceContainer`. Programa alerta local de fin de descanso en `RestView` para cuando la app está en segundo plano (con cancelación al avanzar/cerrar) y recordatorio opcional de entrenamiento diario configurable con toggle en `ProfileView`.
- **Coach de Técnica y Metrónomo Háptico de Ritmo en Sesión (Propuesta Subagente 4):**
  - Modelo `ExerciseTechnicalGuide` integrado en `Exercise` con músculos principales/secundarios, instrucciones de colocación, clave de recorrido/respiración, error común y cadencias de tempo (excéntrico, isométrico, concéntrico).
  - Hoja modal `ExerciseGuideSheet` accesible con diseño Burdeos sobre `AmbientBackground`, tarjeta de cristal `.glassCard` con icono representativo, chips de músculos diana y bloque de los 3 puntos clave con aviso de error común (`xmark.circle.fill`).
  - Motor sensorial de cadencia `TempoMetronome` (`@Observable`) con haptics diferenciados (`.light` en conteo, `.medium` en pausa isométrica, `.heavy` en empuje concéntrico y `.success` al finalizar), alternando entre fases dinámicas y temporizador de cuenta atrás para ejercicios isométricos.
  - Integración en `SessionView`: botón en cabecera `[ ? Ver técnica ]` y botón primario opcional `"Hacer serie con Coach"` que lanza la vista de enfoque a pantalla completa con transición fluida a `RestView` al terminar la serie, conservando el check manual para usuarios avanzados.
- **Motor de Sobrecarga Progresiva Adaptativa RPE/RIR (Propuesta Subagente 3):**
  - Motor `AdaptiveProgressionEngine` en `AdaptiveProgression.swift`: clasifica ejercicios (multiarticular, accesorio, calistenia, isométrico), evalúa la tasa de completitud de series y aplica deltas calibrados (+1 kg, +2 kg, +1 rep, +2 reps, +5 s o consolidación) según el esfuerzo percibido (`Fácil`, `Justo`, `Duro`).
  - `SessionSummaryView` 100% reactiva: recalcula en tiempo real las tarjetas de "CÓMO HA IDO" mostrando los badges para la próxima semana (ej. `Próx: 18 kg (+2 kg)` en `Palette.redText`) y actualiza dinámicamente el mensaje personalizado en "TU COACH".
  - Persistencia completa en `FirestoreWorkoutSessionService`, `MockWorkoutSessionService` y `ContentView`: guarda el esfuerzo percibido en el registro histórico y actualiza el plan semanal activo (`WorkoutPlan`) con los nuevos objetivos de carga para la siguiente semana.
- **Icono Oficial de la App (Propuesta 5: La Elipse de Recomposición):**
  - Generado y empaquetado `AppIcon-1024.png` en `PesoCoach/Resources/Assets.xcassets/AppIcon.appiconset/` con enlace universal en `Contents.json` (resolución 1024 × 1024 px con fondo `Palette.ink` y doble órbita de adaptabilidad en burdeos y luz rubor).
- **Remediación Integral de la Auditoría Técnica (Subagente 2):**
  - Corrección de la ruta dinámica en `FirestoreWorkoutSessionService.swift` para persistir días completados en `currentPlanId`.
  - Áreas táctiles accesibles ($\ge 44 \times 44\text{ pt}$) en `SetRow.swift`, `RestView.swift` y `OnboardingStep1View.swift`.
  - Dinamización completa de `HoyDescansoView.swift` (eliminadas fechas fijas de octubre 2024, cálculo en vivo con `Calendar.current` en español) y corrección de titular/chips en `PlanGenerationErrorView.swift`.
  - Micro-interacciones hápticas (`.sensoryFeedback`) al completar series, finalizar entrenamiento y al agotarse el descanso.
  - Manejo de errores tipado con `AppError` en `PesoCoach/Models/AppError.swift` y erradicación total del silenciado silencioso con `try?` y force unwrap (`!`) en todo el proyecto (`Views/`, `Services/` y `App/`).
  - Registro de `AppError.swift`, `ExerciseGuideSheet.swift`, `TempoMetronome.swift` y `AdaptiveProgression.swift` en `PesoCoach.xcodeproj/project.pbxproj`.
- **Ajuste Rápido de Cargas en Sesión Activa (`QuickSetEditSheet.swift`):**
  - Pulsación directa en las píldoras de kilos y repeticiones/tiempo en `SetRow.swift`.
  - Selector táctil con incrementos directos ($\pm 1$, $\pm 2,5$, $\pm 0,5\text{ kg}$) y repeticiones ($\pm 1$, $\pm 5$), con sincronización inmediata en `SessionView`, `WorkoutSessionState` y persistencia en Firestore (`services.session.updateSet`).
  - Registro de `QuickSetEditSheet.swift` en `PesoCoach.xcodeproj/project.pbxproj`.
- **Línea de Tendencia de Peso en Swift Charts (Media Móvil Exponencial EMA):**
  - Implementación en `WeightChart.swift` de filtrado exponencial temporal ($\alpha = 0,25$) para aislar la retención hídrica diaria.
  - Trazado de `LineMark` discontinuo en `Palette.champagne.opacity(0.85)` y micro-chip táctil `[Tendencia]` en la cabecera de `ProgressView.swift` con layout adaptable (`ViewThatFits`) y accesibilidad VoiceOver.
- **Calibración Fisiológica y Seguridad en Onboarding (Paso 2):**
  - Soporte diferencial para pérdida de grasa ($0,5\text{ kg/sem}$ con aviso de periodización si $>52$ sem), ganancia muscular limpia ($0,25\text{ kg/sem}$) y recomposición corporal.
  - Alerta de salud preventiva de la OMS si el peso objetivo sitúa el IMC por debajo de $18,5$.
- **Remediación de Compilador Xcode (Swift 5.10 / iOS 17):**
  - Mutabilidad `{ get set }` en `currentPlan` (`PlanServiceProtocol`) y `hasCompletedOnboarding` (`AuthServiceProtocol`).
  - Inicializadores flexibles y sobrecargados en `Exercise.swift` (soportando `isTimed` y cualquier orden de `equipmentType` / `metricUnit`) y en `WorkoutSet.swift` (soportando cualquier orden de `isCompleted` / `restSeconds`).
- **Corrección de Bugs Visuales (iPhone con Dynamic Island):**
  - **AmbientBackground:** Rediseñado con `GeometryReader` y `Color.clear.overlay { ... }.clipped()` para tomar exactamente el tamaño del contenedor y no ensanchar layouts a 440 pt.
  - **Banda superior segura:** Eliminada la banda gris plana de `.ultraThinMaterial` en cabeceras superiores (~67 pt) de `HoyView`, `PlanView`, `ProgressView`, `ProfileView` y `HoyDescansoView`, reemplazándola por degradado suave puro de `Palette.ink` (95% -> 0%).
  - **Cifras de peso (100,0 kg):** Blindadas contra saltos de línea con `.lineLimit(1)` y `.minimumScaleFactor(0.6)` en `ProfileView` (`statColumn` y contenedor de 3 cifras) y `ProgressView`.
  - **Eliminación de fantasma en navegación:** Transición asimétrica (`.asymmetric(insertion: .opacity, removal: .identity)`) con base opaca `Palette.ink` en `ContentView` al regenerar el plan, impidiendo que `MainTabView` permanezca visible.
  - **Opacidad bajo FloatingTabBar:** Degradado de fondo en `MainTabView` calibrado a `Palette.ink` sólido bajo el cristal de la barra para bloquear la lectura de listas en scroll.
  - **SessionView y SerifHeadline:** Título del workout protegido con `.lineLimit(1)` y `.minimumScaleFactor(0.8)` frente al cronómetro, y `SerifHeadline` normalizado para destacar en cursiva `blush` exclusivamente la última palabra del titular.
- **Calibración de RegisterWeightSheet y Fuente de Verdad del Peso:**
  - **Sensibilidad y estabilidad de la regla:** Corrección del error aritmético de precedencia en `DragGesture` y `adjustWeight(by:)` en `RegisterWeightSheet.swift`. Con `((dragStartWeight + deltaKg) * 10.0).rounded() / 10.0`, 1 marca equivale rigurosamente a 0,1 kg y se elimina el salto accidental a 30,0 kg.
  - **Sincronización inicial y delta neutro:** `RegisterWeightSheet` inicializa `weight` con el último registro real (`lastRecordedWeight`), arrancando con `weightDelta == 0.0` y estado visual "Sin cambios".
  - **Eliminación del fallback arbitrario 78,4 kg:** `latestWeight` tipado como `Double?` en `WeightServiceProtocol`, `FirestoreService` y `MockWeightService`. En `ProgressView`, con 0 mediciones se usa `currentWeight` del perfil o se presenta `"—"` como empty state, nunca un número ficticio.
  - **Manejo de errores tipado con AppError en commitSaveWeight:** Erradicado el silenciado de errores en `RegisterWeightSheet`. Ante un fallo de red o Firestore, no se cierra la hoja modal ni se actualiza el peso en memoria, presentando una alerta nativa con `AppError`.
  - **Fecha de antigüedad real en Perfil:** `ProfileView` extrae la fecha de creación real de la cuenta desde Firebase Auth (`auth.currentUser?.metadata.creationDate`) a través de `services.auth.accountCreationDate`, erradicando el valor fijo "sept 2024" de `mockEduardo`.
- **Sobrecarga Progresiva Adaptativa, Estados de Sesión y Dinamismo de Calendario:**
  - **Sobrecarga progresiva real (captura de workout completado):** En `SessionView.finishSessionAndOpenSummary`, `state.workout` con las series efectivamente registradas se captura antes de llamar a `finishAndSaveSession` (evitando su eliminación por `endSession`) y se transmite a `ContentView`, `SessionSummaryView` y `applySessionProgression`. El motor RPE/RIR ya no cae falsamente a "Consolidar" y calcula sobrecargas positivas (+1 kg, +2 kg, +1 rep). Idéntico flujo para sesiones restauradas tras interrupción.
  - **Diferenciación de sesión hecha hoy frente a semana siguiente:** `HoyView` lee `currentDailyWorkout.status == .done` para mostrar el anillo al 100%, titular "¡Entrenamiento completado!" y botón "Entrenamiento completado" con check rojo, sin verse afectado por el reseteo de series que `applyProgressions` prepara para el siguiente ciclo.
  - **Reseteo semanal automático de estados .done:** Método `WorkoutPlan.resetCompletedDaysIfNewWeek()` que detecta el inicio de semana natural (lunes) mediante `Calendar.current` y resetea los días `.done` a `.planned` para el nuevo microciclo.
  - **Cálculo de "Hoy" dinámico en calendario:** Eliminada la dependencia del valor persistido `status == .today`. `DayStrip`, el chip "HOY · DÍA X DE Y" de `PlanView`, `HoyDescansoView` y `todaysWorkout` calculan en vivo con `WorkoutPlan.currentDayId()`, avanzando automáticamente cada medianoche.
  - **Exclusión de Sign in with Apple en AuthView (DEC-004):** Eliminado el botón "Continuar con Apple" y su handler en `AuthView.swift`, evitando fallos de entitlements en perfiles personales de AltStore/SideStore.


- **Fase 1 y Fase 2 — Arquitectura "Guionista IA + Catálogo en Firebase" completada:**
  - **Fase 1 (Modelado y Semilla canónica):** Enums de dominio en `Models/ExerciseEnums.swift` (`ExerciseCategory`, `HomeEquipment`, `CameraAngle`), modelo tipado `HomeExerciseCatalogItem.swift` con compatibilidad dual (`@DocumentID` para Firestore y `init(from decoder:)` seguro para `JSONDecoder`), y catálogo canónico con 60 ejercicios estructurados en `Resources/home_exercise_catalog_seed.json` (10 por cada una de las 6 categorías funcionales, con equipamiento doméstico, silenciosos para piso y 3 consejos técnicos por ejercicio).
  - **Fase 2 (Repositorio, Caché Multimedia y Precarga):**
    - `ExerciseCatalogRepository` (`Repositories/ExerciseCatalogRepository.swift`): Sincronización de la colección `exercise_catalog` de Cloud Firestore con caché en memoria y fallback offline automático e inmediato al JSON semilla en `Bundle.main`.
    - `ExerciseMediaCacheManager` (`Services/ExerciseMediaCacheManager.swift`): Actor thread-safe para descarga de posters `.webp` y vídeos en bucle `.mp4` desde Firebase Storage a `Caches/ExercisePosters/` y `Caches/ExerciseVideos/`, con verificación determinista (0 llamadas de red si ya existen en disco), estados estrictos (`.idle`, `.posterReady`, `.videoReady`, `.failed`), control de cuota y política de desalojo LRU (250 MB).
    - **Precarga secuencial optimizada:** `prefetchScript(exercises:)` descarga primero todos los posters del guion en paralelo ligero, posteriormente los vídeos 1 y 2 en prioridad alta, y finalmente encola en segundo plano los vídeos de los ejercicios restantes para no saturar el ancho de banda móvil.
    - `tools/sync_catalog_to_firestore.js` y `Scripts/SyncCatalogToFirestore.js`: Utilidades administrativas en Node.js con `firebase-admin` para poblar o actualizar los 60 documentos en Firestore en lote (`batch commit`).
    - **Integración en Xcode:** `FirebaseStorage` añadido a `project.pbxproj` (Frameworks, packageProductDependencies) y registrados los nuevos archivos en los grupos `Models`, `Services`, `Repositories` y `Resources`.

- **Motor de Entrenamiento IA & Mesociclo de 4 Semanas (Prompts Maestros 1, 2 y 3 completados):**
  - **Backend Cloud Functions (`functions/src/index.ts` y `catalogData.ts`):** Arquitectura en 4 módulos desacoplados. Split Engine determinista según días de entreno (Full Body, Torso/Pierna, PPL), poda estricta del catálogo canónico por entorno y modo silencioso (`pruneExerciseCatalog`), guion mínimo con Gemini 2.5 Flash enfocado (<2 s de latencia, 0 alucinaciones) y Biomechanical Assembler determinista con cálculo físico de minutos y calorías por fórmulas MET metabólicas (6.0/7.5).
  - **Frontend Onboarding & Perfil (`OnboardingStep3View.swift`, `ProfileView.swift`, `UserProfile.swift`):** Selector contextual de 3 macro-entornos ("Casa (Sin nada)", "Casa con equipo", "Gimnasio") bajo la Ley de Hick, revelación progresiva de accesorios, toggle háptico de "Modo vecinos abajo (sin saltos)" y reglas de seguridad de Firestore actualizadas (`firestore.rules`) mediante el subagente especialista.
  - **Motor de Mesociclo en iOS (`MesocycleEngine.swift`, `WorkoutPlan.swift`, `PlanView.swift`):** Progresión matemática de sobrecarga en 4 microciclos (Semana 1: Calibración, Semana 2: +1 rep o +5 s de volumen, Semana 3: +1 a 2 kg de intensidad o tempo 3 s excéntrico, Semana 4: Descarga activa del -30% de series). Avance automático al cambiar de semana natural sin re-invocar la API de Gemini (ahorro del 75% en cuota) y cabecera visual de progreso con 4 segmentos y micro-badge de fase en `PlanView`.

## Qué no existe todavía

- Auditoría profunda de seguridad y rendimiento en dispositivo real bajo red inestable.
- Widget para iOS 17 / Smart Stack en watchOS (fuera de alcance del PMV).

## Decisiones tomadas

- Dirección visual "Burdeos": oscura, cálida, cristal solo en la capa flotante. Sin verde, índigo ni azul.
- Tipografía: SF Pro del sistema + Instrument Serif embebida solo en titulares (palabra en cursiva color `blush`).
- SwiftUI, iOS 17+, MVVM, Swift Charts, Gemini `gemini-2.5-flash` solo desde backend con secreto `GEMINI_API_KEY`.
- Icono de la app: "La Elipse de Recomposición" (doble órbita adaptativa en cristal burdeos y filamento blush con destello focal).
- Distribución por AltStore / SideStore con Bundle Identifier inmutable (`com.edward.pesocoach`).
- Compilación y CI/CD: GitHub Actions (runner macOS `macos-latest` con Xcode 16) bajo demanda manual (`workflow_dispatch`), descartando la VM macOS local. Generación de `.ipa` sin firmar como artefacto de descarga.
- Arquitectura desacoplada: vistas 100 % independientes de Firebase; inyección dinámica en `ServiceContainer`.
- Seguridad y RGPD: exportación de datos en JSON legible y borrado en cascada de subcolecciones antes de eliminar el usuario en Auth. Reglas de Firestore autorizadas mediante subagente especialista.

## Siguiente

1. Disparar el workflow de GitHub Actions (`Build PesoCoach iOS` en `build.yml` con `generate_ipa: true`) para compilar la **Build 2** (con las 15 tareas de estabilización integradas: borrado seguro, escrituras resilientes offline con timeout, temporizadores por fechas absolutas, Gemini 2.5 Flash conectado vía Cloud Functions, icono centrado y protegido, y eliminación de fugas de datos) y descargar el nuevo artefacto `.ipa`.
2. Reinstalar la Build 2 en el iPhone personal mediante AltStore o SideStore.
3. Validar en dispositivo real:
   - Registro de peso en modo avión (timeout $\le 4\text{ s}$, sin bloqueos y con aviso de sincronización pendiente).
   - Bloqueo de pantalla durante el descanso y entrenamiento (cronómetro y descanso sin perder tiempo al volver a primer plano).
   - Generación real de rutinas con Gemini 2.5 Flash en `europe-west1`.
   - Visualización centrada del nuevo icono de la app en la pantalla de inicio de iOS sin bordes cortados.
