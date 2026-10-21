# Pendientes - PesoCoach iOS

## Bloqueos y comprobaciones antes de programar

- [x] **Sign in with Apple y la cuenta de desarrollador:** Resuelto (ver `docs/decisiones.md` DEC-004). Las cuentas gratuitas de Apple ID (usadas por AltStore/SideStore) no admiten la capability `com.apple.developer.applesignin`. El PMV opera exclusivamente con Correo y Contraseña en `FirebaseAuthService`.
- [x] **Cloud Functions en Firebase y Gemini:** Resuelto (ver `docs/decisiones.md` DEC-005). Las Cloud Functions de 2ª generación y llamadas salientes a la API de Gemini exigen el plan Blaze (pago por uso, con capa gratuita de 2M llamadas/mes). El backend en `functions/` está compilado con TypeScript y el secreto `GEMINI_API_KEY` configurado con Secret Manager.
- [x] **Acceso de Antigravity al diseño.** Frames 1-12 (PNG) y 13-17 (JPG) disponibles en `docs/design/`.
- [x] **Fuentes.** Descargadas Instrument Serif (Regular e Italic, licencia OFL) en `PesoCoach/Resources/Fonts/` y registradas en `Info.plist`.
- [x] **Bundle Identifier.** Fijado `com.edward.pesocoach` en el proyecto Xcode.
- [x] **GitHub Actions (runner macOS):** Resuelto. Workflow `.github/workflows/build.yml` configurado con `runs-on: macos-latest` y trigger manual `workflow_dispatch`. Primera compilación en Xcode 16 completada, `.ipa` generado como artefacto e instalado exitosamente en el iPhone físico vía AltStore. Las siguientes compilaciones (Build 2+) se ejecutan bajo demanda para optimizar la cuota de minutos.

## Diseño pendiente

- [x] Diseños de las pantallas 13 (resumen de sesión), 14 (Hoy en día de descanso), 15 (error al crear el plan), 16 (dejar la sesión) y 17 (eliminar cuenta) disponibles en `docs/design/`.
- [x] Estados vacíos (Progreso sin datos, sin sesiones con tarjeta `chart.xyaxis.line` y `scalemass`).
- [x] Recuperación de contraseña (`sendPasswordReset` en AuthService y modal sheet en `AuthView`).
- [x] Permisos y notificaciones (`NotificationService` con `UNUserNotificationCenter` para aviso de fin de descanso y recordatorio diario).
- [ ] Modo claro (fuera del PMV / investigado).

## Decisiones de producto y funciones

- [x] **Háptico y aviso al terminar el descanso:** Resuelto con `.sensoryFeedback` y notificación local en `RestView`.
- [x] **Interrupción y cierre de la app en sesión:** Resuelto con persistencia de `WorkoutSessionState` y diálogo interactivo de recuperación/descarte al reabrir en `ContentView`.
- [x] **Coach de Técnica y Metrónomo de Ritmo:** Implementada hoja técnica `ExerciseGuideSheet` y metrónomo háptico `TempoMetronome` (tempo 3-1-1 con `UIImpactFeedbackGenerator`).
- [x] **Sobrecarga Progresiva Adaptativa:** Implementado `AdaptiveProgressionEngine` con cálculo de incrementos según RPE/RIR (*Fácil*, *Justo*, *Duro*) y actualización reactiva en `SessionSummaryView` y Firestore.
- [x] **Icono oficial de la app:** Elegida e integrada la Propuesta 5 ("La Elipse de Recomposición") en 1024×1024 px en `Assets.xcassets`.
- [x] **Chat de voz en tiempo real y suscripciones/pagos in-app:** Descartados permanentemente (DEC-007; app de uso personal exclusivo vía AltStore / SideStore).
- [x] **Control de edición directa de kilos y reps en `SetRow`:** Resuelto con `QuickSetEditSheet.swift`, permitiendo ajustar kilos ($\pm 1$, $\pm 2,5$, $\pm 0,5\text{ kg}$) y reps ($\pm 1$, $\pm 5$) al tocar las píldoras durante el entrenamiento, con sincronización reactiva en `WorkoutSessionState`.
- [x] **Línea de tendencia en la gráfica de peso:** Resuelta en `WeightChart.swift` con media móvil exponencial (EMA) discontinua en `Palette.blush` y micro-chip táctil `[Tendencia]` en `ProgressView.swift`.
- [x] **Criterio del plazo y metas de salud en Onboarding Paso 2:** Resuelto en `OnboardingStep2View.swift` con distinción fisiológica de 3 vías (pérdida a $0,5\text{ kg/sem}$, ganancia muscular a $0,25\text{ kg/sem}$, recomposición corporal a peso neutro) y aviso de atención médica si el IMC objetivo $< 18,5$ (OMS).

- Nota (Tarea 6): Al pulsar "Volver más tarde" en `PlanGenerationErrorView`, la app navega a la app principal sin un plan guardado en Firestore y `HoyView` cae al plan mock local.
- Nota (Tarea 10 / DEC-011): El reseteo semanal de estados `.done` se evalúa dinámicamente en cliente al inicio de semana natural (lunes) mediante `Calendar.current` (`resetCompletedDaysIfNewWeek()`); no se persiste un campo `weekStartDate` en Firestore para preservar el esquema estricto validado en `isValidWorkoutPlan`.
