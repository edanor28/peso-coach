import { onCall, HttpsError, CallableRequest } from "firebase-functions/v2/https";
import { onSchedule } from "firebase-functions/v2/scheduler";
import * as admin from "firebase-admin";
import { getFirestore } from "firebase-admin/firestore";
import { GoogleGenAI, Type } from "@google/genai";
import {
  CANONICAL_CATALOG,
  CatalogExercise,
  ExerciseCategory
} from "./catalogData";

admin.initializeApp();
const db = admin.firestore();
const appDb = getFirestore(
  process.env.FIRESTORE_DATABASE_ID || "ai-studio-pesocoach-d148c248-0b0b-46e9-999d-08d0c25b75ed"
);

// Metadatos canónicos de los 7 días de la semana en España
const DAYS_METADATA = [
  { id: "day_lunes", letter: "L", name: "Lunes" },
  { id: "day_martes", letter: "M", name: "Martes" },
  { id: "day_miercoles", letter: "X", name: "Miércoles" },
  { id: "day_jueves", letter: "J", name: "Jueves" },
  { id: "day_viernes", letter: "V", name: "Viernes" },
  { id: "day_sabado", letter: "S", name: "Sábado" },
  { id: "day_domingo", letter: "D", name: "Domingo" }
];

export interface UserProfileInput {
  primaryGoal?: string;
  experienceLevel?: string;
  currentWeight?: number;
  targetWeight?: number;
  heightCm?: number;
  age?: number;
  daysPerWeek?: number;
  availableEquipment?: string[];
  trainingEnvironment?: "bodyweightHome" | "equipmentHome" | "gym";
  isSilentMode?: boolean;
}

interface SlotDefinition {
  slotNumber: number;
  category: ExerciseCategory;
  roleName: string;
  defaultSets: number;
  defaultRestSeconds: number;
}

interface DaySplitPlan {
  dayIndex: number;
  isRest: boolean;
  dayTitle: string;
  summary: string;
  slots: SlotDefinition[];
}

// ============================================================================
// MÓDULO 1: The Split & Template Engine (Algoritmo Biomecánico Determinista)
// ============================================================================

function calculateSplitTemplate(daysPerWeek: number): DaySplitPlan[] {
  const count = Math.min(6, Math.max(2, Number(daysPerWeek) || 4));
  const plan: DaySplitPlan[] = [];

  for (let i = 0; i < 7; i++) {
    plan.push({
      dayIndex: i,
      isRest: true,
      dayTitle: "Descanso",
      summary: "Día programado para recuperación y adaptación neuromuscular.",
      slots: []
    });
  }

  if (count === 2) {
    // 2 días: Lunes (0) y Jueves (3) - Full Body A y B
    plan[0] = {
      dayIndex: 0,
      isRest: false,
      dayTitle: "Cuerpo completo y fuerza",
      summary: "Patrones primarios de empuje, tracción y pierna dominante de rodilla.",
      slots: [
        { slotNumber: 1, category: "upperPush", roleName: "Empuje compuesto", defaultSets: 3, defaultRestSeconds: 90 },
        { slotNumber: 2, category: "upperPull", roleName: "Tracción de espalda", defaultSets: 3, defaultRestSeconds: 90 },
        { slotNumber: 3, category: "lowerKneeDominant", roleName: "Dominante de rodilla", defaultSets: 3, defaultRestSeconds: 90 },
        { slotNumber: 4, category: "coreStability", roleName: "Estabilidad de core", defaultSets: 3, defaultRestSeconds: 60 }
      ]
    };
    plan[3] = {
      dayIndex: 3,
      isRest: false,
      dayTitle: "Cuerpo completo y acondicionamiento",
      summary: "Cadena posterior, hombros y resistencia metabólica.",
      slots: [
        { slotNumber: 1, category: "lowerPosteriorChain", roleName: "Cadena posterior", defaultSets: 3, defaultRestSeconds: 90 },
        { slotNumber: 2, category: "upperPush", roleName: "Empuje de hombros/tríceps", defaultSets: 3, defaultRestSeconds: 90 },
        { slotNumber: 3, category: "upperPull", roleName: "Tracción escapular", defaultSets: 3, defaultRestSeconds: 90 },
        { slotNumber: 4, category: "cardioMetabolic", roleName: "Finisher metabólico", defaultSets: 3, defaultRestSeconds: 60 }
      ]
    };
  } else if (count === 3) {
    // 3 días: Lunes (0), Miércoles (2), Viernes (4)
    plan[0] = {
      dayIndex: 0,
      isRest: false,
      dayTitle: "Torso y empuje",
      summary: "Énfasis en pectoral, deltoides y flexores de rodilla.",
      slots: [
        { slotNumber: 1, category: "upperPush", roleName: "Empuje horizontal", defaultSets: 3, defaultRestSeconds: 90 },
        { slotNumber: 2, category: "upperPull", roleName: "Tracción alta", defaultSets: 3, defaultRestSeconds: 90 },
        { slotNumber: 3, category: "lowerKneeDominant", roleName: "Sentadilla o zancada", defaultSets: 3, defaultRestSeconds: 90 },
        { slotNumber: 4, category: "coreStability", roleName: "Plancha o estabilidad", defaultSets: 3, defaultRestSeconds: 60 }
      ]
    };
    plan[2] = {
      dayIndex: 2,
      isRest: false,
      dayTitle: "Pierna y glúteo",
      summary: "Trabajo equilibrado de cuádriceps, glúteos e isquiotibiales.",
      slots: [
        { slotNumber: 1, category: "lowerKneeDominant", roleName: "Pierna principal", defaultSets: 4, defaultRestSeconds: 90 },
        { slotNumber: 2, category: "lowerPosteriorChain", roleName: "Cadena posterior", defaultSets: 3, defaultRestSeconds: 90 },
        { slotNumber: 3, category: "upperPull", roleName: "Remo o dorsal de apoyo", defaultSets: 3, defaultRestSeconds: 90 },
        { slotNumber: 4, category: "coreStability", roleName: "Core antirrotación", defaultSets: 3, defaultRestSeconds: 60 }
      ]
    };
    plan[4] = {
      dayIndex: 4,
      isRest: false,
      dayTitle: "Tracción y core",
      summary: "Espalda, hombros posteriores y acondicionamiento.",
      slots: [
        { slotNumber: 1, category: "upperPull", roleName: "Tracción principal", defaultSets: 3, defaultRestSeconds: 90 },
        { slotNumber: 2, category: "upperPush", roleName: "Empuje de apoyo", defaultSets: 3, defaultRestSeconds: 90 },
        { slotNumber: 3, category: "lowerPosteriorChain", roleName: "Glúteos/isquios", defaultSets: 3, defaultRestSeconds: 90 },
        { slotNumber: 4, category: "cardioMetabolic", roleName: "Finisher metabólico", defaultSets: 3, defaultRestSeconds: 60 }
      ]
    };
  } else if (count === 4) {
    // 4 días: Lunes (0 Torso A), Martes (1 Pierna A), Jueves (3 Torso B), Viernes (4 Pierna B)
    plan[0] = {
      dayIndex: 0,
      isRest: false,
      dayTitle: "Torso y empuje",
      summary: "Pectoral, espalda alta y deltoides.",
      slots: [
        { slotNumber: 1, category: "upperPush", roleName: "Empuje horizontal", defaultSets: 3, defaultRestSeconds: 90 },
        { slotNumber: 2, category: "upperPull", roleName: "Tracción horizontal", defaultSets: 3, defaultRestSeconds: 90 },
        { slotNumber: 3, category: "upperPush", roleName: "Deltoides/tríceps", defaultSets: 3, defaultRestSeconds: 75 },
        { slotNumber: 4, category: "coreStability", roleName: "Core anterior", defaultSets: 3, defaultRestSeconds: 60 }
      ]
    };
    plan[1] = {
      dayIndex: 1,
      isRest: false,
      dayTitle: "Pierna y glúteo",
      summary: "Dominante de rodilla y glúteo medio.",
      slots: [
        { slotNumber: 1, category: "lowerKneeDominant", roleName: "Cuádriceps principal", defaultSets: 4, defaultRestSeconds: 90 },
        { slotNumber: 2, category: "lowerPosteriorChain", roleName: "Hip thrust / puente", defaultSets: 3, defaultRestSeconds: 90 },
        { slotNumber: 3, category: "lowerKneeDominant", roleName: "Zancada o unilateral", defaultSets: 3, defaultRestSeconds: 75 },
        { slotNumber: 4, category: "cardioMetabolic", roleName: "Metabólico de pierna", defaultSets: 3, defaultRestSeconds: 60 }
      ]
    };
    plan[3] = {
      dayIndex: 3,
      isRest: false,
      dayTitle: "Tracción y core",
      summary: "Dorsales, bíceps y deltoides posterior.",
      slots: [
        { slotNumber: 1, category: "upperPull", roleName: "Tracción vertical/remo", defaultSets: 3, defaultRestSeconds: 90 },
        { slotNumber: 2, category: "upperPush", roleName: "Empuje vertical", defaultSets: 3, defaultRestSeconds: 90 },
        { slotNumber: 3, category: "upperPull", roleName: "Bíceps / escapular", defaultSets: 3, defaultRestSeconds: 75 },
        { slotNumber: 4, category: "coreStability", roleName: "Core oblicuos", defaultSets: 3, defaultRestSeconds: 60 }
      ]
    };
    plan[4] = {
      dayIndex: 4,
      isRest: false,
      dayTitle: "Cuerpo completo y fuerza",
      summary: "Cadena posterior, femoral y densidad metabólica.",
      slots: [
        { slotNumber: 1, category: "lowerPosteriorChain", roleName: "Peso muerto / isquios", defaultSets: 4, defaultRestSeconds: 90 },
        { slotNumber: 2, category: "lowerKneeDominant", roleName: "Sentadilla controlada", defaultSets: 3, defaultRestSeconds: 90 },
        { slotNumber: 3, category: "upperPush", roleName: "Empuje accesorios", defaultSets: 3, defaultRestSeconds: 75 },
        { slotNumber: 4, category: "cardioMetabolic", roleName: "Finisher semanal", defaultSets: 3, defaultRestSeconds: 60 }
      ]
    };
  } else {
    // 5 o 6 días: Estructura Push / Pull / Legs
    const trainingDays = count === 5 ? [0, 1, 2, 4, 5] : [0, 1, 2, 3, 4, 5];
    const titles = [
      "Torso y empuje",
      "Tracción y espalda",
      "Pierna y glúteo",
      "Torso y brazos",
      "Cuerpo completo y fuerza",
      "Acondicionamiento y core"
    ];

    trainingDays.forEach((dIdx, listPos) => {
      let slots: SlotDefinition[] = [];
      if (listPos % 3 === 0) {
        // Empuje
        slots = [
          { slotNumber: 1, category: "upperPush", roleName: "Empuje principal", defaultSets: 3, defaultRestSeconds: 90 },
          { slotNumber: 2, category: "upperPush", roleName: "Hombros", defaultSets: 3, defaultRestSeconds: 75 },
          { slotNumber: 3, category: "coreStability", roleName: "Core anterior", defaultSets: 3, defaultRestSeconds: 60 },
          { slotNumber: 4, category: "cardioMetabolic", roleName: "Metabólico", defaultSets: 3, defaultRestSeconds: 60 }
        ];
      } else if (listPos % 3 === 1) {
        // Tracción
        slots = [
          { slotNumber: 1, category: "upperPull", roleName: "Dorsales", defaultSets: 3, defaultRestSeconds: 90 },
          { slotNumber: 2, category: "upperPull", roleName: "Bíceps / posterior", defaultSets: 3, defaultRestSeconds: 75 },
          { slotNumber: 3, category: "lowerPosteriorChain", roleName: "Isquiotibiales", defaultSets: 3, defaultRestSeconds: 75 },
          { slotNumber: 4, category: "coreStability", roleName: "Core posterior", defaultSets: 3, defaultRestSeconds: 60 }
        ];
      } else {
        // Pierna
        slots = [
          { slotNumber: 1, category: "lowerKneeDominant", roleName: "Cuádriceps", defaultSets: 4, defaultRestSeconds: 90 },
          { slotNumber: 2, category: "lowerPosteriorChain", roleName: "Glúteos", defaultSets: 3, defaultRestSeconds: 90 },
          { slotNumber: 3, category: "lowerKneeDominant", roleName: "Unilateral", defaultSets: 3, defaultRestSeconds: 75 },
          { slotNumber: 4, category: "coreStability", roleName: "Core", defaultSets: 3, defaultRestSeconds: 60 }
        ];
      }

      plan[dIdx] = {
        dayIndex: dIdx,
        isRest: false,
        dayTitle: titles[listPos % titles.length],
        summary: "Sesión enfocada en estímulo mecánico y progresión de fuerza.",
        slots
      };
    });
  }

  return plan;
}

// ============================================================================
// MÓDULO 2: The Context Pruner (Poda Quirúrgica de Candidatos)
// ============================================================================

function pruneExerciseCatalog(
  catalog: CatalogExercise[],
  profile: UserProfileInput
): Record<ExerciseCategory, CatalogExercise[]> {
  const isOnlyBodyweight =
    profile.trainingEnvironment === "bodyweightHome" ||
    (Array.isArray(profile.availableEquipment) &&
      profile.availableEquipment.some((eq) =>
        eq.toLowerCase().includes("peso corporal") || eq.toLowerCase().includes("sin material")
      ));

  const isSilent = Boolean(profile.isSilentMode);

  const filtered = catalog.filter((item) => {
    // 1. Filtro de equipamiento
    if (isOnlyBodyweight) {
      if (item.homeEquipment !== "bodyweight" && item.homeEquipment !== "chair_box") {
        return false;
      }
    }

    // 2. Filtro de pisos silenciosos (sin saltos de impacto)
    if (isSilent && !item.isSilentApartmentFriendly) {
      return false;
    }

    return true;
  });

  const categories: ExerciseCategory[] = [
    "upperPush",
    "upperPull",
    "lowerKneeDominant",
    "lowerPosteriorChain",
    "coreStability",
    "cardioMetabolic"
  ];

  const grouped: Record<ExerciseCategory, CatalogExercise[]> = {
    upperPush: [],
    upperPull: [],
    lowerKneeDominant: [],
    lowerPosteriorChain: [],
    coreStability: [],
    cardioMetabolic: []
  };

  for (const cat of categories) {
    const itemsInCat = filtered.filter((ex) => ex.category === cat);
    // Si el filtro dejó una categoría vacía, recurre al catálogo general de esa categoría
    grouped[cat] = itemsInCat.length > 0 ? itemsInCat : catalog.filter((ex) => ex.category === cat);
  }

  return grouped;
}

// ============================================================================
// MÓDULO 3: El Guionista Gemini 2.5 Flash (Inferencia Estructurada Mínima)
// ============================================================================

const scriptOutputSchema = {
  type: Type.ARRAY,
  items: {
    type: Type.OBJECT,
    properties: {
      dayIndex: { type: Type.INTEGER },
      slotNumber: { type: Type.INTEGER },
      exerciseId: { type: Type.STRING },
      sets: { type: Type.INTEGER },
      repsOrSeconds: { type: Type.INTEGER },
      restSeconds: { type: Type.INTEGER },
      coachTip: { type: Type.STRING }
    },
    required: ["dayIndex", "slotNumber", "exerciseId", "sets", "repsOrSeconds", "restSeconds", "coachTip"]
  }
};

interface ScriptSlotOutput {
  dayIndex: number;
  slotNumber: number;
  exerciseId: string;
  sets: number;
  repsOrSeconds: number;
  restSeconds: number;
  coachTip: string;
}

// ============================================================================
// MÓDULO 4: The Biomechanical Assembler & Hydrator (Post-procesador)
// ============================================================================

function assembleAndHydrateWorkoutPlan(
  rawScript: ScriptSlotOutput[],
  splitPlan: DaySplitPlan[],
  catalogMap: Map<string, CatalogExercise>,
  prunedGrouped: Record<ExerciseCategory, CatalogExercise[]>,
  profile: UserProfileInput
): any {
  const userWeight = Number(profile.currentWeight) || 75.0;
  const isOnlyBw =
    profile.trainingEnvironment === "bodyweightHome" ||
    (Array.isArray(profile.availableEquipment) &&
      profile.availableEquipment.some((eq) =>
        eq.toLowerCase().includes("peso corporal")
      ));

  let trainingDaysAssigned = 0;

  const daysResult = splitPlan.map((dayTemplate, i) => {
    const meta = DAYS_METADATA[i];

    if (dayTemplate.isRest) {
      return {
        id: meta.id,
        dayOfWeekLetter: meta.letter,
        dayOfWeekName: meta.name,
        dayNumberInPlan: null,
        title: "Descanso",
        summary: dayTemplate.summary,
        targetMinutes: 0,
        targetCalories: 0,
        muscleGroups: [],
        status: "Descanso",
        exercises: []
      };
    }

    trainingDaysAssigned++;
    const daySlots = rawScript.filter((s) => s.dayIndex === dayTemplate.dayIndex);
    const exercisesForDay: any[] = [];
    const muscleGroupsSet = new Set<string>();

    let totalWorkSeconds = 0;
    let totalRestSeconds = 0;

    for (const slotDef of dayTemplate.slots) {
      const generatedSlot = daySlots.find((s) => s.slotNumber === slotDef.slotNumber);
      let chosenExercise: CatalogExercise | undefined;

      if (generatedSlot && catalogMap.has(generatedSlot.exerciseId)) {
        chosenExercise = catalogMap.get(generatedSlot.exerciseId);
      }

      // Fallback seguro inmediato si Gemini alucinó un ID no existente
      if (!chosenExercise) {
        const fallbackCandidates = prunedGrouped[slotDef.category];
        chosenExercise = fallbackCandidates[0] || CANONICAL_CATALOG[0];
      }

      muscleGroupsSet.add(chosenExercise.primaryMuscle);

      const setsCount = generatedSlot?.sets || slotDef.defaultSets;
      const repsOrSecs = generatedSlot?.repsOrSeconds || (slotDef.category === "coreStability" ? 30 : 10);
      const restSecs = generatedSlot?.restSeconds || slotDef.defaultRestSeconds;
      const coachTip =
        generatedSlot?.coachTip ||
        chosenExercise.technicalCues[0] ||
        "Controla la fase excéntrica y mantén el abdomen firme.";

      const isTimed =
        chosenExercise.id.includes("plank") ||
        chosenExercise.id.includes("wall_sit") ||
        chosenExercise.id.includes("hold") ||
        chosenExercise.category === "coreStability";

      const isUnilateral =
        chosenExercise.id.includes("lunge") ||
        chosenExercise.id.includes("step_up") ||
        chosenExercise.id.includes("single_leg") ||
        chosenExercise.id.includes("unilateral");

      const metricUnit = isTimed ? "seconds" : isUnilateral ? "repsPerSide" : "reps";
      const isBw = isOnlyBw || chosenExercise.homeEquipment === "bodyweight" || chosenExercise.homeEquipment === "chair_box";
      const equipmentType = isBw ? "bodyweight" : "dumbbells";
      const targetValueText = isBw ? "Corporal" : "12 kg";

      const setsArray = [];
      for (let s = 1; s <= setsCount; s++) {
        setsArray.push({
          id: `${chosenExercise.id}_s${s}`,
          setNumber: s,
          targetKilos: isBw ? 0 : 12.0,
          targetReps: repsOrSecs,
          actualKilos: null,
          actualReps: null,
          isCompleted: false,
          restSeconds: restSecs
        });
      }

      totalWorkSeconds += setsCount * 40; // 40s promedio por serie
      totalRestSeconds += setsCount * restSecs;

      exercisesForDay.push({
        id: chosenExercise.id,
        name: chosenExercise.displayName,
        summary: chosenExercise.technicalCues.slice(0, 2).join(" · "),
        targetValueText,
        coachTip,
        isCompleted: false,
        metricUnit,
        equipmentType,
        sets: setsArray
      });
    }

    // Fórmulas físicas deterministas
    const targetMinutes = Math.max(15, Math.round((totalWorkSeconds + totalRestSeconds) / 60));
    const met = dayTemplate.dayTitle.includes("acondicionamiento") ? 7.5 : 6.0;
    const targetCalories = Math.round((targetMinutes * (met * 3.5 * userWeight)) / 200);

    return {
      id: meta.id,
      dayOfWeekLetter: meta.letter,
      dayOfWeekName: meta.name,
      dayNumberInPlan: trainingDaysAssigned,
      title: dayTemplate.dayTitle,
      summary: dayTemplate.summary,
      targetMinutes,
      targetCalories,
      muscleGroups: Array.from(muscleGroupsSet),
      status: "Plan",
      exercises: exercisesForDay
    };
  });

  return {
    id: `plan_${Date.now()}`,
    title: `Semana de ${profile.primaryGoal || "Pérdida de Grasa y Definición"}`,
    weekNumber: 1,
    createdAt: new Date().toISOString(),
    days: daysResult
  };
}

// ============================================================================
// ENDPOINT PRINCIPAL: generateWorkoutPlan
// ============================================================================

export const generateWorkoutPlan = onCall(
  {
    region: "europe-west1",
    cors: true,
    secrets: ["GEMINI_API_KEY"],
    timeoutSeconds: 60,
    memory: "512MiB"
  },
  async (request: CallableRequest<any>) => {
    if (!request.auth) {
      throw new HttpsError("unauthenticated", "Debes iniciar sesión para generar tu plan.");
    }

    const uid = request.auth.uid;
    const profile: UserProfileInput = request.data?.userProfile || {};

    const apiKey = process.env.GEMINI_API_KEY;
    if (!apiKey) {
      throw new HttpsError("internal", "GEMINI_API_KEY no configurada en el servidor.");
    }

    // 1. Módulo 1: Generación de la plantilla esquelética
    const splitPlan = calculateSplitTemplate(profile.daysPerWeek || 4);

    // 2. Módulo 2: Poda de catálogo según entorno, material y silencio
    const prunedGrouped = pruneExerciseCatalog(CANONICAL_CATALOG, profile);
    const catalogMap = new Map<string, CatalogExercise>();
    CANONICAL_CATALOG.forEach((item) => catalogMap.set(item.id, item));

    // Construir tabla ultracompacta para el prompt
    let tablePrompt = "TABLA DE CANDIDATOS PERMITIDOS POR RANURA:\n";
    const trainingDays = splitPlan.filter((d) => !d.isRest);

    for (const d of trainingDays) {
      tablePrompt += `\n[Día ${d.dayIndex + 1}: ${d.dayTitle}]\n`;
      for (const slot of d.slots) {
        const candidates = prunedGrouped[slot.category].slice(0, 4);
        const candidateList = candidates.map((c) => `${c.id} (${c.displayName})`).join(", ");
        tablePrompt += `- Ranura ${slot.slotNumber} [${slot.category}]: ${candidateList}\n`;
      }
    }

    // 3. Módulo 3: Invocación enfocada a Gemini 2.5 Flash
    const ai = new GoogleGenAI({ apiKey });

    const systemInstruction = `Eres el Guionista Técnico Biomecánico de PesoCoach. Tu única función es rellenar las ranuras de entrenamiento preestablecidas para una sesión en casa o gimnasio seleccionando EXCLUSIVAMENTE identificadores 'exerciseId' de la tabla de candidatos provista.

REGLAS INNEGOCIABLES:
1. PROHIBIDO inventar identificadores. Selecciona exclusivamente de los candidatos asignados a cada ranura en el prompt.
2. Por cada ranura prescribe:
   - 'sets': 3 o 4 series.
   - 'repsOrSeconds': número entero coherente (8-15 reps para ejercicios dinámicos, 30-45s para planchas/isométricos).
   - 'restSeconds': 60 a 90 segundos.
   - 'coachTip': una sola frase técnica concisa en español (tú) sobre la alineación o el tempo de ejecución. Cero relleno motivacional.
3. Devuelve estrictamente el array JSON según el esquema.`;

    const userPrompt = `Usuario: ${profile.experienceLevel || "Intermedio"}, Objetivo: ${profile.primaryGoal || "Perder grasa"}, Peso: ${profile.currentWeight || 75} kg.

${tablePrompt}

Genera la selección óptima de ejercicios para cada ranura.`;

    let rawScript: ScriptSlotOutput[] = [];
    try {
      const response = await ai.models.generateContent({
        model: "gemini-2.5-flash",
        contents: userPrompt,
        config: {
          systemInstruction,
          responseMimeType: "application/json",
          responseSchema: scriptOutputSchema,
          temperature: 0.2
        }
      });

      const responseText = response.text;
      if (responseText) {
        rawScript = JSON.parse(responseText);
      }
    } catch (llmError: any) {
      console.warn("Aviso: Gemini API no disponible o cuota agotada. Conmutando a ensamblaje algorítmico determinista con catálogo canónico:", llmError.message);
      rawScript = [];
    }

    try {
      // 4. Módulo 4: Ensamblaje determinista, hidratación de catálogo y fórmulas físicas
      const finalizedPlan = assembleAndHydrateWorkoutPlan(
        rawScript,
        splitPlan,
        catalogMap,
        prunedGrouped,
        profile
      );

      // 5. Persistencia en Cloud Firestore bajo users/{uid}/plans/{planId}
      const planRef = db.collection("users").doc(uid).collection("plans").doc(finalizedPlan.id);
      await planRef.set(finalizedPlan);

      // 6. Actualización del puntero del plan activo
      await db.collection("users").doc(uid).set(
        {
          currentPlanId: finalizedPlan.id,
          updatedAt: finalizedPlan.createdAt
        },
        { merge: true }
      );

      return { success: true, plan: finalizedPlan };
    } catch (error: any) {
      console.error("Error generando plan adaptativo:", error);
      if (error instanceof HttpsError) {
        throw error;
      }
      throw new HttpsError("internal", error.message || "Error al procesar el plan con el Guionista IA.");
    }
  }
);

interface StoredNotificationSettings {
  enabled?: boolean;
  reminderTime?: string;
  timezone?: string;
  trainingDaysOnly?: boolean;
  fcmToken?: string;
  lastNotifiedDate?: string;
}

interface StoredPlanDay {
  id?: string;
  name?: string;
  dayName?: string;
  focus?: string;
  title?: string;
  status?: string;
  isRestDay?: boolean;
  estimatedMinutes?: number;
  exercises?: unknown[];
}

function getLocalClockInfo(now: Date, timeZone: string): {
  dateKey: string;
  minutesOfDay: number;
  weekdayIndex: number; // 0 = Lunes ... 6 = Domingo
} {
  let safeTimeZone = "Europe/Madrid";
  try {
    Intl.DateTimeFormat("en-CA", { timeZone }).format(now);
    safeTimeZone = timeZone;
  } catch {
    safeTimeZone = "Europe/Madrid";
  }

  const formatter = new Intl.DateTimeFormat("en-CA", {
    timeZone: safeTimeZone,
    year: "numeric",
    month: "2-digit",
    day: "2-digit",
    hour: "2-digit",
    minute: "2-digit",
    weekday: "short",
    hour12: false
  });

  const parts = formatter.formatToParts(now);
  const getPart = (type: string) => parts.find((p) => p.type === type)?.value || "";
  const year = getPart("year");
  const month = getPart("month");
  const day = getPart("day");
  const hour = Number(getPart("hour")) % 24;
  const minute = Number(getPart("minute"));
  const weekdayShort = getPart("weekday").toLowerCase();

  const weekdayMap: Record<string, number> = {
    mon: 0,
    tue: 1,
    wed: 2,
    thu: 3,
    fri: 4,
    sat: 5,
    sun: 6
  };

  return {
    dateKey: `${year}-${month}-${day}`,
    minutesOfDay: hour * 60 + minute,
    weekdayIndex: weekdayMap[weekdayShort] ?? 0
  };
}

function parseReminderMinutes(reminderTime: string): number | null {
  const match = /^([01]\d|2[0-3]):([0-5]\d)$/.exec(reminderTime);
  if (!match) return null;
  return Number(match[1]) * 60 + Number(match[2]);
}

/**
 * Cloud Function programada: evalúa cada 15 minutos qué usuarios tienen
 * activados los recordatorios diarios por FCM y envía la notificación push
 * personalizada según el entrenamiento que les toca hoy en su plan activo.
 */
export const sendDailyWorkoutReminders = onSchedule(
  {
    schedule: "every 15 minutes",
    region: "europe-west1",
    memory: "256MiB",
    timeoutSeconds: 60
  },
  async () => {
    const now = new Date();
    const snapshot = await appDb
      .collectionGroup("notificationSettings")
      .where("enabled", "==", true)
      .get();

    if (snapshot.empty) {
      return;
    }

    const messaging = admin.messaging();

    await Promise.all(
      snapshot.docs.map(async (docSnap) => {
        const settings = docSnap.data() as StoredNotificationSettings;
        const fcmToken = settings.fcmToken?.trim();
        const reminderTime = settings.reminderTime?.trim();
        if (!fcmToken || !reminderTime) {
          return;
        }

        const targetMinutes = parseReminderMinutes(reminderTime);
        if (targetMinutes === null) {
          return;
        }

        const clock = getLocalClockInfo(now, settings.timezone || "Europe/Madrid");
        if (settings.lastNotifiedDate === clock.dateKey) {
          return;
        }

        const delta = clock.minutesOfDay - targetMinutes;
        if (delta < 0 || delta >= 15) {
          return;
        }

        const userDocRef = docSnap.ref.parent.parent;
        if (!userDocRef) {
          return;
        }

        const userSnap = await userDocRef.get();
        const userData = userSnap.data() as { currentPlanId?: string; name?: string } | undefined;
        let workoutTitle = "Tu sesión de hoy";
        let workoutMinutes = 35;
        let isRestDay = false;
        let isCompleted = false;

        if (userData?.currentPlanId) {
          const planSnap = await userDocRef
            .collection("plans")
            .doc(userData.currentPlanId)
            .get();
          const planData = planSnap.data() as { days?: StoredPlanDay[] } | undefined;
          const todayMeta = DAYS_METADATA[clock.weekdayIndex];
          const todayDay =
            planData?.days?.find((d) => d.id === todayMeta.id) ||
            planData?.days?.[clock.weekdayIndex];

          if (todayDay) {
            const normalizedStatus = (todayDay.status || "").toLowerCase();
            isRestDay =
              Boolean(todayDay.isRestDay) ||
              normalizedStatus === "descanso" ||
              !todayDay.exercises ||
              todayDay.exercises.length === 0;
            isCompleted = normalizedStatus === "hecho";
            workoutTitle = todayDay.focus || todayDay.title || workoutTitle;
            workoutMinutes = todayDay.estimatedMinutes || workoutMinutes;
          }
        }

        if (isCompleted) {
          return;
        }
        if (settings.trainingDaysOnly !== false && isRestDay) {
          return;
        }

        const title = isRestDay
          ? "PesoCoach · Día de recuperación activa"
          : `Hora de entrenar: ${workoutTitle}`;
        const body = isRestDay
          ? "Hoy toca descanso activo. Mantén tu racha con movilidad suave e hidratación."
          : `Tu sesión de ${workoutMinutes} min está lista. Abre PesoCoach para comenzar.`;

        try {
          await messaging.send({
            token: fcmToken,
            notification: { title, body },
            data: {
              type: "daily_workout_reminder",
              dateKey: clock.dateKey,
              workoutTitle,
              url: "/"
            },
            webpush: {
              notification: {
                title,
                body,
                tag: `pesocoach-daily-${clock.dateKey}`,
                renotify: false
              },
              fcmOptions: {
                link: "/"
              }
            }
          });

          await docSnap.ref.set(
            {
              lastNotifiedDate: clock.dateKey,
              updatedAt: new Date().toISOString()
            },
            { merge: true }
          );
        } catch (sendError: any) {
          const code = sendError?.code || "";
          if (
            code === "messaging/registration-token-not-registered" ||
            code === "messaging/invalid-registration-token"
          ) {
            await docSnap.ref.set(
              {
                fcmToken: admin.firestore.FieldValue.delete(),
                updatedAt: new Date().toISOString()
              },
              { merge: true }
            );
          } else {
            console.error(`Error enviando recordatorio FCM a ${userDocRef.id}:`, sendError);
          }
        }
      })
    );
  }
);

