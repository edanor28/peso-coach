# Estado - PesoCoach iOS

Última actualización: 2026-10-13

## Qué funciona de verdad

Nada todavía. No hay proyecto Xcode ni código.

## Qué está hecho

- Proyecto de Firebase `peso-coach` (plan Spark) con Auth (correo y anónimo), Firestore con reglas por usuario y la app iOS `com.edward.pesocoach` registrada. El `GoogleService-Info.plist` está en la raíz del repo, sin usar todavía.
- Diseño de interfaz v1 en Figma: pantallas 1-12 (https://www.figma.com/design/MMC3WB8hfmxBFXLSL2w1oD). Exportadas como PNG en `docs/design/` (si no existen, exportarlas antes de empezar).
- Documentación del proyecto: `GEMINI.md`, `CONVENCIONES.md`, `ROADMAP.md`, `guia-diseño.md`.
- Pantallas 13-17 especificadas en texto en `guia-diseño.md` §4, sin frame en Figma.

## Qué no existe todavía

- Proyecto Xcode y estructura de carpetas.
- `Theme/` (paleta, tipografía, cristal, fondo ambiental) y fuentes Instrument Serif.
- Cloud Function de Gemini y contrato JSON del plan.
- Ninguna pantalla implementada.

## Decisiones tomadas

- Dirección visual "Burdeos": oscura, cálida, cristal solo en la capa flotante. Sin verde, índigo ni azul.
- Tipografía: SF Pro del sistema + Instrument Serif embebida solo en titulares.
- SwiftUI, iOS 17+, MVVM, Firebase, Swift Charts, Gemini `gemini-2.5-flash` solo desde backend.
- Distribución por AltStore / SideStore, con Bundle Identifier inmutable.

## Siguiente

Hito 0 de `ROADMAP.md`: la interfaz con datos de ejemplo. Primero `Theme/` y la galería `ThemePreview`. Firebase (ya creado en consola) se conecta en el Hito 1; compilar y hacer sideload, en el Hito 4.
