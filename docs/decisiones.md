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
- **Qué:** Usar GitHub Actions con runner oficial de macOS (`macos-14` con Xcode 16) con ejecución manual (`workflow_dispatch`) para compilar, pasar tests y generar el `.ipa` sin firmar como artefacto descargable.
- **Alternativas descartadas:** Máquina virtual macOS Sequoia local en Windows (VirtualBox/VMware/KVM).
- **Por qué:** Elimina la necesidad de configurar y mantener una VM pesada en Windows, evita dudas legales de licencia de macOS en hardware no-Apple y permite un entorno limpio con Xcode oficial. Se ejecuta bajo demanda para no agotar la cuota de minutos de macOS en repositorio privado.

