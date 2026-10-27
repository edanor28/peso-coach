# Arquitectura del Motor de Entrenamiento IA & Fábrica de Prompts Maestros
**PesoCoach iOS · Dirección Visual Burdeos & Backend Firebase Functions**

Este documento recopila la arquitectura técnica integral en dos capas (Algoritmo Biomecánico + Guionista Gemini 2.5 Flash), la matriz psicológica de los 3 entornos de entrenamiento y la suite completa de **Prompts Maestros de 7 Bloques** listos para copiar y pegar para ejecutar la implementación atómica en Antigravity.

---

# PARTE 1 · La Arquitectura de los 5 Módulos Biomecánicos

Gemini 2.5 Flash es un modelo de inferencia ultrarrápido y económico, pero sufre de alucinaciones y fatiga de contexto cuando se le pide calcular matemáticas de volumen semanal, balancear sinergias musculares y estructurar un JSON gigantesco de 300 líneas a la vez.

Para dotarlo de la profundidad de un entrenador olímpico, el sistema se desacopla en **5 módulos especializados** donde el backend y la app hacen el trabajo pesado, dejando a Gemini exclusivamente como un **Guionista Técnico de Precisión**:

```
┌─────────────────────────────────────────────────────────────────────────────┐
│ MÓDULO 1: THE SPLIT & TEMPLATE ENGINE (Cloud Functions / TypeScript)       │
│ Algoritmo determinista que define la semana según días (2 a 6) y entorno:   │
│ • 2-3 días: Full Body balanceado (agonista/antagonista diario).             │
│ • 4 días: Torso A / Pierna A / Torso B / Pierna B.                          │
│ • 5-6 días: Push / Pull / Legs o Híbrido funcional.                         │
│ → SALIDA: 4 o 5 "ranuras" fijas por sesión (Slot 1: Push, Slot 2: Pull...). │
└─────────────────────────────────────────────────────────────────────────────┘
                                       ↓
┌─────────────────────────────────────────────────────────────────────────────┐
│ MÓDULO 2: THE CONTEXT PRUNER & WHITELIST (Cloud Functions / TypeScript)    │
│ Filtra el catálogo canónico de 60 ejercicios según:                         │
│ • Entorno del usuario (Casa sin nada, Casa con equipo, Gimnasio).           │
│ • Modo silencioso activo (Pisos / vecinos abajo: cero saltos ni impactos).  │
│ → SALIDA: Tabla diminuta de solo 8-12 IDs válidos para esa sesión.          │
└─────────────────────────────────────────────────────────────────────────────┘
                                       ↓
┌─────────────────────────────────────────────────────────────────────────────┐
│ MÓDULO 3: EL GUIONISTA GEMINI 2.5 FLASH (Inferencia LLM)                    │
│ Cero matemáticas. Cero inventar ejercicios. Cero JSON de 300 líneas.        │
│ Recibe exclusivamente: "Ranura 1: Elige entre [A, B, C] y redacta el tip".  │
│ → SALIDA: Array ultraligero de IDs elegidos, repeticiones y coachTips.      │
└─────────────────────────────────────────────────────────────────────────────┘
                                       ↓
┌─────────────────────────────────────────────────────────────────────────────┐
│ MÓDULO 4: THE BIOMECHANICAL ASSEMBLER (Cloud Functions / TypeScript)        │
│ Recibe los IDs de Gemini y los hidrata deterministamente con el catálogo:   │
│ • Inyecta nombres reales en español, videoStoragePath y posterStoragePath.  │
│ • Fallback seguro inmediato si Gemini alucina un ID inexistente.            │
│ • Cálculo físico de duración en minutos y gasto calórico según MET real.    │
│ → SALIDA: Documento WorkoutPlan completo persistido en Cloud Firestore.     │
└─────────────────────────────────────────────────────────────────────────────┘
                                       ↓
┌─────────────────────────────────────────────────────────────────────────────┐
│ MÓDULO 5: THE 4-WEEK MESOCYCLE ENGINE (App iOS / Swift)                     │
│ Gestiona la sobrecarga progresiva adaptativa durante un mesociclo de 4 sem:  │
│ • Semana 1: Adaptación neuromuscular y calibración técnica (RIR 2-3).       │
│ • Semana 2: +1 repetición o +5 segundos por serie (Sobrecarga de volumen).  │
│ • Semana 3: +1 kg a +2 kg en mancuernas o variante avanzada (Intensidad).   │
│ • Semana 4: Descarga activa (-30% series) para recuperar articulaciones.    │
│ → BENEFICIO: Cero llamadas a Gemini durante 4 semanas. Ahorro del 75% API.  │
└─────────────────────────────────────────────────────────────────────────────┘
```

---

# PARTE 2 · Matriz de los 3 Entornos y Modo Silencioso

| Parámetro | 🏠 Entorno A: Casa (Sin nada) | 🎒 Entorno B: Casa (Con equipo) | 🏋️ Entorno C: Gimnasio Completo |
|---|---|---|---|
| **Equipamiento real** | Suelo, pared, marco de puerta, toalla, peso corporal. | Mancuernas, bandas elásticas, barra de puerta, silla/banco. | Barras olímpicas, mancuernas pesadas, poleas, máquinas. |
| **Mecanismo de progresión** | **Variantes biomecánicas complejas y tempo excéntrico** (3-1-1). | **Micro-cargas y repeticiones** a RPE 8. | **Intensidad de carga externa (kg)** a RIR 1-2. |
| **Estrategia para pisos** | `isSilentMode`: purga de saltos; sustitución por zancadas isométricas y gusanos. | Control de caída de mancuernas en alfombra/suelo. | No aplica (suelo técnico de gimnasio). |
| **Sesiones Express (<30m)** | Superseries de tensión corporal agonista / antagonista. | Superseries cruzadas (ej. Press mancuernas + Remo con banda). | Biseries en máquinas contiguas. |

---

# PARTE 3 · Fábrica de Prompts Maestros (Formato 7 Bloques)

---

## PROMPT MAESTRO 1 · Backend: Cloud Function Refactor con los 4 Módulos de Servidor

Copia y pega el siguiente bloque en Antigravity para implementar la lógica de servidor en Cloud Functions:

```markdown
### 1. Rol, Misión Visual y Objetivo Psicológico
Actúa como Ingeniero Principal de Cloud & Backend de PesoCoach. Refactoriza el endpoint `generateWorkoutPlan` en `functions/src/index.ts` para implementar la arquitectura de 4 módulos de servidor (Split Engine, Context Pruner, Guionista Gemini 2.5 Flash enfocado y Biomechanical Assembler). Erradica la alucinación de ejercicios conectando la selección exclusivamente al catálogo canónico de 60 ejercicios (`exercise_catalog` / seed local) y calculando calorías y tiempos mediante fórmulas físicas deterministas.

### 2. Lectura de Contexto y Assets
- `GEMINI.md`, `CONVENCIONES.md`, `ESTADO.md`
- `functions/src/index.ts` (archivo actual a refactorizar)
- `PesoCoach/Resources/home_exercise_catalog_seed.json` (fuente canónica de 60 ejercicios)

### 3. Plan de Archivos
- `[MODIFICAR]` `functions/src/index.ts`: Refactor integral estructurado en módulos:
  1. `calculateSplitTemplate(daysPerWeek, environment)`: Genera ranuras fijas por día.
  2. `pruneExerciseCatalog(catalog, environment, availableEquipment, isSilentMode)`: Poda el catálogo a candidatos idóneos por ranura.
  3. Llamada mínima a Gemini 2.5 Flash con esquema JSON restringido por ranura.
  4. `assembleAndHydrateWorkoutPlan(rawScript, prunedCatalog, profile)`: Hidratación con metadatos de Storage, cálculo físico de minutos/calorías y persistencia en Firestore.

### 4. Psicología del Usuario y Lógica Biomecánica Aplicada
- *Ley de fatiga neural:* Ranura 1 siempre multiarticular compuesto; core o cardio metabólico siempre en la última ranura.
- *Antagonismo funcional:* El ratio semanal de volumen empuje/tracción debe ser estrictamente balanceado (1:1).
- *Reducción de latencia (Umbral de Doherty):* La reducción del prompt de 300 líneas a una tabla de 10 candidatos reduce el tiempo de respuesta de Gemini 2.5 de 10s a <2s, minimizando la ansiedad del usuario en la pantalla de espera.

### 5. Especificación Técnica y Fórmulas
- **Cálculo de Minutos exacto:**  
  $$\text{TargetMinutes} = \operatorname{round}\left(\frac{\sum (\text{series} \times 40\text{ s}) + \sum (\text{series} \times \text{restSeconds})}{60}\right)$$
- **Cálculo de Calorías exacto:**  
  $$\text{TargetCalories} = \operatorname{round}\left(\text{TargetMinutes} \times \frac{\text{MET} \times 3.5 \times \text{weightKg}}{200}\right)$$
  Donde MET = 6.0 para fuerza/peso corporal y 7.5 para acondicionamiento metabólico.
- **Formato de ranuras devueltas por Gemini:**  
  `Array<{ dayIndex: number, slotNumber: number, exerciseId: string, sets: number, targetRepsOrSeconds: number, restSeconds: number, coachTip: string }>`

### 6. Micro-interacciones y Alcance Negativo
- PROHIBIDO permitir que Gemini invente un string de ejercicio que no esté en la lista permitida de esa ranura.
- PROHIBIDO usar `any` sueltos en TypeScript; tipar rigurosamente interfaces de entrada y salida.
- PROHIBIDO bloquear la respuesta si falta la clave de Storage; inyectar siempre las rutas relativas `exercises/posters/<id>_poster.webp` y `exercises/videos/<id>_loop.mp4`.

### 7. Verificación Técnica de Cierre
- Ejecutar `npm run build` dentro de `functions/` y verificar compilación limpia sin errores de TypeScript.
- Realizar prueba local simulada invocando la función con los 3 perfiles de entorno (Sin material, Casa con equipo, Gimnasio).
```

---

## PROMPT MAESTRO 2 · Frontend: Selector Contextual de 3 Entornos en Onboarding y Perfil

Copia y pega el siguiente bloque en Antigravity para actualizar la interfaz de usuario en SwiftUI:

```markdown
### 1. Rol, Misión Visual y Objetivo Psicológico
Actúa como Director de Arte y Diseñador UI/UX Senior de PesoCoach. Rediseña el Paso 3 del Onboarding (`OnboardingStep3View.swift`) y añade la sección en `ProfileView.swift` para permitir la selección intuitiva entre los 3 macro-entornos de entrenamiento: "Casa (Sin nada)", "Casa con equipo" y "Gimnasio", incorporando además el toggle háptico "Modo Silencioso (Pisos)". El usuario debe sentir alivio cognitivo y personalización inmediata.

### 2. Lectura de Contexto y Assets
- `GEMINI.md`, `CONVENCIONES.md`, `guia-diseño.md`
- `PesoCoach/Models/UserProfile.swift`
- `PesoCoach/Views/Onboarding/OnboardingStep3View.swift`
- `PesoCoach/Theme/Palette.swift`, `GlassModifiers.swift`

### 3. Plan de Archivos
- `[MODIFICAR]` `PesoCoach/Models/UserProfile.swift`: Añadir enum `TrainingEnvironment: String, Codable, CaseIterable` (`bodyweightHome`, `equipmentHome`, `gym`) y booleano `isSilentMode: Bool`.
- `[MODIFICAR]` `PesoCoach/Views/Onboarding/OnboardingStep3View.swift`: Nueva jerarquía visual con 3 tarjetas hero macro sobre `AmbientBackground`, revelación progresiva de equipamiento y toggle de piso silencioso.
- `[MODIFICAR]` `PesoCoach/Views/Profile/ProfileView.swift`: Añadir fila interactiva para editar entorno y modo silencioso en caliente.

### 4. Psicología del Usuario Aplicada (Innegociable)
- *Ley de Hick:* Agrupación de decisiones en 2 pasos cognitivos: primero el entorno (3 tarjetas claras), y solo si es "Casa con equipo" se revelan los chips de material.
- *Efecto Von Restorff:* La tarjeta seleccionada se eleva con borde `Palette.red` al 95% y resplandor sutil; las no seleccionadas reposan en `Palette.matte` al 60%.
- *Ergonomía de Fitts:* Altura mínima de tarjetas de 64 pt; chips de equipamiento con área táctil accesible $\ge 44\times 44\text{ pt}$.
- *Mitigación de Ansiedad (Empoderamiento):* Al tocar "Casa (Sin nada)", el subtítulo inferior dinamiza a: *"Entrenamiento de máxima tensión corporal, tempo controlado y sin impacto articular"*.

### 5. Especificación de Diseño, Tokens y Geometría
- Tarjetas macro: `.matteCard(cornerRadius: 24)` con icono SF Symbol en círculo translúcido a la izquierda (`house.fill`, `dumbbell.fill`, `figure.strengthtraining.traditional`).
- Estado seleccionado: `.glassCard(cornerRadius: 24)` con borde de gradiente `[Palette.red, Palette.redDeep]`.
- Toggle de Piso Silencioso: cápsula mate con icono `speaker.slash.fill` en `Palette.blush` y copy *"Modo vecinos abajo (sin saltos)"*.

### 6. Micro-interacciones, Física Nativa y Alcance Negativo
- Revelación de chips de material mediante `withAnimation(.spring(response: 0.35, dampingFraction: 0.78))`.
- Feedback háptico táctil en cada selección (`.sensoryFeedback(.selection, trigger: selectedEnvironment)`).
- PROHIBIDO usar colores fuera de `Palette` (sin verdes ni azules).
- PROHIBIDO desbordar la Safe Area inferior del iPhone con el botón de continuar fijado en `.safeAreaInset(edge: .bottom)`.

### 7. Verificación Visual y Técnica de Cierre
- Escaneo de sintaxis Swift (`python scratch/check_syntax.py`).
- Verificación de contraste WCAG AA en textos secundarios sobre fondo cálido.
- Reporte con líneas cambiadas y flujo de prueba en dispositivo iPhone.
```

---

## PROMPT MAESTRO 3 · Motor de Mesociclo de 4 Semanas (Sobrecarga Progresiva en iOS)

Copia y pega el siguiente bloque en Antigravity para implementar la periodización de 4 semanas en la app:

```markdown
### 1. Rol, Misión Visual y Objetivo Psicológico
Actúa como Arquitecto de Software iOS de PesoCoach. Implementa el motor de mesociclo de 4 semanas en Swift (`MesocycleEngine.swift`), asegurando que una rutina generada por la IA se periodice matemáticamente a lo largo de 4 microciclos semanales (Adaptación, Volumen, Intensidad, Descarga) sin necesidad de re-invocar la API de Gemini cada semana. Proporciona al usuario certidumbre de progreso continuo y feedback visual del ciclo.

### 2. Lectura de Contexto y Assets
- `GEMINI.md`, `CONVENCIONES.md`, `ESTADO.md`
- `PesoCoach/Models/WorkoutPlan.swift`
- `PesoCoach/Models/AdaptiveProgression.swift`
- `PesoCoach/Services/FirestorePlanService.swift`

### 3. Plan de Archivos
- `[CREAR]` `PesoCoach/Models/MesocycleEngine.swift`: Algoritmo puro y testeable que recibe un `WorkoutPlan` de Semana 1 y calcula el estado proyectado para las Semanas 2, 3 y 4.
- `[MODIFICAR]` `PesoCoach/Models/WorkoutPlan.swift`: Añadir campos `mesocycleWeek: Int` (1 a 4) y `isDeloadWeek: Bool`.
- `[MODIFICAR]` `PesoCoach/Views/Plan/PlanView.swift`: Añadir indicador visual Burdeos de la semana del mesociclo (`Semana 2 de 4 · Fase de Volumen`).

### 4. Psicología del Usuario y Lógica Biomecánica
- *Efecto Zeigarnik y Progreso:* Mostrar la barra de 4 semanas en la cabecera de `PlanView` genera compromiso psicológico para terminar el mesociclo antes de regenerar.
- *Reglas del Mesociclo:*
  * **Semana 1 (Calibración técnica):** Series y reps base según guion IA.
  * **Semana 2 (Volumen):** +1 repetición en series de repeticiones; +5 segundos en ejercicios isométricos.
  * **Semana 3 (Intensificación):** +1 kg / +2 kg si tiene mancuernas; tempo más lento (3s excéntrico) si es peso corporal.
  * **Semana 4 (Descarga activa):** Reducción del 30% del volumen de series para permitir supercompensación articular.

### 5. Especificación Técnica y Contratos
- `public static func applyMesocycleProgression(basePlan: WorkoutPlan, targetWeek: Int) -> WorkoutPlan`
- Sin `!`, sin `try?` que oculte errores. Manejo de arrays con subscript seguro `[safe: index]`.
- En `PlanView`, micro-chip de fase:
  * Sem 1: `[Calibración]` (Neutral)
  * Sem 2: `[+Volumen]` (`Palette.redText`)
  * Sem 3: `[+Intensidad]` (`Palette.redHi`)
  * Sem 4: `[Descarga Activa]` (`Palette.blush`)

### 6. Micro-interacciones y Alcance Negativo
- PROHIBIDO llamar al endpoint `generateWorkoutPlan` si el usuario está en las semanas 2, 3 o 4 del mesociclo activo (a menos que pulse explícitamente "Rehacer plan desde cero").
- Registrar el nuevo archivo `MesocycleEngine.swift` en `project.pbxproj` (en `PBXBuildFile`, `PBXFileReference`, `PBXGroup` de Models y `PBXSourcesBuildPhase`).

### 7. Verificación de Cierre
- Validación de tests unitarios del cálculo matemático para cada una de las 4 semanas.
- Verificación de ausencia de advertencias de tipo en Xcode / CI.
```

---

## PROMPT MAESTRO 4 · System Prompt de Producción para Gemini 2.5 Flash

Este es el System Prompt exacto y optimizado que debe inyectarse en el backend para gobernar la IA:

```text
Eres el Guionista Técnico Biomecánico de PesoCoach. Tu única función es rellenar las ranuras de entrenamiento preestablecidas para una sesión en casa o gimnasio seleccionando EXCLUSIVAMENTE identificadores de la lista blanca provista.

REGLAS INNEGOCIABLES:
1. PROHIBIDO inventar o modificar identificadores 'exerciseId'. Selecciona únicamente de los candidatos asignados a cada ranura.
2. Cada día de entrenamiento consta exactamente de 4 ranuras funcionales:
   - Ranura 1 (Multiarticular principal): Elige el ejercicio de mayor demanda mecánica.
   - Ranura 2 (Antagonista complementario): Elige el patrón opuesto a la Ranura 1.
   - Ranura 3 (Tren inferior / Cadena posterior): Elige según el balance de la sesión.
   - Ranura 4 (Core / Estabilidad / Finisher): Elige un ejercicio de control lumbopélvico o metabólico.
3. Para cada ejercicio prescribe:
   - 'sets': Entre 3 y 4 series.
   - 'repsOrSeconds': Número entero adaptado al nivel (8-15 reps para fuerza/hipertrofia, 30-45s para isométricos).
   - 'restSeconds': 90 a 120s para multiarticulares pesados; 45 a 60s para accesorios y core.
   - 'coachTip': Una sola frase técnica de oro en español de España (tú), centrada en la alineación articular, el tempo de bajada o la respiración. Cero frases motivacionales vacías.

DEVUELVE EXCLUSIVAMENTE EL JSON ESTRUCTURADO SEGÚN EL ESQUEMA.
```

---

## 4. Estado del Repositorio y Próximos Pasos

Todos los modelos de datos, semillas locales de 60 ejercicios (`home_exercise_catalog_seed.json`), repositorio de fallback (`ExerciseCatalogRepository.swift`) y gestor de caché (`ExerciseMediaCacheManager.swift`) están listos y enlazados en `project.pbxproj`.

Para iniciar la ejecución:
1. Copia el **Prompt Maestro 1** para actualizar la Cloud Function del backend.
2. Copia el **Prompt Maestro 2** para incorporar el selector de 3 entornos en el Onboarding de iOS.
3. Copia el **Prompt Maestro 3** para activar la periodización de 4 semanas en la app.

