# PesoCoach iOS

Complementa las reglas globales. En caso de conflicto, manda este fichero.

## 0. Reglas adicionales

Lee GEMINI.md, CONVENCIONES.md y ESTADO.md. Reglas para esta tarea:
1. No marques nada como [x] en ROADMAP/ESTADO/PENDIENTES sin haber releído el código final. Al terminar cada punto, enséñame archivo, líneas cambiadas y cómo comprobarlo en el iPhone.
2. Si no puedes compilar, dilo. Nunca escribas "compilado y verificado" sin compilar.
3. Arregla la causa raíz, no pongas parches visuales. Cambios mínimos y sin refactors fuera de alcance.
4. Sin `!`, sin `try?` que oculte errores, sin colores fuera de Palette.
5. Si el código contradice un .md, corrige el .md.
Responde primero con un diagnóstico por punto y espera mi OK antes de editar.

## 1. Identidad local

App móvil nativa de iOS en SwiftUI y Firebase para entrenamiento personal adaptativo con IA y pérdida de peso, con interfaz nativa glassmorphism (dirección visual "Burdeos": oscura, cálida, cristal solo en la capa flotante) e instalación mediante AltStore / SideStore.

Estado del ciclo de vida: PMV en desarrollo (fase de estabilización y cierre de Hito 4). Las pantallas 1-17 están implementadas en SwiftUI contra los diseños de Figma y `docs/design/`, con servicios integrados en `ServiceContainer` (`.live()` y `.mock()`), compilación vía GitHub Actions y sideloading verificado en iPhone personal mediante AltStore / SideStore.

## 2. Archivos de contexto y referencia

Lectura obligatoria al empezar, en la raíz del repositorio:

1. `ESTADO.md`: qué funciona de verdad y qué no.
2. `CONVENCIONES.md`: cómo se escribe el código aquí.

Lectura obligatoria antes de tocar cualquier vista o componente visual:

3. `guia-diseño.md`: tokens, componentes, pantallas y pendientes de diseño. Referencia visual viva: https://www.figma.com/design/MMC3WB8hfmxBFXLSL2w1oD

Bajo demanda:

- `ROADMAP.md`: al elegir la siguiente tarea.
- `PENDIENTES.md`: al anotar una duda, un bloqueo o una pantalla sin diseño.
- `docs/decisiones.md`: registro de decisiones técnicas y arquitectónicas.

Prioridad cuando las fuentes se contradicen: Instrucción más reciente del usuario > `GEMINI.md` > `guia-diseño.md` (en lo visual) > repositorio real. `gui-diseño.md` está obsoleto y no se consulta.

## 3. Alcance negativo (límites)

Nunca, en este repositorio:

- No incluir contador calórico detallado ni escaneo de comida por cámara en el PMV.
- No incluir chat de audio/voz en tiempo real ni streaming WebRTC.
- No incluir pasarelas de pago ni suscripciones in-app en esta fase.
- No incrustar la API Key de Gemini ni credenciales maestras de Firebase Admin en el código Swift ni en el plist de la app.
- No hacer llamadas de red ni consultas directas a Firestore dentro de las Vistas (`View` de SwiftUI); todo acceso pasa por Repositorios o Servicios inyectados.
- No usar `fatalError()` ni desempaquetado forzado (`!`) en código de producción.
- No usar librerías de terceros externas para gráficas; se utiliza `Swift Charts` nativo de iOS.
- No añadir Firebase, red ni llamadas a Gemini durante el Hito 0: la interfaz usa implementaciones `Mock` detrás de protocolos (en Hitos 1-4 Firebase y Cloud Functions se integran exclusivamente detrás de `ServiceContainer` y Repositorios inyectados, sin llamadas directas en vistas).
- No usar verde, índigo ni azul noche en la interfaz. La paleta es burdeos/rojo sobre negro cálido y sale solo de `Theme/Palette`.
- No escribir hex sueltos, `Color(red:...)` ni colores del sistema (`.red`, `.green`...) dentro de las vistas.
- No usar emojis en la interfaz; los iconos son SF Symbols.
- No aplicar cristal (`.glassCard`) a filas de lista ni a más de una tarjeta hero por pantalla. Listas y filas usan `.matteCard`.
- No usar rojo relleno de marca en acciones destructivas (eliminar cuenta): van con `DestructiveButtonStyle` (contorno).
- No introducir otras tipografías: SF Pro del sistema + Instrument Serif solo en titulares.
- No inventar pantallas ni estados que no estén en Figma o en `docs/design/` (pantallas 1-17 disponibles). Se anotan en `PENDIENTES.md` y se pide el diseño.

## 4. Stack y comandos exactos

**Stack**

- Frontend: Swift 5.10+ / SwiftUI (Target iOS 17.0+).
- Interfaz: Glassmorphism nativo con `.ultraThinMaterial` sobre `AmbientBackground`, `Swift Charts` y transiciones nativas.
- Tipografía: SF Pro (sistema) + Instrument Serif embebida (licencia OFL) para titulares.
- Backend & Datos: Firebase iOS SDK (FirebaseAuth, FirebaseFirestore) vía Swift Package Manager (SPM).
- Lógica IA: Google Gemini API (`gemini-2.5-flash`) mediante Cloud Functions / endpoint seguro con salida estructurada (JSON).
- Despliegue: GitHub Actions (runner macOS con Xcode lattest) -> IPA sin firmar como artefacto descargable / firma y sideloading mediante AltStore / SideStore en iPhone personal.
- Diferencias respecto al stack por defecto global: Swift / SwiftUI + Firebase en lugar de Next.js + PostgreSQL por requisito de app nativa iOS.

**Gestor de paquetes:** Swift Package Manager (SPM) integrado en Xcode.

**Comandos**

| Para | Comando |
|---|---|
| Compilar proyecto (Xcode CLI) | `xcodebuild -scheme PesoCoach -destination 'generic/platform=iOS' build` |
| Tests unitarios | `xcodebuild test -scheme PesoCoach -destination 'platform=iOS Simulator,name=iPhone 15'` (pendiente de creación de target `PesoCoachTests` en Xcode) |
| Verificación de sintaxis Swift | `swift build` (si se usa Package.swift complementario) |

**Validación innegociable (Definición de terminado)**

```
Compilación limpia en Xcode/CI (GitHub Actions) sin advertencias de tipos, verificación estricta de convenciones/tokens de diseño sin colores prohibidos ni fatalError(), y verificación visual y funcional en dispositivo real iPhone personal mediante instalación sideloaded con AltStore / SideStore.
Nota de estado real: El target de tests unitarios automáticos en Xcode no está creado en el pbxproj actual; la validación de modelos y lógica de servicios se ejecuta mediante Mocks en ServiceContainer y pruebas interactivas en dispositivo físico.
```

**Excepción temporal (Hito 0, interfaz con datos de ejemplo):** no se exige compilación en dispositivo, sideload ni tests de servicios. Sí se exige código coherente con `CONVENCIONES.md` y cada pantalla comparada con su PNG de `docs/design/`. La excepción se retira al empezar el Hito 4; la compilación completa y el sideload se hacen ahí.

**Trampas conocidas de este proyecto**

- `.ultraThinMaterial` se ve gris plano si no hay nada detrás. Toda vista raíz debe ir sobre `AmbientBackground` (manchas desenfocadas de burdeos y rojo), no sobre un color sólido.
- Con "Reducir transparencia" activo el cristal debe caer a superficie mate (`Palette.matte`); no dejarlo translúcido.
- Instrument Serif: el nombre que se pasa a `Font.custom` es el nombre PostScript del `.ttf`, no el del archivo. Comprobarlo e incluir ambas fuentes (regular e itálica) en `UIAppFonts` y en el target.
- El blur del fondo ambiental es costoso: mantenerlo estático y no apilar más de 3 superficies de material por pantalla.
- Los modelos que sincronizan con Firestore deben implementar `Codable` y mapear `@DocumentID` de forma opcional para evitar fallos de decodificación.
- AltStore / SideStore requiere mantener el `Bundle Identifier` inmutable entre versiones para no sobrescribir o desvincular los datos locales del contenedor sandbox.
