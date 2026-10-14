# Guía de diseño UI/UX - PesoCoach iOS

Fuente de verdad visual de la app. Sustituye a `gui-diseño.md` (paleta azul noche / esmeralda, ya obsoleta).

- **Figma y capturas de diseño (v1, 17 pantallas, numeradas 1-17):** Figma (1-12) en https://www.figma.com/design/MMC3WB8hfmxBFXLSL2w1oD y capturas de referencia (1-12 PNG, 13-17 JPG) en `docs/design/`.
- **Dirección:** "Burdeos". Oscura, cálida, con cristal solo en la capa flotante. Tiene que parecer diseñada por una persona, no generada.
- **Plataforma:** SwiftUI, iOS 17+. Solo modo oscuro en el PMV.

Si el código y esta guía se contradicen en lo visual, manda esta guía. Si la guía y Figma se contradicen, manda Figma y se corrige la guía.

---

## 1. Principios

1. **El cristal es una capa, no un estilo.** Solo lo llevan los elementos que flotan sobre el contenido: tab bar, una tarjeta hero por pantalla, el disco del temporizador, la opción seleccionada del onboarding y el día seleccionado del plan. Todo lo demás (listas, filas, tarjetas de apoyo) es superficie **mate**.
2. **El cristal necesita algo detrás.** Sobre un fondo plano el material se ve gris. Todas las pantallas llevan el fondo ambiental (§2.2).
3. **Una voz tipográfica.** Titulares en serif con una sola palabra en cursiva rosada. El resto, tipografía del sistema. Números grandes y apretados como protagonistas.
4. **Color con intención.** Burdeos es la marca, el rojo es acción y progreso. No hay verde, índigo ni azul. Lo destructivo no usa el rojo de marca relleno.
5. **Texto de persona.** Frases cortas, en tú, sin gamificación ("Peso moderado, sin prisa"). Nada de "¡Vamos, campeón!".
6. **Sin emojis.** Iconos con SF Symbols en trazo, nunca como relleno decorativo.

---

## 2. Design tokens

### 2.1 Color

| Token (`Palette.`) | Hex | Uso |
|---|---|---|
| `ink` | `#191211` | Fondo base (negro cálido, no azulado) |
| `matte` | `#241A19` | Superficies mate (con borde blanco 6 %) |
| `burgundy` | `#6D001A` | Marca, manchas de fondo, avatar, consejo del coach |
| `red` | `#C7372C` | Acento principal: checks, progreso, tinte de chips |
| `redHi` | `#E24A3B` | Inicio del degradado del botón, anillos, puntos activos |
| `redDeep` | `#B02A22` | Final del degradado del botón |
| `redText` | `#FF8576` | Texto pequeño o iconos activos sobre oscuro |
| `blush` | `#F2B3A9` | Palabra en cursiva de titulares, variaciones |
| `paper` | `#F4F1EC` | Texto primario (blanco hueso; `#FFFFFF` solo sobre el botón rojo) |
| `textSecondary` | `#A6A29C` | Texto secundario |
| `textTertiary` | `#77736E` | Solo información no esencial (contraste bajo, ~3,9:1) |

Grises cálidos de la paleta original, disponibles para líneas y detalles: `#4A4743`, `#94938F`, `#D6D7D2`.

Relleno de chips con tinte rojo: `red` al 20 %, borde `red` al 55 %.

### 2.2 Fondo ambiental (`AmbientBackground`)

`ink` + 2 o 3 manchas circulares desenfocadas, **estáticas**:

| Mancha | Color | Opacidad | Tamaño (Figma) | Blur (Figma) |
|---|---|---|---|---|
| Grande, arriba (esquina variable) | `burgundy` | 0,9 | 420-460 pt | 110-120 |
| Media, abajo a un lado | `red` | 0,22-0,32 | 320-380 pt | 120-130 |
| Opcional, pequeña | `burgundy` o `#4A4743` | 0,45-0,7 | 160-260 pt | 80-100 |

Cada pantalla coloca las manchas en sitios distintos (variar posición, no el color). El radio de blur de SwiftUI se ve distinto al de Figma: ajustar a ojo contra la captura.

### 2.3 Superficies

**Cristal** (`.glassCard`):
- Material: `.ultraThinMaterial` + relleno diagonal blanco 15 % → 5 % (arriba-izquierda a abajo-derecha).
- Borde de 1 pt, degradado diagonal: blanco 40 % → 6 % (al 50 %) → 18 %.
- Brillo interior: línea blanca 20 % de 1 pt en el borde superior.
- Sombra: negro 30 %, `y: 10`, radio ~14 en SwiftUI (28 en Figma), expansión -4.
- Variante con selección (opción del onboarding): borde `red` 1,5 pt al 95 % + resplandor `red` 28 %.

**Mate** (`.matteCard`): relleno `matte`, borde blanco 6 % de 1 pt, sin sombra. Divisores internos: blanco 7 %, 1 pt, ancho completo.

### 2.4 Tipografía

Código: **SF Pro** (sistema) para la interfaz + **Instrument Serif** (fuente embebida, licencia OFL) solo para titulares. En Figma se usa Instrument Sans como sustituta de SF Pro, porque SF Pro no se renderiza en Figma vía servidor. Medidas equivalentes.

| Rol | Fuente | Tamaño | Notas |
|---|---|---|---|
| Titular de pantalla | Instrument Serif Regular | 46-50 pt | Interlineado +4, tracking -1 %. **Una** palabra en *Italic* `blush` |
| Titular de tarjeta | Instrument Serif Regular | 34-36 pt | Sin cursiva |
| Peso protagonista | SF Pro Bold | 76 pt | Tracking -5 % |
| Cuenta atrás | SF Pro Bold | 68 pt | Tracking -5 %, `monospacedDigit()` |
| Cifras (stats) | SF Pro Bold | 28-32 pt | Tracking -3 % |
| Título de sección | SF Pro Semibold | 20 pt | |
| Título de fila / botón | SF Pro Medium-Semibold | 16-17 pt | |
| Cuerpo | SF Pro Regular-Medium | 15-18 pt | Interlineado 20-24 |
| Etiqueta | SF Pro Semibold | 11 pt | MAYÚSCULAS, tracking 6-8 % |
| Pie / apoyo | SF Pro Regular | 12-14 pt | |

Ejemplos de titular con cursiva: "Hoy toca *pierna.*", "Tu *semana*", "Tu *peso*", "Tu *perfil*", "¿Qué quieres *conseguir?*", "Armando *tu semana*", "Zancadas *alternas*", "Descansa *un poco.*".

### 2.5 Medidas

- Lienzo de diseño: 393 × 852 pt (iPhone 16 Pro). Esquinas de pantalla 55 pt.
- Margen horizontal: **20 pt**. Espacio vertical entre bloques: **16-18 pt**.
- Radios: tarjeta hero **28**, listas **22-24**, opción del onboarding **22**, botones y chips **cápsula**, tab bar **34**.
- Botón primario: ~54 pt de alto (17 pt de padding vertical + texto de 17 pt).
- Tab bar flotante: 353 × 68 pt, a 24 pt del borde inferior; cada ítem 81 × 56 pt, radio 28.
- Avatar 64 pt. Check de lista 26 pt. Check de serie 40 pt. Disco del temporizador 264 pt, anillo de 10 pt de grosor.
- Áreas táctiles de **44 pt como mínimo**, aunque el elemento dibujado sea menor (p. ej. el botón de cerrar es 40 pt dibujado).

### 2.6 Iconografía

SF Symbols en trazo (peso regular), sin rellenos. Activo = `redText`; inactivo = `textSecondary`.

| Uso | Símbolo sugerido |
|---|---|
| Hoy | `flame` |
| Plan | `calendar` |
| Progreso | `chart.line.uptrend.xyaxis` |
| Perfil | `person` |
| Check | `checkmark` |
| Cerrar | `xmark` |
| Coach / IA | `sparkles` |
| Siguiente | `arrow.right` |
| Más | `plus` |
| Bajó | `arrow.down` |
| Fila navegable | `chevron.right` |

En Figma los iconos son trazos propios con la misma forma. Verificar el símbolo final contra Figma.

### 2.7 Voz y textos

- Español de España, tuteo, frases cortas.
- Los titulares son frases, no etiquetas. Datos reales y con irregularidades (78,4 → 78,9 → 79,3).
- Los consejos del coach salen de la IA por ejercicio (campo propio en el JSON del plan), no son texto fijo.
- Números con coma decimal ("78,4 kg") y unidades en minúscula.

---

## 3. Componentes reutilizables

| Componente | Descripción |
|---|---|
| `AmbientBackground` | Fondo de toda vista raíz (§2.2) |
| `GlassCard` / `.glassCard(cornerRadius:padding:)` | Contenedor de cristal (§2.3) |
| `MatteCard` / `.matteCard(cornerRadius:)` | Contenedor mate; las listas agrupan filas con divisores |
| `PrimaryButtonStyle` | Cápsula con degradado `redHi → redDeep`, borde blanco 22 %, brillo interior blanco 35 %, resplandor `red` 45 % (y: 8). Texto blanco Semibold 17 + icono opcional. Háptico `.impact(.medium)` |
| `SecondaryButtonStyle` | Cápsula: relleno blanco 6 %, borde blanco 18 %, texto `paper` |
| `DestructiveButtonStyle` | Cápsula sin relleno, borde `redText` 40 %, texto `redText`. Nunca relleno rojo |
| `Chip` | Cápsula; neutro (blanco 7-8 %, borde 13-14 %) o con tinte rojo |
| `FloatingTabBar` | Cristal, 4 ítems; el seleccionado lleva cápsula blanca 12 % con borde 20 % |
| `ProgressSegments` | N barras de 4 pt: hecho `red`, actual `red` 55 %, pendiente blanco 16 % |
| `DayStrip` | 7 cápsulas de 45 × 78 pt con estado (hecho, hoy, plan, descanso) |
| `ExerciseRow` | Fila mate: check, nombre, detalle, valor a la derecha; hecho = tachado + `textSecondary` |
| `SetRow` | Número, píldora de kilos, píldora de reps, check de 40 pt. Estados: hecha, actual (borde `red` 60 %), pendiente |
| `CoachTip` | Relleno `burgundy` 40 %, borde `red` 30 %, etiqueta TU COACH en `redText` |
| `RestTimerDisc` | Disco de cristal + anillo `redHi` que se vacía + cuenta atrás central |
| `WeightChart` | Swift Charts (§4, pantalla 4) |
| `RangeSegmented` | 1S / 1M / 3M / 6M / Todo; seleccionado = cápsula blanca 13 % |
| `Field` | Etiqueta en mayúsculas + campo de 16 pt de radio (relleno blanco 6 %, borde 14 %), icono a la izquierda |
| `NumberCard` | Tarjeta con etiqueta, valor Bold 38 pt, unidad y botones − / + de 34 pt. Activa = cristal con borde rojo; resto = mate |
| `OptionChip` | Cápsula multiselección; activa = tinte rojo con check |
| `BottomSheet` | Hoja de cristal (radio superior 34, relleno `ink` 62 % + degradado blanco, blur fuerte) sobre pantalla atenuada al 55 % |

---

## 4. Pantallas

Numeración = nombres de los frames en Figma.

### 1 · Onboarding (paso 1 de 3)
- **Objetivo:** recoger el objetivo; los pasos siguientes recogen peso, altura, peso meta, días, experiencia y material.
- **Estructura:** `ProgressSegments` (3) · "Paso 1 de 3" · titular "¿Qué quieres *conseguir?*" · texto de apoyo · 3 opciones (Perder grasa, Ganar fuerza, Sentirme mejor) · botón primario "Continuar" · enlace "Ya tengo cuenta".
- La opción seleccionada es cristal con borde rojo; las demás, mate.
- Sin tab bar.

### 6 · Creando tu plan (IA)
- **Posición en el flujo:** tras guardar el perfil, antes de la app principal. También se abre desde "Rehacer la semana".
- **Estructura:** "Último paso" · titular "Armando *tu semana*" · chips con los datos que usa el coach · tarjeta de cristal "semana en construcción" con una fila por día de entreno (hecho / pensando con esqueleto / pendiente) · línea de estado con `sparkles` · barra de avance · pie "Si sales de la app, tu plan sigue preparándose.".
- Sin tab bar.
- **Estados a implementar:** cargando (el avance real, o indeterminado si el endpoint no lo da), éxito (transición a `MainTabView`). **Error y reintento: pendiente de diseñar.**
- La llamada a Gemini va por Cloud Function; la vista solo observa el estado.

### 2 · Hoy
- **Objetivo:** ver la rutina del día y registrar el progreso.
- **Estructura:** fecha en `textSecondary` · titular "Hoy toca *pierna.*" · tarjeta hero de cristal (chip TU COACH · 35 MIN, resumen, anillo de progreso 1/4, botón "Empezar entrenamiento →") · "Ejercicios · 1 de 4 hecho" · lista mate de `ExerciseRow`.
- "Empezar entrenamiento" abre la sesión (pantalla 7) a pantalla completa.
- **Día de descanso: pendiente de diseñar.**

### 3 · Plan
- **Estructura:** titular "Tu *semana*" · `DayStrip` · tarjeta hero de cristal del día seleccionado (chip, titular serif 36, chips de músculos, 3 cifras: ejercicios, minutos, kcal) · "Después" con lista mate de próximos días · botón secundario "Rehacer la semana" (abre la pantalla 6) · tab bar.
- No poner texto bajo el botón: la tab bar lo tapa.

### 4 · Progreso
- **Estructura:** titular "Tu *peso*" · "78,4 kg" protagonista + chip de variación ("↓ 2,1 kg este mes") · tarjeta de cristal con la gráfica, fechas y `RangeSegmented` · botón primario "Registrar peso de hoy" · "Últimos registros" (con "Meta 73,0 kg") en lista mate · tab bar.
- **Gráfica (`Swift Charts`):** `LineMark` en `paper`, 2,4 pt, esquinas redondeadas · `AreaMark` con degradado `redHi` 42 % → 0 % · `PointMark` solo en el último dato (círculo `paper` con borde `redHi` y halo `redHi` 30 %) · cuadrícula horizontal blanca 7 % · eje Y ajustado al rango de los datos (no parte de cero).
- Propuesta (no diseñada): línea de tendencia punteada, blanco 35 %.
- **Hoja "Registrar peso": pendiente de diseñar.**

### 5 · Perfil
- **Estructura:** titular "Tu *perfil*" · tarjeta de cristal (avatar con inicial en serif cursiva, nombre, "Entrenando desde…", 3 cifras: sesiones, kg ahora, kg meta) · "TU ENTRENAMIENTO" (días por semana, material, objetivo) · "TUS DATOS" (exportar mis datos, privacidad y RGPD) · botón destructivo "Eliminar cuenta y todos mis datos" · aviso "Se borra todo de forma definitiva. No se puede deshacer." · tab bar.
- Borrado: confirmación explícita antes de ejecutar (diálogo **pendiente de diseñar**).

### 7 · Sesión en curso
- **Objetivo:** que el usuario trabaje el ejercicio y registre sus series.
- **Estructura:** barra superior (cerrar, nombre de la sesión, "Ejercicio 2 de 4", cronómetro) · `ProgressSegments` (uno por ejercicio) · titular "Zancadas *alternas*" · detalle · `CoachTip` · lista mate de `SetRow` (cabecera #, KILOS, REPS) · "Después descansas 1:30" · botón primario "Serie 2 hecha" · enlace "Saltar ejercicio".
- Los valores de kilos y reps se editan en la fila actual (control de edición: a decidir al implementar).
- Marcar la serie inicia el descanso (pantalla 8). Cerrar pide confirmación (**pendiente de diseñar**).
- Sin tab bar.

### 8 · Descanso
- **Estructura:** barra superior y progreso iguales a la 7 · titular "Descansa *un poco.*" · frase de apoyo · `RestTimerDisc` (0:42 de 1:30) · botones "−15 s" / "+15 s" · tarjeta mate "Siguiente · serie 2 de 3" con kilos × reps · botón primario "Saltar descanso".
- Al terminar la cuenta atrás: vuelve a la 7 con la siguiente serie activa. Háptico y sonido al terminar: a decidir.
- Sin tab bar.

### 9 · Acceso
- **Estructura:** marca (logo circular + "PesoCoach") · titular "Entrena / *a tu ritmo.*" · texto de apoyo · tarjeta de cristal con selector Entrar / Crear cuenta, campos Correo y Contraseña (con ojo), "¿Olvidaste tu contraseña?" y botón "Entrar" · botón "Continuar con Apple" (relleno `paper`, texto `ink`) · aviso legal.
- Implementar el botón de Apple con `SignInWithAppleButton` siguiendo las pautas de Apple.
- Sin tab bar.

### 10 · Onboarding (paso 2 de 3)
- **Estructura:** `ProgressSegments` (2 de 3) · titular "¿Desde dónde / *empezamos?*" · 4 `NumberCard` en rejilla de 2 × 2 (Peso actual, Altura, Edad, Peso objetivo; la activa es cristal con borde rojo) · `CoachTip` con el plazo estimado · "Continuar →" · "Atrás".
- El plazo del consejo ("A 0,5 kg por semana tardarás unas 11 semanas") se calcula en la app. Revisar el criterio de ritmo saludable y los límites de metas poco realistas antes de lanzar.

### 11 · Onboarding (paso 3 de 3)
- **Estructura:** `ProgressSegments` (3 de 3) · titular "¿Cómo *entrenas?*" · DÍAS POR SEMANA (2-6, la elegida en cristal con borde rojo) · EXPERIENCIA (lista mate con 3 niveles y radio) · MATERIAL DISPONIBLE (`OptionChip` multiselección) · botón "Crear mi plan" → pantalla 6.

### 12 · Registrar peso (hoja sobre Progreso)
- **Estructura:** `BottomSheet` con asa · titular "Registrar *peso*" + chip de fecha ("Hoy · 13 oct") · valor central de 88 pt · regla horizontal con marcas cada 10 pt y marcador rojo · diferencia con el último registro ("−0,3 kg desde el 12 oct") · "Guardar" · "Cancelar".

### Pantallas de soporte y confirmación (13-17)

Siguen los mismos tokens y componentes. Capturas de diseño de referencia disponibles en `docs/design/` (`13-resumen-sesion.jpg`, `14-hoy-descanso.jpg`, `15-error-plan.jpg`, `16-confirmar-dejar-sesion.jpg`, `17-confirmar-eliminar-cuenta.jpg`).

**13 · Resumen de sesión** (al terminar la última serie, sin tab bar)
- Titular "Sesión *hecha.*" · subtítulo con nombre y día · tarjeta de cristal con 3 cifras (minutos, series, ejercicios) · "Cómo ha ido": lista mate con la progresión por ejercicio (`+2 kg`, `Igual`, `+2 reps`, `+5 s`; las mejoras en `redText`) · `CoachTip` con el siguiente paso · "¿Cómo te has sentido?" con Fácil / Justo / Duro (la elegida en cristal con borde rojo; alimenta la adaptación del plan) · botón "Terminar".

**14 · Hoy en día de descanso** (con tab bar, Hoy activo)
- Fecha · titular "Hoy *descansas.*" · tarjeta de cristal (chip DÍA DE DESCANSO, frase del coach, icono de luna, botón secundario "Ver el entreno de mañana") · "Esta semana · 2 de 4 sesiones" con las 7 jornadas (hecha, hoy, pendiente, descanso) en lista mate · "Mañana" con la próxima sesión.

**15 · Error al crear el plan** (sin tab bar)
- Misma composición que la pantalla 6 · titular "Se nos ha / *atascado.*" · texto "Parece que se ha cortado la conexión. Tus datos están a salvo." (mensaje de `AppError`, nunca el error crudo) · la semana con los días ya hechos, el fallido con icono de aviso en `redText` y tinte rojo suave · "Guardamos lo que ya estaba hecho." · botón primario "Reintentar" · enlace "Volver más tarde".

**16 · Confirmar: dejar la sesión** (`BottomSheet` sobre la pantalla 7)
- Titular "Dejar la *sesión?*" · texto con el tiempo y las series hechas · "Seguir entrenando" (primario) · "Terminar y guardar lo hecho" (secundario) · "Descartar sesión" (destructivo, contorno).

**17 · Confirmar: eliminar cuenta** (`BottomSheet` sobre la pantalla 5)
- Titular "Eliminar *tu cuenta*" · texto de lo que se borra (perfil, planes, sesiones, historial de peso) y que no se puede deshacer · campo "ESCRIBE ELIMINAR PARA CONFIRMAR" · "Mejor no, conservar mi cuenta" (primario) · "Eliminar definitivamente" (destructivo, desactivado al 45 % hasta que el texto coincida) · enlace "Exportar mis datos primero".

---

## 5. Navegación

```mermaid
flowchart TD
    A["Lanzamiento"] --> B{"¿Autenticado?"}
    B -- No --> C["AuthView"]
    C --> D{"¿Perfil completo?"}
    D -- No --> E["OnboardingView (3 pasos)"]
    E --> F["Firestore: guardar perfil"]
    F --> G["GeneratingPlanView (IA)"]
    G --> H["MainTabView"]
    D -- Sí --> H
    B -- Sí --> H

    subgraph "MainTabView"
        H --> H1["HoyView"]
        H --> H2["PlanView"]
        H --> H3["ProgressView"]
        H --> H4["ProfileView"]
    end

    H1 -- "Empezar entrenamiento" --> S["SessionView (pantalla completa)"]
    S -- "Serie hecha" --> R["RestView"]
    R -- "Fin del descanso / Saltar" --> S
    S -- "Última serie" --> X["Resumen de sesión"]
    X --> H1
    H2 -- "Rehacer la semana" --> G
    H3 -- "Registrar peso" --> W["Hoja: Registrar peso"]
    G -- "Error" --> GE["Error y reintento"]
```

---

## 6. Accesibilidad y rendimiento

- **Reducir transparencia:** con `accessibilityReduceTransparency` activo, el cristal pasa a superficie mate sólida.
- **Reducir movimiento:** sin animaciones de manchas ni transiciones largas.
- **Dynamic Type:** layouts con alto flexible; probar los titulares serif hasta `xxxLarge`.
- **VoiceOver:** etiquetas en anillos, gráfica (resumen de la tendencia en texto), iconos y estado de cada serie.
- **Contraste:** texto pequeño de acento en `redText`, nunca `red` sobre fondo oscuro. `textTertiary` solo para información no esencial.
- **Rendimiento:** el fondo ambiental es estático (no animar el blur). Máximo 3 superficies de material por pantalla. Verificar siempre en dispositivo real.

---

## 7. Pendiente

**Sin diseñar ni especificar:** estados vacíos (primera vez sin datos en Progreso, sin sesiones), recuperación de contraseña, pantalla de permisos/notificaciones y modo claro.

No inventar estas pantallas al implementar: anotar en `PENDIENTES.md` y pedir diseño.
