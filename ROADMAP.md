# Hoja de Ruta - PesoCoach iOS

Nota: las vistas de los hitos 2 y 3 ya existen con datos de ejemplo desde el Hito 0. En esos hitos se conectan a datos reales y se completa la lógica.

Referencia visual: `guia-diseño.md` y el Figma que enlaza. Los números de pantalla (1-8) son los de los frames de Figma.

## Hito 0: Interfaz completa con datos de ejemplo (sin Firebase, sin red)

Toda la interfaz diseñada, funcionando con datos escritos a mano. No se compila en dispositivo ni se hace sideload en este hito.

- [x] Proyecto Xcode "PesoCoach" (SwiftUI, iOS 17) con Bundle Identifier `com.edward.pesocoach` y la estructura de `CONVENCIONES.md` §1. Sin Firebase.
- [x] `Theme`: `Palette`, `Typography`, `.glassCard()` / `.matteCard()`, estilos de botón y `AmbientBackground`, según `guia-diseño.md` §2. Fuentes Instrument Serif incluidas y registradas.
- [x] Vista `ThemePreview` con todos los tokens y componentes sobre el fondo ambiental.
- [x] Modelos (`UserProfile`, `WorkoutPlan`, `DailyWorkout`, `Exercise`, `WeightEntry`) y protocolos de repositorio/servicio, con implementaciones `Mock` que devuelven datos de ejemplo iguales a los de Figma. Las vistas solo hablan con los protocolos.
- [x] Pantallas con su navegación: Acceso (9), Onboarding (1, 10, 11), Creando tu plan (6, simulando la espera), tab bar con Hoy (2), Plan (3), Progreso (4) y Perfil (5), hoja Registrar peso (12), Sesión (7) y Descanso (8) con temporizador real.
- [x] Revisar cada pantalla contra su PNG de `docs/design/`.

## Hito 1: Conectar Firebase (tras la interfaz)

El proyecto de Firebase `peso-coach` ya existe, con Auth (correo y anónimo) y Firestore con reglas por usuario, en plan Spark.

- [x] Incorporar Firebase iOS SDK mediante SPM (solo FirebaseAuth y FirebaseFirestore, sin Analytics).
- [x] Añadir `GoogleService-Info.plist` al target.
- [x] Implementar `AuthService` y `FirestoreService` reales detrás de los protocolos del Hito 0 y cambiar la inyección de `Mock` a Firebase, sin tocar las vistas.
- [x] Guardado y lectura en tiempo real del peso en `users/{uid}` estructurado.

## Hito 2: Onboarding & Generación de Plan con IA (Días 4–7)

- [x] `AuthView` (pantalla 9): correo y contraseña, y Apple si la cuenta de desarrollador lo permite (ver `PENDIENTES.md`).
- [x] Modelos de datos: `UserProfile`, `WorkoutPlan`, `DailyWorkout`, `Exercise` (con campo de consejo del coach por ejercicio).
- [x] Onboarding interactivo en 3 pasos (edad, peso actual, peso objetivo, días semanales, experiencia, material). Diseñado: pasos 1, 2 y 3 (pantallas 1, 10 y 11).
- [x] Cloud Function o endpoint seguro con Google Gemini API (`gemini-2.5-flash`) y salida JSON estructurada (verificado en `functions/src/index.ts` y conectado en `FirestorePlanService.swift` mediante `FirebaseFunctions`).
- [x] `GeneratingPlanView` (pantalla 6): chips con los datos usados, semana en construcción, línea de estado y barra de avance. Transición a `MainTabView` al terminar. **Estado de error y reintento:** pantalla 15 (diseño en `docs/design/15-error-plan.jpg`).
- [x] Servicio de persistencia y renderizado de la rutina semanal en `PlanView` (pantalla 3), incluido "Rehacer la semana", que reabre la pantalla 6.

## Hito 3: Entrenamiento Diario ("Hoy"), Sesión & Swift Charts (Días 8–10)

- [x] `HoyView` (pantalla 2) con tarjeta hero, anillo de progreso y lista de ejercicios con check.
- [x] `SessionView` (pantalla 7): ejercicio actual, consejo del coach, series editables (kilos y reps), cronómetro y progreso por ejercicio.
- [x] `RestView` (pantalla 8): temporizador de descanso con anillo, ajuste ±15 s, siguiente serie y saltar.
- [x] Registro histórico de sesiones completadas en subcolección de Firestore.
- [x] Pantalla "Progreso" (pantalla 4) con `Swift Charts`: evolución del peso corporal con la línea, el área degradada y el punto final de la guía. Línea de tendencia opcional (propuesta, sin diseñar).
- [x] Hoja "Registrar peso" (pantalla 12).
- [x] **Pantallas de soporte diseñadas en `docs/design/`:** resumen de fin de sesión (13), confirmación al cerrar una sesión en curso (16) y día de descanso en "Hoy" (14).

## Hito 4: Hardening, RGPD y Optimización (Días 11–12)

- [x] Reglas de seguridad estrictas de Firestore (`firestore.rules`) por usuario autenticado.
- [x] Flujo de borrado completo de cuenta y datos asociados en Firestore (RGPD), desde `ProfileView` (pantalla 5). Diálogo de confirmación: pantalla 17 (`ConfirmDeleteAccountSheet.swift`, según `docs/design/17-confirmar-eliminar-cuenta.jpg`). Borrado seguro en cascada con comprobación previa de reautenticación (`lastSignInDate <= 300 s`) y freno estricto ante fallos parciales (Tarea 14).
- [x] Habilitar persistencia de caché offline en Firestore (`PersistentCacheSettings(sizeBytes: 100MB)`) con escrituras resilientes con timeout de 4 s (`FirestoreWrite.swift`, Tarea 14) para evitar bloqueos en modo avión.
- [x] Accesibilidad: Reducir transparencia (cristal a mate), Reducir movimiento, Dynamic Type en titulares serif (`relativeTo: .largeTitle` / `.title`), etiquetas de VoiceOver en anillos y gráfica.
- [x] Primera compilación en Xcode 16 vía GitHub Actions (runner macOS con trigger manual) y generación del .ipa sin firmar como artefacto.
- [x] Sideloading y firma con AltStore/SideStore en el iPhone físico desde el .ipa descargado de GitHub Actions.
- [x] **Icono oficial de la app:** "La Elipse de Recomposición" (1024×1024 px) en `Assets.xcassets/AppIcon.appiconset`.
- [x] **Coach de Técnica interactivo:** `ExerciseGuideSheet` con músculos diana, 3 pasos esenciales y errores comunes, integrado en `SessionView`.
- [x] **Metrónomo Háptico de Ritmo (Tempo 3-1-1):** `TempoMetronome` con cadencia sensorial física y modo isométrico con cuenta regresiva.
- [x] **Sobrecarga Progresiva Adaptativa:** `AdaptiveProgressionEngine` con cálculo de deltas por RPE/RIR (*Fácil*, *Justo*, *Duro*) y actualización reactiva en Firestore.
- [x] **Casos borde y estabilización:** Recuperación de contraseña (`AuthView`), estados vacíos (`ProgressView`), recuperación de sesión interrumpida (`WorkoutSessionState`), notificaciones locales (`NotificationService`), áreas táctiles $\ge 44\times 44\text{ pt}$ y `AppError` tipado.
- [x] **Ajuste rápido en vivo de series (`QuickSetEditSheet`):** edición de kilos y reps en tiempo real al tocar las píldoras en `SetRow` durante la sesión activa.
- [x] **Línea de tendencia de peso (EMA):** filtro dinámico en `WeightChart` y micro-chip `[Tendencia]` en `ProgressView` para aislar la retención de agua.
- [x] **Calibración fisiológica y seguridad en Onboarding:** diferenciación de ritmos para pérdida ($0,5\text{ kg/sem}$), ganancia ($0,25\text{ kg/sem}$) y recomposición, con alerta de seguridad OMS si el IMC objetivo $< 18,5$.
- [ ] Verificación visual del cristal y manchas en iPhone físico: inspección 1:1 contra mockups `docs/design/*.jpg` en `AmbientBackground.swift` y `GlassModifiers.swift` (tolerancia de variación visual ≤ 5%, radios de blur entre 110 y 125 pt, opacidades de manchas acotadas a `Palette.burgundy` al 0.90 y `Palette.red` al 0.28).
- [ ] Validación de estabilidad y rendimiento en iPhone físico con Xcode Instruments (Core Animation y SwiftUI): scroll hitch rate < 5 ms/s en `ProgressView` y `PlanView`, 60/120 FPS estables sin saltos durante los ticks de cronómetro en `RestView` y techo de memoria peak < 150 MB (acción de contingencia: `showThirdSpot = false` en `AmbientBackground`).

## Diseño pendiente (bloquea las tareas marcadas arriba)

- [x] `AuthView` (pantalla 9), onboarding pasos 2 y 3 (10, 11) y hoja "Registrar peso" (12): diseñadas en Figma.
- [x] Diseños de las pantallas 13 (resumen de sesión), 14 (día de descanso), 15 (error del plan), 16 (dejar la sesión) y 17 (eliminar cuenta) disponibles en `docs/design/`.
- [x] Estados vacíos, recuperación de contraseña y permisos/notificaciones locales.
## Alcance futuro (v2 / Post-PMV)

- [ ] Modo claro adaptativo (investigado; fuera del PMV según DEC-002 y `guia-diseño.md` §1).
- [ ] Widget para iOS 17 / Smart Stack en watchOS (fuera de alcance del PMV).

