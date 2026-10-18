# Pendientes - PesoCoach iOS

## Bloqueos y comprobaciones antes de programar

- [x] **Sign in with Apple y la cuenta de desarrollador:** Resuelto (ver `docs/decisiones.md` DEC-004). Las cuentas gratuitas de Apple ID (usadas por AltStore/SideStore) no admiten la capability `com.apple.developer.applesignin`. El PMV opera exclusivamente con Correo y Contraseña en `FirebaseAuthService`.
- [x] **Cloud Functions en Firebase y Gemini:** Resuelto (ver `docs/decisiones.md` DEC-005). Las Cloud Functions de 2ª generación y llamadas salientes a la API de Gemini exigen el plan Blaze (pago por uso, con capa gratuita de 2M llamadas/mes). El backend en `functions/` está compilado con TypeScript y el secreto `GEMINI_API_KEY` configurado con Secret Manager.
- [x] **Acceso de Antigravity al diseño.** Frames 1-12 (PNG) y 13-17 (JPG) disponibles en `docs/design/`.
- [x] **Fuentes.** Descargadas Instrument Serif (Regular e Italic, licencia OFL) en `PesoCoach/Resources/Fonts/` y registradas en `Info.plist`.
- [x] **Bundle Identifier.** Fijado `com.edward.pesocoach` en el proyecto Xcode.
- [ ] **GitHub Actions (runner macOS):** Ejecutar solo bajo demanda (`workflow_dispatch`) o en hitos clave para no consumir la cuota de minutos de macOS en repo privado. Genera `.ipa` sin firmar para AltStore/SideStore.

## Diseño pendiente

- [x] Diseños de las pantallas 13 (resumen de sesión), 14 (Hoy en día de descanso), 15 (error al crear el plan), 16 (dejar la sesión) y 17 (eliminar cuenta) disponibles en `docs/design/`.
- [ ] Estados vacíos (Progreso sin datos, sin sesiones).
- [ ] Recuperación de contraseña.
- [ ] Permisos y notificaciones.
- [ ] Modo claro (fuera del PMV).

## Decisiones de producto abiertas

- [ ] Control de edición de kilos y reps en `SetRow` (teclado numérico, rueda o ± ).
- [ ] Háptico y sonido al terminar el descanso.
- [ ] Línea de tendencia en la gráfica de peso (propuesta, sin diseñar).
- [ ] Qué pasa si se cierra la app a mitad de una sesión (hoy solo está diseñado terminar o descartar).
- [ ] Criterio del plazo que muestra el consejo del onboarding paso 2 ("0,5 kg por semana") y qué hacer con metas poco realistas. Revisarlo antes de lanzar.
