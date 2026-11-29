import express from 'express';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { GoogleGenAI, ThinkingLevel, Type } from '@google/genai';
import {
  CANONICAL_CATALOG,
  CatalogExercise,
  ExerciseCategory,
} from './functions/src/catalogData';

const __filename = fileURLToPath(import.meta.url);
const __dirname = path.dirname(__filename);

const DAYS_METADATA = [
  { id: 'day_lunes', letter: 'L', name: 'Lunes', jsDay: 1 },
  { id: 'day_martes', letter: 'M', name: 'Martes', jsDay: 2 },
  { id: 'day_miercoles', letter: 'X', name: 'Miércoles', jsDay: 3 },
  { id: 'day_jueves', letter: 'J', name: 'Jueves', jsDay: 4 },
  { id: 'day_viernes', letter: 'V', name: 'Viernes', jsDay: 5 },
  { id: 'day_sabado', letter: 'S', name: 'Sábado', jsDay: 6 },
  { id: 'day_domingo', letter: 'D', name: 'Domingo', jsDay: 0 },
];

interface UserProfileInput {
  primaryGoal?: string;
  experienceLevel?: string;
  currentWeight?: number;
  targetWeight?: number;
  heightCm?: number;
  age?: number;
  daysPerWeek?: number;
  availableEquipment?: string[];
  trainingEnvironment?: 'bodyweightHome' | 'equipmentHome' | 'gym';
  isSilentMode?: boolean;
}

interface SlotDefinition {
  slotNumber: number;
  category: ExerciseCategory;
  roleName: string;
  defaultSets: number;
  defaultRestSeconds: number;
  supersetGroup?: string;
}

interface DaySplitPlan {
  dayIndex: number;
  isRest: boolean;
  dayTitle: string;
  summary: string;
  slots: SlotDefinition[];
}

interface ScriptSlotOutput {
  dayIndex: number;
  slotNumber: number;
  exerciseId: string;
  sets: number;
  repsOrSeconds: number;
  restSeconds: number;
  coachTip: string;
}

function calculateSplitTemplate(daysPerWeek: number): DaySplitPlan[] {
  const count = Math.min(6, Math.max(2, Number(daysPerWeek) || 4));
  const plan: DaySplitPlan[] = [];

  for (let i = 0; i < 7; i++) {
    plan.push({
      dayIndex: i,
      isRest: true,
      dayTitle: 'Descanso',
      summary: 'Día programado para recuperación y adaptación neuromuscular.',
      slots: [],
    });
  }

  if (count === 2) {
    plan[0] = {
      dayIndex: 0,
      isRest: false,
      dayTitle: 'Cuerpo completo y fuerza',
      summary: 'Patrones primarios de empuje, tracción y pierna dominante de rodilla.',
      slots: [
        { slotNumber: 1, category: 'upperPush', roleName: 'Empuje compuesto', defaultSets: 3, defaultRestSeconds: 90, supersetGroup: 'A' },
        { slotNumber: 2, category: 'upperPull', roleName: 'Tracción de espalda', defaultSets: 3, defaultRestSeconds: 90, supersetGroup: 'A' },
        { slotNumber: 3, category: 'lowerKneeDominant', roleName: 'Dominante de rodilla', defaultSets: 3, defaultRestSeconds: 90, supersetGroup: 'B' },
        { slotNumber: 4, category: 'coreStability', roleName: 'Estabilidad de core', defaultSets: 3, defaultRestSeconds: 60, supersetGroup: 'B' },
      ],
    };
    plan[3] = {
      dayIndex: 3,
      isRest: false,
      dayTitle: 'Cuerpo completo y acondicionamiento',
      summary: 'Cadena posterior, hombros y resistencia metabólica.',
      slots: [
        { slotNumber: 1, category: 'lowerPosteriorChain', roleName: 'Cadena posterior', defaultSets: 3, defaultRestSeconds: 90, supersetGroup: 'A' },
        { slotNumber: 2, category: 'upperPush', roleName: 'Empuje de hombros/tríceps', defaultSets: 3, defaultRestSeconds: 90, supersetGroup: 'A' },
        { slotNumber: 3, category: 'upperPull', roleName: 'Tracción escapular', defaultSets: 3, defaultRestSeconds: 90, supersetGroup: 'B' },
        { slotNumber: 4, category: 'cardioMetabolic', roleName: 'Finisher metabólico', defaultSets: 3, defaultRestSeconds: 60, supersetGroup: 'B' },
      ],
    };
  } else if (count === 3) {
    plan[0] = {
      dayIndex: 0,
      isRest: false,
      dayTitle: 'Torso y empuje',
      summary: 'Énfasis en pectoral, deltoides y flexores de rodilla.',
      slots: [
        { slotNumber: 1, category: 'upperPush', roleName: 'Empuje horizontal', defaultSets: 3, defaultRestSeconds: 90, supersetGroup: 'A' },
        { slotNumber: 2, category: 'upperPull', roleName: 'Tracción alta', defaultSets: 3, defaultRestSeconds: 90, supersetGroup: 'A' },
        { slotNumber: 3, category: 'lowerKneeDominant', roleName: 'Sentadilla o zancada', defaultSets: 3, defaultRestSeconds: 90, supersetGroup: 'B' },
        { slotNumber: 4, category: 'coreStability', roleName: 'Plancha o estabilidad', defaultSets: 3, defaultRestSeconds: 60, supersetGroup: 'B' },
      ],
    };
    plan[2] = {
      dayIndex: 2,
      isRest: false,
      dayTitle: 'Pierna y glúteo',
      summary: 'Trabajo equilibrado de cuádriceps, glúteos e isquiotibiales.',
      slots: [
        { slotNumber: 1, category: 'lowerKneeDominant', roleName: 'Pierna principal', defaultSets: 4, defaultRestSeconds: 90, supersetGroup: 'A' },
        { slotNumber: 2, category: 'lowerPosteriorChain', roleName: 'Cadena posterior', defaultSets: 3, defaultRestSeconds: 90, supersetGroup: 'A' },
        { slotNumber: 3, category: 'upperPull', roleName: 'Remo o dorsal de apoyo', defaultSets: 3, defaultRestSeconds: 90, supersetGroup: 'B' },
        { slotNumber: 4, category: 'coreStability', roleName: 'Core antirrotación', defaultSets: 3, defaultRestSeconds: 60, supersetGroup: 'B' },
      ],
    };
    plan[4] = {
      dayIndex: 4,
      isRest: false,
      dayTitle: 'Tracción y core',
      summary: 'Espalda, hombros posteriores y acondicionamiento.',
      slots: [
        { slotNumber: 1, category: 'upperPull', roleName: 'Tracción principal', defaultSets: 3, defaultRestSeconds: 90, supersetGroup: 'A' },
        { slotNumber: 2, category: 'upperPush', roleName: 'Empuje de apoyo', defaultSets: 3, defaultRestSeconds: 90, supersetGroup: 'A' },
        { slotNumber: 3, category: 'lowerPosteriorChain', roleName: 'Glúteos/isquios', defaultSets: 3, defaultRestSeconds: 90, supersetGroup: 'B' },
        { slotNumber: 4, category: 'cardioMetabolic', roleName: 'Finisher metabólico', defaultSets: 3, defaultRestSeconds: 60, supersetGroup: 'B' },
      ],
    };
  } else if (count === 4) {
    plan[0] = {
      dayIndex: 0,
      isRest: false,
      dayTitle: 'Torso y empuje',
      summary: 'Pectoral, espalda alta y deltoides con series intercaladas antagonistas.',
      slots: [
        { slotNumber: 1, category: 'upperPush', roleName: 'Empuje horizontal', defaultSets: 3, defaultRestSeconds: 90, supersetGroup: 'A' },
        { slotNumber: 2, category: 'upperPull', roleName: 'Tracción horizontal', defaultSets: 3, defaultRestSeconds: 90, supersetGroup: 'A' },
        { slotNumber: 3, category: 'upperPush', roleName: 'Deltoides/tríceps', defaultSets: 3, defaultRestSeconds: 75, supersetGroup: 'B' },
        { slotNumber: 4, category: 'coreStability', roleName: 'Core anterior', defaultSets: 3, defaultRestSeconds: 60, supersetGroup: 'B' },
      ],
    };
    plan[1] = {
      dayIndex: 1,
      isRest: false,
      dayTitle: 'Pierna y glúteo',
      summary: 'Dominante de rodilla, cadena posterior y glúteo medio.',
      slots: [
        { slotNumber: 1, category: 'lowerKneeDominant', roleName: 'Cuádriceps principal', defaultSets: 4, defaultRestSeconds: 90, supersetGroup: 'A' },
        { slotNumber: 2, category: 'lowerPosteriorChain', roleName: 'Hip thrust / puente', defaultSets: 3, defaultRestSeconds: 90, supersetGroup: 'A' },
        { slotNumber: 3, category: 'lowerKneeDominant', roleName: 'Zancada o unilateral', defaultSets: 3, defaultRestSeconds: 75, supersetGroup: 'B' },
        { slotNumber: 4, category: 'cardioMetabolic', roleName: 'Metabólico de pierna', defaultSets: 3, defaultRestSeconds: 60, supersetGroup: 'B' },
      ],
    };
    plan[3] = {
      dayIndex: 3,
      isRest: false,
      dayTitle: 'Tracción y core',
      summary: 'Dorsales, bíceps y deltoides posterior.',
      slots: [
        { slotNumber: 1, category: 'upperPull', roleName: 'Tracción vertical/remo', defaultSets: 3, defaultRestSeconds: 90, supersetGroup: 'A' },
        { slotNumber: 2, category: 'upperPush', roleName: 'Empuje vertical', defaultSets: 3, defaultRestSeconds: 90, supersetGroup: 'A' },
        { slotNumber: 3, category: 'upperPull', roleName: 'Bíceps / escapular', defaultSets: 3, defaultRestSeconds: 75, supersetGroup: 'B' },
        { slotNumber: 4, category: 'coreStability', roleName: 'Core oblicuos', defaultSets: 3, defaultRestSeconds: 60, supersetGroup: 'B' },
      ],
    };
    plan[4] = {
      dayIndex: 4,
      isRest: false,
      dayTitle: 'Cuerpo completo y fuerza',
      summary: 'Cadena posterior, femoral y densidad metabólica.',
      slots: [
        { slotNumber: 1, category: 'lowerPosteriorChain', roleName: 'Peso muerto / isquios', defaultSets: 4, defaultRestSeconds: 90, supersetGroup: 'A' },
        { slotNumber: 2, category: 'lowerKneeDominant', roleName: 'Sentadilla controlada', defaultSets: 3, defaultRestSeconds: 90, supersetGroup: 'A' },
        { slotNumber: 3, category: 'upperPush', roleName: 'Empuje accesorios', defaultSets: 3, defaultRestSeconds: 75, supersetGroup: 'B' },
        { slotNumber: 4, category: 'cardioMetabolic', roleName: 'Finisher semanal', defaultSets: 3, defaultRestSeconds: 60, supersetGroup: 'B' },
      ],
    };
  } else {
    const trainingDays = count === 5 ? [0, 1, 2, 4, 5] : [0, 1, 2, 3, 4, 5];
    const titles = [
      'Torso y empuje',
      'Tracción y espalda',
      'Pierna y glúteo',
      'Torso y brazos',
      'Cuerpo completo y fuerza',
      'Acondicionamiento y core',
    ];
    trainingDays.forEach((dIdx, listPos) => {
      let slots: SlotDefinition[];
      if (listPos % 3 === 0) {
        slots = [
          { slotNumber: 1, category: 'upperPush', roleName: 'Empuje principal', defaultSets: 3, defaultRestSeconds: 90, supersetGroup: 'A' },
          { slotNumber: 2, category: 'upperPush', roleName: 'Hombros', defaultSets: 3, defaultRestSeconds: 75, supersetGroup: 'A' },
          { slotNumber: 3, category: 'coreStability', roleName: 'Core anterior', defaultSets: 3, defaultRestSeconds: 60, supersetGroup: 'B' },
          { slotNumber: 4, category: 'cardioMetabolic', roleName: 'Metabólico', defaultSets: 3, defaultRestSeconds: 60, supersetGroup: 'B' },
        ];
      } else if (listPos % 3 === 1) {
        slots = [
          { slotNumber: 1, category: 'upperPull', roleName: 'Dorsales', defaultSets: 3, defaultRestSeconds: 90, supersetGroup: 'A' },
          { slotNumber: 2, category: 'upperPull', roleName: 'Bíceps / posterior', defaultSets: 3, defaultRestSeconds: 75, supersetGroup: 'A' },
          { slotNumber: 3, category: 'lowerPosteriorChain', roleName: 'Isquiotibiales', defaultSets: 3, defaultRestSeconds: 75, supersetGroup: 'B' },
          { slotNumber: 4, category: 'coreStability', roleName: 'Core posterior', defaultSets: 3, defaultRestSeconds: 60, supersetGroup: 'B' },
        ];
      } else {
        slots = [
          { slotNumber: 1, category: 'lowerKneeDominant', roleName: 'Cuádriceps', defaultSets: 4, defaultRestSeconds: 90, supersetGroup: 'A' },
          { slotNumber: 2, category: 'lowerPosteriorChain', roleName: 'Glúteos', defaultSets: 3, defaultRestSeconds: 90, supersetGroup: 'A' },
          { slotNumber: 3, category: 'lowerKneeDominant', roleName: 'Unilateral', defaultSets: 3, defaultRestSeconds: 75, supersetGroup: 'B' },
          { slotNumber: 4, category: 'coreStability', roleName: 'Core', defaultSets: 3, defaultRestSeconds: 60, supersetGroup: 'B' },
        ];
      }
      plan[dIdx] = {
        dayIndex: dIdx,
        isRest: false,
        dayTitle: titles[listPos % titles.length],
        summary: 'Sesión enfocada en estímulo mecánico y progresión de fuerza.',
        slots,
      };
    });
  }

  return plan;
}

function pruneExerciseCatalog(
  catalog: CatalogExercise[],
  profile: UserProfileInput
): Record<ExerciseCategory, CatalogExercise[]> {
  const isOnlyBodyweight =
    profile.trainingEnvironment === 'bodyweightHome' ||
    (Array.isArray(profile.availableEquipment) &&
      profile.availableEquipment.some(
        (eq) =>
          eq.toLowerCase().includes('peso corporal') ||
          eq.toLowerCase().includes('sin material')
      ));

  const isSilent = Boolean(profile.isSilentMode);

  const filtered = catalog.filter((item) => {
    if (isOnlyBodyweight && item.homeEquipment !== 'bodyweight' && item.homeEquipment !== 'chair_box') {
      return false;
    }
    if (isSilent && !item.isSilentApartmentFriendly) {
      return false;
    }
    return true;
  });

  const categories: ExerciseCategory[] = [
    'upperPush',
    'upperPull',
    'lowerKneeDominant',
    'lowerPosteriorChain',
    'coreStability',
    'cardioMetabolic',
  ];

  const grouped = {} as Record<ExerciseCategory, CatalogExercise[]>;
  for (const cat of categories) {
    const itemsInCat = filtered.filter((ex) => ex.category === cat);
    grouped[cat] = itemsInCat.length > 0 ? itemsInCat : catalog.filter((ex) => ex.category === cat);
  }
  return grouped;
}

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
      coachTip: { type: Type.STRING },
    },
    required: [
      'dayIndex',
      'slotNumber',
      'exerciseId',
      'sets',
      'repsOrSeconds',
      'restSeconds',
      'coachTip',
    ],
  },
};

function assembleAndHydrateWorkoutPlan(
  rawScript: ScriptSlotOutput[],
  splitPlan: DaySplitPlan[],
  catalogMap: Map<string, CatalogExercise>,
  prunedGrouped: Record<ExerciseCategory, CatalogExercise[]>,
  profile: UserProfileInput,
  weekNumber: number,
  variant = 0
) {
  const userWeight = Number(profile.currentWeight) || 75.0;
  const isOnlyBw =
    profile.trainingEnvironment === 'bodyweightHome' ||
    (Array.isArray(profile.availableEquipment) &&
      profile.availableEquipment.some((eq) =>
        eq.toLowerCase().includes('peso corporal')
      ));

  const todayJsDay = new Date().getDay();
  let trainingDaysAssigned = 0;

  const daysResult = splitPlan.map((dayTemplate, i) => {
    const meta = DAYS_METADATA[i];
    const isToday = meta.jsDay === todayJsDay;

    if (dayTemplate.isRest) {
      return {
        id: meta.id,
        dayOfWeekLetter: meta.letter,
        dayOfWeekName: meta.name,
        dayNumberInPlan: null,
        title: 'Descanso',
        summary: dayTemplate.summary,
        targetMinutes: 0,
        targetCalories: 0,
        muscleGroups: [],
        status: 'Descanso',
        exercises: [],
      };
    }

    trainingDaysAssigned++;
    const daySlots = rawScript.filter((s) => s.dayIndex === dayTemplate.dayIndex);
    const exercisesForDay = [];
    const muscleGroupsSet = new Set<string>();
    const usedIdsInDay = new Set<string>();

    let totalWorkSeconds = 0;
    let totalRestSeconds = 0;

    for (const slotDef of dayTemplate.slots) {
      const generatedSlot = daySlots.find((s) => s.slotNumber === slotDef.slotNumber);
      let chosenExercise: CatalogExercise | undefined;

      if (generatedSlot && catalogMap.has(generatedSlot.exerciseId)) {
        chosenExercise = catalogMap.get(generatedSlot.exerciseId);
      }

      if (!chosenExercise || usedIdsInDay.has(chosenExercise.id)) {
        const candidates = prunedGrouped[slotDef.category];
        const offset = (variant + i) % Math.max(1, candidates.length);
        const rotated = [...candidates.slice(offset), ...candidates.slice(0, offset)];
        chosenExercise =
          rotated.find((c) => !usedIdsInDay.has(c.id)) ||
          rotated[0] ||
          CANONICAL_CATALOG[0];
      }

      usedIdsInDay.add(chosenExercise.id);
      muscleGroupsSet.add(chosenExercise.primaryMuscle);

      const setsCount = Math.min(5, Math.max(2, generatedSlot?.sets || slotDef.defaultSets));
      const repsOrSecs = Math.min(
        90,
        Math.max(
          6,
          generatedSlot?.repsOrSeconds || (slotDef.category === 'coreStability' ? 40 : 10)
        )
      );
      const restSecs = Math.min(
        180,
        Math.max(30, generatedSlot?.restSeconds || slotDef.defaultRestSeconds)
      );
      const coachTip =
        generatedSlot?.coachTip ||
        'Controla la fase excéntrica en 3 segundos y mantén el abdomen firme.';

      const isTimed =
        chosenExercise.id.includes('plank') ||
        chosenExercise.id.includes('wall_sit') ||
        chosenExercise.id.includes('hold') ||
        chosenExercise.category === 'coreStability';

      const isUnilateral =
        chosenExercise.id.includes('lunge') ||
        chosenExercise.id.includes('step_up') ||
        chosenExercise.id.includes('single_leg') ||
        chosenExercise.id.includes('unilateral');

      const metricUnit = isTimed ? 'seconds' : isUnilateral ? 'repsPerSide' : 'reps';
      const isBw =
        isOnlyBw ||
        chosenExercise.homeEquipment === 'bodyweight' ||
        chosenExercise.homeEquipment === 'chair_box';
      const equipmentType = isBw ? 'bodyweight' : 'dumbbells';
      const defaultKilos = isBw
        ? 0
        : profile.experienceLevel === 'Avanzado'
          ? 18
          : profile.experienceLevel === 'Principiante'
            ? 8
            : 14;
      const targetValueText = isBw ? 'Corporal' : `${defaultKilos} kg`;

      const setsArray = [];
      for (let s = 1; s <= setsCount; s++) {
        setsArray.push({
          id: `${chosenExercise.id}_d${i}_s${s}`,
          setNumber: s,
          targetKilos: defaultKilos,
          targetReps: repsOrSecs,
          actualKilos: defaultKilos,
          actualReps: repsOrSecs,
          isCompleted: false,
          restSeconds: restSecs,
        });
      }

      totalWorkSeconds += setsCount * 40;
      totalRestSeconds += setsCount * restSecs;

      exercisesForDay.push({
        id: `${chosenExercise.id}_d${i}_${slotDef.slotNumber}`,
        catalogId: chosenExercise.id,
        name: chosenExercise.displayName,
        summary: `${setsCount} series · ${repsOrSecs} ${isTimed ? 's' : isUnilateral ? 'reps/lado' : 'reps'}`,
        targetValueText,
        coachTip,
        isCompleted: false,
        metricUnit,
        equipmentType,
        supersetGroup: slotDef.supersetGroup,
        sets: setsArray,
      });
    }

    const targetMinutes = Math.max(15, Math.round((totalWorkSeconds + totalRestSeconds) / 60));
    const met = dayTemplate.dayTitle.includes('acondicionamiento') ? 7.5 : 6.0;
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
      status: isToday ? 'Hoy' : 'Plan',
      exercises: exercisesForDay,
    };
  });

  const normalizedWeek = Math.max(1, weekNumber);
  const mesocycleWeek = ((normalizedWeek - 1) % 4) + 1;

  return {
    id: `plan_ai_${Date.now().toString(36)}`,
    title: `Semana ${normalizedWeek} · ${profile.primaryGoal || 'Fuerza y Definición'}`.slice(0, 100),
    weekNumber: normalizedWeek,
    mesocycleWeek,
    isDeloadWeek: mesocycleWeek === 4,
    createdAt: new Date().toISOString(),
    days: daysResult,
  };
}

async function startServer() {
  const app = express();
  app.use(express.json({ limit: '1mb' }));

  app.get('/api/health', (_req, res) => {
    res.json({ ok: true, service: 'pesocoach-api' });
  });

  app.post('/api/generate-workout-plan', async (req, res) => {
    try {
      const profile: UserProfileInput = req.body?.userProfile || {};
      const weekNumber = Number(req.body?.weekNumber) || 1;
      const variant = Number(req.body?.variant) || 0;

      const splitPlan = calculateSplitTemplate(profile.daysPerWeek || 4);
      const prunedGrouped = pruneExerciseCatalog(CANONICAL_CATALOG, profile);
      const catalogMap = new Map<string, CatalogExercise>();
      CANONICAL_CATALOG.forEach((item) => catalogMap.set(item.id, item));

      const apiKey = process.env.GEMINI_API_KEY || process.env.API_KEY;
      let rawScript: ScriptSlotOutput[] = [];
      let usedGemini = false;
      let aiNote = '';

      if (apiKey) {
        let tablePrompt = 'TABLA DE CANDIDATOS PERMITIDOS POR RANURA:\n';
        const trainingDays = splitPlan.filter((d) => !d.isRest);

        for (const d of trainingDays) {
          tablePrompt += `\n[Día ${d.dayIndex + 1}: ${d.dayTitle}]\n`;
          for (const slot of d.slots) {
            const list = prunedGrouped[slot.category];
            const offset = variant % Math.max(1, list.length);
            const rotated = [...list.slice(offset), ...list.slice(0, offset)].slice(0, 5);
            const candidateList = rotated.map((c) => `${c.id} (${c.displayName})`).join(', ');
            tablePrompt += `- Ranura ${slot.slotNumber} [${slot.category}]: ${candidateList}\n`;
          }
        }

        const ai = new GoogleGenAI({
          apiKey,
          httpOptions: {
            headers: {
              'User-Agent': 'aistudio-build',
            },
          },
        });

        const systemInstruction = `Eres el Guionista Técnico Biomecánico de PesoCoach. Tu única función es rellenar las ranuras de entrenamiento preestablecidas seleccionando EXCLUSIVAMENTE identificadores 'exerciseId' de la tabla de candidatos provista.

REGLAS INNEGOCIABLES:
1. PROHIBIDO inventar identificadores. Selecciona exclusivamente de los candidatos asignados a cada ranura en el prompt.
2. Por cada ranura prescribe:
   - 'sets': 3 o 4 series.
   - 'repsOrSeconds': entero coherente (8-15 reps para ejercicios dinámicos, 30-45 s para planchas/isométricos).
   - 'restSeconds': 60 a 90 segundos.
   - 'coachTip': una sola frase técnica concisa en español (tú) sobre alineación o tempo. Cero relleno motivacional.
3. Devuelve estrictamente el array JSON según el esquema.`;

        const userPrompt = `Usuario: ${profile.experienceLevel || 'Intermedio'}, Objetivo: ${profile.primaryGoal || 'Perder grasa'}, Peso: ${profile.currentWeight || 75} kg, Variante semanal: ${variant + 1}.

${tablePrompt}

Genera la selección óptima de ejercicios para cada ranura.`;

        try {
          const response = await ai.models.generateContent({
            model: 'gemini-4-hydrogen',
            contents: userPrompt,
            config: {
              systemInstruction,
              responseMimeType: 'application/json',
              responseSchema: scriptOutputSchema,
              thinkingConfig: { thinkingLevel: ThinkingLevel.LOW },
            },
          });

          const responseText = (response.text ?? '').trim();
          if (responseText) {
            rawScript = JSON.parse(responseText) as ScriptSlotOutput[];
            usedGemini = true;
          }
        } catch (llmErr) {
          aiNote = llmErr instanceof Error ? llmErr.message : String(llmErr);
          console.error('[PesoCoach API] Error invocando Gemini:', aiNote);
        }
      } else {
        aiNote = 'GEMINI_API_KEY no configurada en el entorno del servidor.';
      }

      const finalizedPlan = assembleAndHydrateWorkoutPlan(
        rawScript,
        splitPlan,
        catalogMap,
        prunedGrouped,
        profile,
        weekNumber,
        variant
      );

      res.json({
        success: true,
        plan: finalizedPlan,
        source: usedGemini ? 'gemini_ai' : 'canonical_engine',
        aiNote: usedGemini ? undefined : aiNote,
      });
    } catch (error) {
      console.error('[PesoCoach API] Error generando plan:', error);
      res.status(500).json({
        success: false,
        error: error instanceof Error ? error.message : 'Error interno generando el plan.',
      });
    }
  });

  if (process.env.NODE_ENV !== 'production') {
    const { createServer: createViteServer } = await import('vite');
    const vite = await createViteServer({
      server: { middlewareMode: true, hmr: false },
      appType: 'spa',
    });
    app.use(vite.middlewares);
  } else {
    const distDir = path.resolve(__dirname, 'dist');
    app.use(express.static(distDir));
    app.get('*', (_req, res) => {
      res.sendFile(path.join(distDir, 'index.html'));
    });
  }

  const PORT = 3000;
  app.listen(PORT, '0.0.0.0', () => {
    console.log(`[PesoCoach] Server listening on http://0.0.0.0:${PORT}`);
  });
}

startServer();
