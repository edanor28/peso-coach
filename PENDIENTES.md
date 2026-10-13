# Pendientes - PesoCoach iOS

## Bloqueos y comprobaciones antes de programar

- [ ] **Sign in with Apple y la cuenta de desarrollador.** La app se instala con AltStore / SideStore, normalmente con un Apple ID gratuito. Comprobar si esa cuenta permite la capability "Sign in with Apple" y su uso con Firebase Auth. Si no, el MVP arranca solo con correo y contraseña y el botón de Apple (pantalla 9) se deja fuera de la primera versión.
- [ ] **Cloud Functions en Firebase.** El endpoint que llama a Gemini necesita backend. Comprobar qué plan de Firebase exige para desplegar funciones. Es el único sitio donde puede vivir la API Key de Gemini (regla de `GEMINI.md`).
- [x] **Acceso de Antigravity al diseño.** Frames 1-12 exportados a PNG en `docs/design/`.
- [x] **Fuentes.** Descargadas Instrument Serif (Regular e Italic, licencia OFL) en `PesoCoach/Resources/Fonts/` y registradas en `Info.plist`.
- [x] **Bundle Identifier.** Fijado `com.edward.pesocoach` en el proyecto Xcode.
- [ ] **GitHub Actions (runner macOS):** Ejecutar solo bajo demanda (`workflow_dispatch`) o en hitos clave para no consumir la cuota de minutos de macOS en repo privado. Genera `.ipa` sin firmar para AltStore/SideStore.

## Diseño pendiente

- [ ] Pasar a Figma las pantallas 13 (resumen de sesión), 14 (Hoy en día de descanso), 15 (error al crear el plan), 16 (dejar la sesión) y 17 (eliminar cuenta). Están especificadas en `guia-diseño.md` §4.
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
