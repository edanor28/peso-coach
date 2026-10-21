# Registro de decisiones técnicas - PesoCoach iOS

Registro de decisiones arquitectónicas y técnicas según `CONVENCIONES.md` y reglas del proyecto.

---

### DEC-001: Stack tecnológico y plataforma nativa
- **Qué:** App nativa iOS con Swift 5.10+ y SwiftUI (iOS 17+), Firebase (Auth, Firestore) y Google Gemini (`gemini-2.5-flash`) en Cloud Functions.
- **Alternativas descartadas:** React Native, Flutter, Next.js PWA.
- **Por qué:** Experiencia fluida con glassmorphism nativo (`.ultraThinMaterial`), animaciones fluidas a 120 Hz, integración con Swift Charts e instalación en dispositivo personal mediante AltStore / SideStore.

### DEC-002: Dirección visual "Burdeos"
- **Qué:** Fondo base `ink` (`#191211`) con manchas ambientales de burdeos y rojo, cristal (`.glassCard`) limitado a la capa flotante (máximo 1 tarjeta hero por pantalla) y superficies `matte` para listas. Tipografía SF Pro + Instrument Serif con palabra en cursiva `blush`.
- **Alternativas descartadas:** Paleta anterior azul noche / esmeralda (`gui-diseño.md`, obsoleta).
- **Por qué:** Estética cálida, diferenciada, con aspecto artesanal y legible.

### DEC-003: Compilación y generación de IPA mediante GitHub Actions
- **Qué:** Usar GitHub Actions con runner oficial de macOS (`macos-latest` con Xcode 16) con ejecución manual (`workflow_dispatch`) para compilar, pasar tests y generar el `.ipa` sin firmar como artefacto descargable.
- **Alternativas descartadas:** Máquina virtual macOS Sequoia local en Windows (VirtualBox/VMware/KVM).
- **Por qué:** Elimina la necesidad de configurar y mantener una VM pesada en Windows, evita dudas legales de licencia de macOS en hardware no-Apple y permite un entorno limpio con Xcode oficial. Se ejecuta bajo demanda para no agotar la cuota de minutos de macOS en repositorio privado.

### DEC-004: Autenticación por Correo/Contraseña en PMV y Exclusión de Sign in with Apple en Cuentas Gratuitas
- **Qué:** Establecer Correo y Contraseña como método garantizado y exclusivo en el PMV para instalaciones mediante AltStore / SideStore.
- **Alternativas descartadas:** Forzar "Sign in with Apple" en perfiles de aprovisionamiento gratuitos personales.
- **Por qué:** La capability `com.apple.developer.applesignin` es una capacidad restringida que Apple reserva a miembros suscritos del Apple Developer Program (99 $/año). En perfiles personales gratuitos (los usados por AltStore/SideStore con duración de 7 días), Apple deniega este entitlement en la generación del perfil de aprovisionamiento, provocando fallos de firma en Xcode/AltServer o errores de autorización `ASAuthorizationError` en ejecución.

### DEC-005: Despliegue de Cloud Functions en Plan Blaze y Gestión de Secretos con Secret Manager
- **Qué:** Despliegue de la Cloud Function de 2ª generación `generateWorkoutPlan` en región `europe-west1` con Node 20 y secreto `GEMINI_API_KEY` gestionado mediante Firebase Secret Manager (`firebase functions:secrets:set GEMINI_API_KEY`).
- **Alternativas descartadas:** Incrustar la API key en el bundle de la app iOS o usar el plan gratuito Spark (incompatible con Functions de 2ª generación y llamadas salientes a la API de Gemini).
- **Por qué:** Cumple la regla innegociable de seguridad de `GEMINI.md`. El plan Blaze es requisito de Google Cloud para Cloud Functions / Cloud Run y acceso a red externa, manteniendo coste cero durante el desarrollo al amparo de la cuota gratuita mensual (2M invocaciones/mes).

### DEC-006: Recuperación de Sesión Activa, Estados Vacíos y Notificaciones Locales
- **Qué:** Persistencia reactiva del estado de sesión en curso (`UserDefaults` y Firestore), empty states informativos en `ProgressView` para < 2 registros, soporte de reseteo de contraseña en `AuthView` y servicio desacoplado `NotificationService` con `UNUserNotificationCenter`.
- **Alternativas descartadas:** Dejar que las sesiones interrumpidas se pierdan silenciosamente o requieran llamadas a backend obligatorio en cada segundo; usar bibliotecas de terceros para notificaciones.
- **Por qué:** Permite recuperar el entrenamiento tras cierre accidental o suspensión de la app, mejora la experiencia del usuario nuevo sin registros con explicaciones motivacionales y ofrece recordatorios locales y alerta de fin de descanso en segundo plano sin dependencias externas.

### DEC-007: Exclusión Permanente de Chat de Voz en Streaming y Pagos/Suscripciones In-App
- **Qué:** Descartar definitivamente el chat de voz en tiempo real con WebSockets/WebRTC y las pasarelas de suscripción (StoreKit 2 / RevenueCat).
- **Alternativas descartadas:** Integrar Gemini Live API en streaming de audio y compras dentro de la app.
- **Por qué:** La app está diseñada exclusivamente para uso personal del desarrollador mediante instalación sideloaded (AltStore / SideStore). No hay modelo comercial ni cobro a terceros, y el chat de voz introducía sobrecostes de infraestructura y complejidad de audio innecesarios frente a la orientación concisa en pantalla.

### DEC-008: Icono Oficial de la Aplicación ("La Elipse de Recomposición")
- **Qué:** Adopción de la Propuesta 5 ("La Elipse de Recomposición") como icono oficial del bundle iOS (1024×1024 px en `Assets.xcassets/AppIcon.appiconset/AppIcon-1024.png`).
- **Alternativas descartadas:** Monogramas con la letra P, iconos de mancuernas literales, diales olímpicos y metáforas de fuego/ceniza.
- **Por qué:** Representa la geometría de adaptabilidad y cambio corporal continuo mediante dos órbitas entrelazadas (cristal burdeos translúcido y filamento de luz cálida blush con destello focal central), encajando con la estética *Quiet Luxury* y editorial de PesoCoach sobre fondo carbón abisal (`#191211`).

### DEC-009: Metrónomo de Cadencia Háptica (Tempo 3-1-1) y Motor de Sobrecarga RPE/RIR
- **Qué:** Guía técnica en hoja modal (`ExerciseGuideSheet`) con 3 puntos clave y aviso de error común; metrónomo sensorial físico (`TempoMetronome`) con cadencia excéntrico-isométrico-concéntrico de 3-1-1; y cálculo de progresiones adaptativas en `AdaptiveProgressionEngine`.
- **Alternativas descartadas:** Carga pesada de archivos de vídeo o animaciones 3D en el bundle de la app; progresión algorítmica opaca basada en fórmulas teóricas de 1RM sin validar adherencia ni RPE del usuario.
- **Por qué:** Mantiene la app liviana y rápida sin descargas de red, guía al usuario en el ritmo óptimo de hipertrofia/fuerza sin obligarle a mirar la pantalla todo el tiempo gracias a los haptics, y adapta las cargas semanalmente con transparencia total sobre el plan en Firestore.

### DEC-010: Persistencia de Sesión Activa en Subcolección `users/{uid}/activeSession/current`
- **Qué:** Mover el documento de la sesión activa interrumpida de un campo mapa dentro de `users/{uid}` a una subcolección aislada: `users/{uid}/activeSession/current`.
- **Alternativas descartadas:** Guardar `activeSession` como campo directo en el documento raíz `users/{uid}`.
- **Por qué:** La función de validación de seguridad `isValidUser` en `firestore.rules` valida de forma estricta las claves permitidas en `users/{uid}` y rechaza campos extra no tipados en el perfil. Persistir la sesión activa en el documento raíz provocaba fallos de `permission-denied` (código 7). El aislamiento en la subcolección `activeSession/current` mantiene la integridad del esquema del usuario y permite guardar y limpiar la sesión activa con total independencia.

### DEC-011: Modelo de Reseteo Semanal Dinámico en Cliente (Semana Natural)
- **Qué:** Evaluar el reseteo de los días completados (`.done` a `.planned`) en cliente al inicio de semana natural (lunes) mediante `Calendar.current` (`WorkoutPlan.resetCompletedDaysIfNewWeek()`).
- **Alternativas descartadas:** Añadir un campo `weekStartDate` persistido en el documento de plan de Firestore o ejecutar una Cloud Function programada con Cloud Scheduler.
- **Por qué:** Modificar el esquema persistido del plan en Firestore requeriría actualizar y migrar las reglas de validación en `firestore.rules` (`isValidWorkoutPlan`). El cálculo dinámico en cliente al abrir la app garantiza que cada lunes el usuario comience un nuevo microciclo semanal limpio sin necesidad de infraestructura de cron ni migraciones de base de datos en el PMV.

### DEC-012: Ubicación de Credenciales de Firebase (`GoogleService-Info.plist`)
- **Qué:** Mantener `PesoCoach/Resources/GoogleService-Info.plist` como la única fuente de configuración enlazada al target en `PesoCoach.xcodeproj`.
- **Alternativas descartadas:** Enlazar la copia situada en la raíz del repositorio.
- **Por qué:** Estructura limpia de proyecto Xcode donde todos los assets y recursos del bundle residen bajo `PesoCoach/Resources/`. El archivo en la raíz `./GoogleService-Info.plist` es redundante y se conserva únicamente como referencia para herramientas de línea de comandos de Firebase CLI.



