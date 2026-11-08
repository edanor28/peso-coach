# Goldfish Annotated Review Report

**Target:** Proyecto PesoCoach iOS (`ESTADO.md`, `ROADMAP.md`, `CONVENCIONES.md`, `firestore.rules`, `PesoCoach/`, `functions/`)
**Status:** Resolved (Round 1 - All 16 findings remediated and verified)
**Reviewers:**
- `egm-codebase-details` (Codebase Details Goldfish)
- `egm-design` (Design Critic Goldfish)
- `egm-implementation-readiness` (Implementation Readiness Goldfish)

---

## Prioritized Findings & AI Suggestions

### [CBD-1-01 / DC-1-02] Bloque `catch` corrupto, error de compilación y código muerto en `FirestorePlanService` [`egm-codebase-details` / `egm-design`] - Severity: 🔴 Blocker
* **Affected Scope:** [FirestorePlanService.swift:150-198](file:///c:/Users/Edu/projects/Projects/peso-coach/PesoCoach/Services/FirestorePlanService.swift#L150-L198)
* **Discrepancy Description:** `FirestorePlanService.swift` tiene un bloque `catch` sintácticamente deformado (`catch let appError as AppError { } catch { ... throw appError }`) donde `appError` está fuera de ámbito en el segundo catch. En la línea 157, `throw appError` aborta la ejecución antes de alcanzar el generador adaptativo local (`WorkoutPlan.generateCustomPlan`), convirtiendo la resiliencia offline prometida en [ESTADO.md:14](file:///c:/Users/Edu/projects/Projects/peso-coach/ESTADO.md#L14) en código muerto inalcanzable. Además, `savePlanToFirestore` no tiene `throws` en su firma pero ejecuta `throw AppError.from(error)`.
* **Rationale:** Impide la conmutación resiliente offline e infringe la seguridad de tipos del compilador Swift.
* ***AI Suggestion:*** PROPOSE FIX
* ***Justification:*** Corregir el flujo de control para que cualquier error de Cloud Functions active limpiamente la generación adaptativa local `WorkoutPlan.generateCustomPlan(for: profile, variant: 0)` y guardar el plan generado sin lanzar excepciones no controladas.
* ***Proposed Edit:***
  * Location: `PesoCoach/Services/FirestorePlanService.swift`
  * Change: Reemplazar el bloque `catch` corrupto en `regeneratePlan` por un catch estructurado que capture `error`, active `WorkoutPlan.generateCustomPlan(for: profile, variant: 0)` de inmediato y ajuste `savePlanToFirestore` para manejar errores internos con `try await` defensivo.

---

### [CBD-1-03 / DC-1-01] Acceso a `exercise_catalog` bloqueado al 100% por `firestore.rules` [`egm-codebase-details` / `egm-design`] - Severity: 🔴 Blocker
* **Affected Scope:** [firestore.rules:205-207](file:///c:/Users/Edu/projects/Projects/peso-coach/firestore.rules#L205-L207) frente a [ExerciseCatalogRepository.swift:84](file:///c:/Users/Edu/projects/Projects/peso-coach/PesoCoach/Repositories/ExerciseCatalogRepository.swift#L84)
* **Discrepancy Description:** `firestore.rules` aplica `match /{document=**} { allow read, write: if false; }` y solo tiene reglas para `/users/{userId}`. No existe regla para `/exercise_catalog/{exerciseId}`. Toda petición de lectura `db.collection("exercise_catalog").getDocuments()` es rechazada con `PERMISSION_DENIED` (código 7), forzando error en cada inicio de app y degradando al JSON local.
* **Rationale:** Falla estructural en la seguridad de Firestore que rompe la sincronización del catálogo en producción.
* ***AI Suggestion:*** PROPOSE FIX
* ***Justification:*** Añadir la regla de lectura pública/autenticada y escritura denegada (solo Admin SDK) en `firestore.rules`. Conforme a las reglas del proyecto, esta edición debe ser delegada al subagente especialista `firestore-rules-author`.
* ***Proposed Edit:***
  * Location: `firestore.rules`
  * Change:
    ```javascript
    // Canonical Exercise Catalog (Read-only for authenticated users, writes restricted to Admin SDK)
    match /exercise_catalog/{exerciseId} {
      allow read: if isAuthenticated();
      allow write: if false;
    }
    ```

---

### [DC-1-03] Actualizaciones de planes en Firestore bloqueadas por regla de inmutabilidad de `createdAt` [`egm-design`] - Severity: 🔴 Blocker
* **Affected Scope:** [firestore.rules:243](file:///c:/Users/Edu/projects/Projects/peso-coach/firestore.rules#L243) frente a [WorkoutPlan.swift:80](file:///c:/Users/Edu/projects/Projects/peso-coach/PesoCoach/Models/WorkoutPlan.swift#L80) y [FirestoreWorkoutSessionService.swift:521](file:///c:/Users/Edu/projects/Projects/peso-coach/PesoCoach/Services/FirestoreWorkoutSessionService.swift#L521)
* **Discrepancy Description:** `firestore.rules` exige que `createdAt` sea inmutable en `users/{userId}/plans/{planId}`. Al actualizar el plan tras finalizar una sesión o al cambiar de semana, el formato ISO de fecha difiere entre Node.js y Swift, o `WorkoutPlan.resetCompletedDaysIfNewWeek` muta `self.createdAt = now`. Firestore rechaza la escritura con `permission-denied`, provocando que los días completados `.done` no persistan en la nube.
* **Rationale:** Causa raíz de la desincronización del estado del plan semanal entre sesiones.
* ***AI Suggestion:*** PROPOSE FIX
* ***Justification:*** En `WorkoutPlan.swift`, eliminar la mutación de `createdAt` en `resetCompletedDaysIfNewWeek`. En `firestore.rules`, delegar a `firestore-rules-author` para que la inmutabilidad aplique estrictamente a `id`, permitiendo actualizar días y metadatos sin fallos de paridad de milisegundos en strings de fecha.
* ***Proposed Edit:***
  * Location: `PesoCoach/Models/WorkoutPlan.swift` y `firestore.rules`
  * Change: Quitar la reasignación de `createdAt` en `resetCompletedDaysIfNewWeek()` y ajustar la validación en `firestore.rules`.

---

### [CBD-1-02] Discrepancia en el contrato de tipo de `latestWeight` (`Double` vs `Double?`) [`egm-codebase-details`] - Severity: 🔴 Blocker
* **Affected Scope:** [ESTADO.md:159](file:///c:/Users/Edu/projects/Projects/peso-coach/ESTADO.md#L159) frente a [WeightServiceProtocol.swift:9](file:///c:/Users/Edu/projects/Projects/peso-coach/PesoCoach/Services/WeightServiceProtocol.swift#L9) y [FirestoreService.swift:16](file:///c:/Users/Edu/projects/Projects/peso-coach/PesoCoach/Services/FirestoreService.swift#L16)
* **Discrepancy Description:** [ESTADO.md](file:///c:/Users/Edu/projects/Projects/peso-coach/ESTADO.md#L159) asegura que `latestWeight` está tipado como `Double?` en los servicios y protocolos para admitir empty states sin números ficticios. Sin embargo, en el código Swift real `latestWeight` está declarado como `Double` con fallback implícito a `0.0`.
* **Rationale:** Contradicción directa entre documentación y código.
* ***AI Suggestion:*** PROPOSE FIX
* ***Justification:*** Regla 5 de `GEMINI.md`: "Si el código contradice un .md, corrige el .md." O alternativamente, migrar `latestWeight` a `Double?` en `WeightServiceProtocol` y servicios para que los empty states sean genuinamente semánticos.
* ***Proposed Edit:***
  * Location: `WeightServiceProtocol.swift`, `FirestoreService.swift`, `MockWeightService` y `ESTADO.md`
  * Change: Tipar `latestWeight` como `Double?` retornando `nil` cuando `entries.isEmpty`, y actualizar `ESTADO.md`.

---

### [IR-01] Ajuste visual del cristal y manchas sin acotar ni cuantificar [`egm-implementation-readiness`] - Severity: 🔴 Blocker
* **Affected Scope:** [ROADMAP.md:62](file:///c:/Users/Edu/projects/Projects/peso-coach/ROADMAP.md#L62), [AmbientBackground.swift](file:///c:/Users/Edu/projects/Projects/peso-coach/PesoCoach/Theme/AmbientBackground.swift), [GlassModifiers.swift](file:///c:/Users/Edu/projects/Projects/peso-coach/PesoCoach/Theme/GlassModifiers.swift)
* **Discrepancy Description:** La tarea `"- [ ] Verificar el cristal en el dispositivo real contra el Figma y ajustar blur y opacidades de las manchas"` no especifica valores numéricos objetivo ni rango de tolerancia, dejando decisiones estéticas al implementador en violación de la regla Zero-Decision.
* **Rationale:** Tarea ambigua que impide cerrar el Hito 4 de forma determinista.
* ***AI Suggestion:*** PROPOSE FIX
* ***Justification:*** Especificar checklist cuantitativo: comprobación visual contra `docs/design/*.jpg` con tolerancia máxima de $\pm 5\%$, radios de desenfoque entre 110 pt y 125 pt, y opacidades acotadas a `Palette.burgundy` (0.90) y `Palette.red` (0.28).
* ***Proposed Edit:***
  * Location: `ROADMAP.md`
  * Change: Reemplazar la línea 62 con el protocolo de verificación cuantitativa y los archivos objetivo.

---

### [IR-02] Ausencia de umbrales cuantitativos y herramientas para pruebas de rendimiento [`egm-implementation-readiness`] - Severity: 🔴 Blocker
* **Affected Scope:** [ROADMAP.md:63](file:///c:/Users/Edu/projects/Projects/peso-coach/ROADMAP.md#L63)
* **Discrepancy Description:** La tarea `"- [ ] Pruebas finales de estabilidad y rendimiento en el dispositivo físico (coste del blur del fondo y de los materiales)"` carece de herramienta de profiling (Xcode Instruments Core Animation/SwiftUI), métricas umbral (FPS $\ge 60$, scroll hitch rate $< 5\text{ ms/s}$, memoria peak $< 150\text{ MB}$) y plan de mitigación en caso de degradación.
* **Rationale:** Tarea no accionable según el estándar `implementation-readiness-standard.md`.
* ***AI Suggestion:*** PROPOSE FIX
* ***Justification:*** Detallar la suite de validación en Xcode Instruments con criterios de aceptación explícitos y acción de contingencia (`showThirdSpot = false` en `AmbientBackground`).
* ***Proposed Edit:***
  * Location: `ROADMAP.md`
  * Change: Reemplazar la línea 63 con la especificación de rendimiento instrumentado.

---

### [DC-1-04] Sobrecoste de cuota y drenaje de batería: 270 escrituras a Firestore por sesión interactiva [`egm-design`] - Severity: 🟡 Major
* **Affected Scope:** [FirestoreWorkoutSessionService.swift:640-652](file:///c:/Users/Edu/projects/Projects/peso-coach/PesoCoach/Services/FirestoreWorkoutSessionService.swift#L640-L652)
* **Discrepancy Description:** El temporizador de entrenamiento ejecuta `persistActiveSession()` cada 10 segundos hacia Cloud Firestore (`users/{uid}/activeSession/current`). En una sesión de 45 minutos se generan 270 escrituras remotas innecesarias por usuario, agotando la cuota Spark diaria de Firestore y manteniendo el módem de radio celular (LTE/5G) activo continuamente.
* **Rationale:** Ineficiencia severa de red y batería en dispositivo móvil; `UserDefaults` y `Date().timeIntervalSince(startDate)` resuelven la interrupción sin llamadas remotas constantes.
* ***AI Suggestion:*** PROPOSE FIX
* ***Justification:*** Mantener el guardado de cada 10 s estrictamente local en `UserDefaults`. Sincronizar en Firestore únicamente al pausar, terminar sesión o en cambio de estado a segundo plano (`scenePhase == .background`).
* ***Proposed Edit:***
  * Location: `PesoCoach/Services/FirestoreWorkoutSessionService.swift`
  * Change: Modificar `timerTick()` para sincronizar Firestore solo en eventos clave y guardar el tick en `UserDefaults`.

---

### [CBD-1-04] Uso de color del sistema `.white` fuera de `Palette` [`egm-codebase-details`] - Severity: 🟡 Major
* **Affected Scope:** [SetRow.swift:114](file:///c:/Users/Edu/projects/Projects/peso-coach/PesoCoach/Views/Components/SetRow.swift#L114), [ExerciseRow.swift:65](file:///c:/Users/Edu/projects/Projects/peso-coach/PesoCoach/Views/Components/ExerciseRow.swift#L65), [OnboardingStep1View.swift:111](file:///c:/Users/Edu/projects/Projects/peso-coach/PesoCoach/Views/Onboarding/OnboardingStep1View.swift#L111)
* **Discrepancy Description:** Se utiliza `.foregroundStyle(.white)` en 3 vistas de SwiftUI, violando la regla estricta de `GEMINI.md` §3 ("No usar colores del sistema `.white`, `.black`... Todo sale de `Theme/Palette`").
* **Rationale:** Infracción directa de convención de diseño.
* ***AI Suggestion:*** PROPOSE FIX
* ***Justification:*** Sustituir `.white` por `Palette.paper` en los 3 archivos.
* ***Proposed Edit:***
  * Location: `SetRow.swift`, `ExerciseRow.swift`, `OnboardingStep1View.swift`
  * Change: `.foregroundStyle(Palette.paper)`

---

### [CBD-1-05] Muestrario de paleta obsoleto en `ThemePreview` [`egm-codebase-details`] - Severity: 🟡 Major
* **Affected Scope:** [ThemePreview.swift:106-117](file:///c:/Users/Edu/projects/Projects/peso-coach/PesoCoach/Views/ThemePreview.swift#L106-L117)
* **Discrepancy Description:** La sección `paletteSection` muestra valores hexadecimales antiguos de la paleta previa a KINETIQ (`#191211`, `#241A19`, etc.) y no incluye `champagne` ni `gold`.
* **Rationale:** Muestrario desincronizado con la paleta real de `Palette.swift`.
* ***AI Suggestion:*** PROPOSE FIX
* ***Justification:*** Actualizar los swatches y etiquetas en `ThemePreview.swift` con los tokens y hexes oficiales de `Palette.swift`.
* ***Proposed Edit:***
  * Location: `PesoCoach/Views/ThemePreview.swift`
  * Change: Actualizar `ColorSwatch` para reflejar `ink`, `matte`, `surfaceElevated`, `burgundy`, `red`, `redHi`, `champagne`, `gold`, `paper`, `textSecondary`.

---

### [DC-1-05 / CBD-1-06] Subsistemas de Catálogo y Caché Multimedia desvinculados de la app [`egm-design` / `egm-codebase-details`] - Severity: 🟡 Major
* **Affected Scope:** [ServiceContainer.swift](file:///c:/Users/Edu/projects/Projects/peso-coach/PesoCoach/Services/ServiceContainer.swift), [Exercise.swift](file:///c:/Users/Edu/projects/Projects/peso-coach/PesoCoach/Models/Exercise.swift)
* **Discrepancy Description:** `ExerciseCatalogRepository` y `ExerciseMediaCacheManager` están implementados pero no están expuestos en `ServiceContainer` ni enlazados con las vistas de entrenamiento.
* **Rationale:** Arquitectura huérfana descrita como activa en la documentación pero no consumida por la UI.
* ***AI Suggestion:*** PROPOSE FIX
* ***Justification:*** Registrar ambos servicios en `ServiceContainer` y actualizar `ESTADO.md` clarificando su estado de integración.
* ***Proposed Edit:***
  * Location: `PesoCoach/Services/ServiceContainer.swift` y `ESTADO.md`
  * Change: Inyectar `catalog` y `mediaCache` en `ServiceContainer`.

---

### [IR-03] Contradicción de alcance con "Modo claro" en `ROADMAP.md` [`egm-implementation-readiness`] - Severity: 🟡 Major
* **Affected Scope:** [ROADMAP.md:70](file:///c:/Users/Edu/projects/Projects/peso-coach/ROADMAP.md#L70)
* **Discrepancy Description:** `Modo claro (fuera del PMV / investigado)` aparece listado bajo `## Diseño pendiente (bloquea las tareas marcadas arriba)`, cuando el PMV es estrictamente modo oscuro. Bloquea formalmente el cierre del Hito 4.
* **Rationale:** Falsa dependencia bloqueante que contradice `guia-diseño.md` y `GEMINI.md`.
* ***AI Suggestion:*** PROPOSE FIX
* ***Justification:*** Mover "Modo claro" a una sección explícita de `## Alcance futuro (v2 / Post-PMV)`.
* ***Proposed Edit:***
  * Location: `ROADMAP.md`
  * Change: Reubicar el ítem fuera de la sección de diseño bloqueante.

---

### [DC-1-07] Suspensión del temporizador en segundo plano sin notificación de descanso [`egm-design`] - Severity: 🟡 Major
* **Affected Scope:** [FirestoreWorkoutSessionService.swift:657](file:///c:/Users/Edu/projects/Projects/peso-coach/PesoCoach/Services/FirestoreWorkoutSessionService.swift#L657), [NotificationService.swift:62-85](file:///c:/Users/Edu/projects/Projects/peso-coach/PesoCoach/Services/NotificationService.swift#L62-L85)
* **Discrepancy Description:** Al completar una serie e iniciar el descanso, nunca se invoca `scheduleRestTimerNotification`. Si el usuario bloquea el móvil, no recibe aviso sonoro ni háptico al terminar el descanso.
* **Rationale:** Rotura de la experiencia de entrenamiento con la app en segundo plano.
* ***AI Suggestion:*** PROPOSE FIX
* ***Justification:*** Enlazar `NotificationServiceProtocol` en `FirestoreWorkoutSessionService` para programar la alerta local en `completeCurrentSet` y cancelarla en `skipRest` y `endSession`.
* ***Proposed Edit:***
  * Location: `PesoCoach/Services/FirestoreWorkoutSessionService.swift`
  * Change: Invocar `scheduleRestTimerNotification` en el inicio del descanso.

---

### [DC-1-06] Falta de fallback en Cloud Functions ante errores de Gemini API [`egm-design`] - Severity: 🟡 Major
* **Affected Scope:** [functions/src/index.ts:542-590](file:///c:/Users/Edu/projects/Projects/peso-coach/functions/src/index.ts#L542-L590)
* **Discrepancy Description:** Si Gemini 2.5 Flash arroja HTTP 429 (cuota) o 503, la Cloud Function lanza un error 500 `HttpsError("internal")` sin ensamblar un plan determinista con los candidatos ya filtrados.
* **Rationale:** Fragilidad ante fluctuaciones de la API de IA.
* ***AI Suggestion:*** PROPOSE FIX
* ***Justification:*** Añadir fallback de ensamblaje algorítmico en Node.js si la llamada al LLM falla.
* ***Proposed Edit:***
  * Location: `functions/src/index.ts`
  * Change: Envolver `generateContent` en try-catch y ensamblar con los candidatos preferentes de `prunedGrouped`.

---

### [IR-04 / IR-05] Falta de guiones de prueba estructurados en `ESTADO.md` [`egm-implementation-readiness`] - Severity: 🟡 Major
* **Affected Scope:** [ESTADO.md:186, 204-208](file:///c:/Users/Edu/projects/Projects/peso-coach/ESTADO.md#L186)
* **Discrepancy Description:** Las pruebas de red inestable, guardado de peso offline y retención de timers no especifican condiciones previas, acciones del usuario, pantalla objetivo ni aserciones esperadas.
* **Rationale:** Incumple el estándar de preparación para pruebas reproducibles.
* ***AI Suggestion:*** PROPOSE FIX
* ***Justification:*** Reestructurar la sección `Siguiente` en `ESTADO.md` con guiones de prueba paso a paso (Precondición, Acción, Pantalla/Archivo, Aserción).
* ***Proposed Edit:***
  * Location: `ESTADO.md`
  * Change: Ampliar líneas 204-208 con formato estructurado de casos de prueba.

---

### [CBD-1-07] Discrepancia en el color de la línea de tendencia de `WeightChart` [`egm-codebase-details`] - Severity: 🟢 Nit
* **Affected Scope:** [WeightChart.swift:191](file:///c:/Users/Edu/projects/Projects/peso-coach/PesoCoach/Views/Components/WeightChart.swift#L191) frente a [ESTADO.md:142](file:///c:/Users/Edu/projects/Projects/peso-coach/ESTADO.md#L142)
* **Discrepancy Description:** `WeightChart.swift` usa `Palette.champagne.opacity(0.85)` para la línea EMA, mientras que `ESTADO.md` indica `Palette.blush.opacity(0.80)`.
* **Rationale:** Inconsistencia menor de documentación.
* ***AI Suggestion:*** PROPOSE FIX
* ***Justification:*** Actualizar `ESTADO.md` para reflejar el color real `champagne` que coincide con el acento de telemetría KINETIQ.
* ***Proposed Edit:***
  * Location: `ESTADO.md`
  * Change: Sustituir `Palette.blush` por `Palette.champagne` en la línea 142.

---

### [IR-06] Categorización de widget fuera de alcance en `ESTADO.md` [`egm-implementation-readiness`] - Severity: 🟢 Nit
* **Affected Scope:** [ESTADO.md:187](file:///c:/Users/Edu/projects/Projects/peso-coach/ESTADO.md#L187)
* **Discrepancy Description:** El widget de iOS 17 / watchOS está listado dentro de "Qué no existe todavía" en vez de una sección separada de exclusión.
* **Rationale:** Ambigüedad menor de alcance.
* ***AI Suggestion:*** PROPOSE FIX
* ***Justification:*** Mover a subsección explícita `### Fuera de alcance del PMV`.
* ***Proposed Edit:***
  * Location: `ESTADO.md`
  * Change: Crear la subsección `### Fuera de alcance del PMV` y reubicar la línea.
