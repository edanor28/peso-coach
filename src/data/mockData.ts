import {
  DailyWorkout,
  Exercise,
  UserProfile,
  WeightEntry,
  WorkoutPlan,
  WorkoutSet,
} from '../types/models';

export function getCurrentDayId(): string {
  const day = new Date().getDay(); // 0=Sun, 1=Mon...
  switch (day) {
    case 1:
      return 'day_lunes';
    case 2:
      return 'day_martes';
    case 3:
      return 'day_miercoles';
    case 4:
      return 'day_jueves';
    case 5:
      return 'day_viernes';
    case 6:
      return 'day_sabado';
    default:
      return 'day_domingo';
  }
}

function makeSets(count: number, kilos: number, reps: number, restSeconds = 90): WorkoutSet[] {
  return Array.from({ length: count }, (_, idx) => ({
    id: `set_${idx + 1}_${Math.random().toString(36).slice(2, 7)}`,
    setNumber: idx + 1,
    targetKilos: kilos,
    targetReps: reps,
    actualKilos: kilos,
    actualReps: reps,
    isCompleted: false,
    restSeconds,
  }));
}

export const MOCK_USER_EDUARDO: UserProfile = {
  id: 'user_eduardo_mock',
  email: 'eduardo@pesocoach.app',
  name: 'Eduardo',
  currentWeight: 78.4,
  targetWeight: 73.0,
  heightCm: 178,
  age: 32,
  primaryGoal: 'Perder grasa',
  daysPerWeek: 4,
  experienceLevel: 'Intermedio',
  availableEquipment: ['Mancuernas', 'Barra', 'Banco regulable'],
  completedSessionsCount: 18,
  memberSince: new Date(Date.now() - 1000 * 60 * 60 * 24 * 64).toISOString(),
  hasCompletedOnboarding: true,
  trainingEnvironment: 'equipmentHome',
  isSilentMode: false,
};

export function createMockWeightEntries(): WeightEntry[] {
  const daysAgo = (days: number, weightKg: number): WeightEntry => {
    const d = new Date();
    d.setDate(d.getDate() - days);
    return {
      id: `w_${days}`,
      weightKg,
      date: d.toISOString(),
    };
  };

  return [
    daysAgo(28, 80.5),
    daysAgo(21, 79.9),
    daysAgo(14, 79.3),
    daysAgo(7, 78.9),
    daysAgo(3, 78.7),
    daysAgo(0, 78.4),
  ];
}

export function createMockWeekPlan(): WorkoutPlan {
  const todayId = getCurrentDayId();

  // Ensure today always shows a rich training day on initial demo load if today is Wed/Sat/Sun?
  // Let's keep authentic schedule from WorkoutPlan.swift, AND allow user to preview any day or start workout from Plan too!
  const days: DailyWorkout[] = [
    {
      id: 'day_lunes',
      dayOfWeekLetter: 'L',
      dayOfWeekName: 'Lunes',
      dayNumberInPlan: 1,
      title: 'Pierna y glúteo',
      summary: 'Sentadillas búlgaras, peso muerto rumano y zancadas. Enfoque en control, rango completo y técnica.',
      targetMinutes: 35,
      targetCalories: 320,
      muscleGroups: ['Cuádriceps', 'Glúteos', 'Isquios'],
      status: todayId === 'day_lunes' ? 'Hoy' : 'Hecho',
      exercises: [
        {
          id: 'ex_1',
          name: 'Sentadilla búlgara',
          summary: '3 series · 10 reps',
          targetValueText: '16 kg',
          coachTip: 'Pie adelantado firme, torso ligeramente inclinado para enfatizar glúteo.',
          sets: makeSets(3, 16, 10, 90),
          isCompleted: false,
          metricUnit: 'reps',
          equipmentType: 'dumbbells',
          supersetGroup: 'A',
          technicalGuide: {
            primaryMuscles: ['Glúteo mayor', 'Cuádriceps'],
            secondaryMuscles: ['Isquiotibiales', 'Core'],
            setupInstructions: 'Coloca el empeine del pie trasero en el banco o soporte. Da un paso al frente con el pie delantero bien plantado.',
            executionCue: 'Inhala y desciende en 3 segundos inclinando levemente el torso hacia adelante para cargar el glúteo. Empuja con fuerza desde el talón al subir.',
            commonMistake: 'Permitir que la rodilla delantera colapse hacia adentro o curvar la espalda baja.',
            tempoEccentricSeconds: 3,
            tempoIsometricSeconds: 1,
            tempoConcentricSeconds: 1,
          },
        },
        {
          id: 'ex_2',
          name: 'Zancadas alternas',
          summary: '3 series · 12 reps',
          targetValueText: '14 kg',
          coachTip: 'Zancadas controladas. La rodilla delantera no pasa de la punta del pie, torso erguido.',
          sets: makeSets(3, 14, 12, 90),
          isCompleted: false,
          metricUnit: 'reps',
          equipmentType: 'dumbbells',
          supersetGroup: 'A',
          technicalGuide: {
            primaryMuscles: ['Cuádriceps', 'Glúteos'],
            secondaryMuscles: ['Gemelos', 'Core'],
            setupInstructions: 'Pies a la anchura de caderas. Mancuernas relajadas a los costados y mirada hacia el frente.',
            executionCue: 'Da un paso amplio y baja verticalmente hasta que la rodilla trasera casi roce el piso. Empuja el suelo para volver.',
            commonMistake: 'Golpear con fuerza la rodilla trasera contra el suelo o balancear el torso.',
            tempoEccentricSeconds: 2,
            tempoIsometricSeconds: 1,
            tempoConcentricSeconds: 1,
          },
        },
        {
          id: 'ex_3',
          name: 'Peso muerto rumano',
          summary: '4 series · 8 reps',
          targetValueText: '32 kg',
          coachTip: 'Empuja la cadera hacia atrás. Espalda neutra y siente la tensión en los isquiotibiales.',
          sets: makeSets(4, 32, 8, 90),
          isCompleted: false,
          metricUnit: 'reps',
          equipmentType: 'dumbbells',
          supersetGroup: 'B',
          technicalGuide: {
            primaryMuscles: ['Isquiotibiales', 'Glúteos'],
            secondaryMuscles: ['Erectores espinales', 'Dorsales'],
            setupInstructions: 'Pies a la anchura de caderas, rodillas ligeramente desbloqueadas. Mancuernas rozando los muslos.',
            executionCue: 'Bisagra de cadera pura: lleva los glúteos hacia atrás mientras desciendes las mancuernas por las tibias con espalda plana.',
            commonMistake: 'Flexionar la espalda lumbar para bajar más en vez de empujar la pelvis hacia atrás.',
            tempoEccentricSeconds: 3,
            tempoIsometricSeconds: 1,
            tempoConcentricSeconds: 1,
          },
        },
        {
          id: 'ex_4',
          name: 'Elevación de talones',
          summary: '3 series · 15 reps',
          targetValueText: 'Corporal',
          coachTip: 'Pausa de 2 segundos arriba en contracción máxima. Baja despacio.',
          sets: makeSets(3, 0, 15, 60),
          isCompleted: false,
          metricUnit: 'reps',
          equipmentType: 'bodyweight',
          supersetGroup: 'B',
          technicalGuide: {
            primaryMuscles: ['Gemelos', 'Sóleo'],
            secondaryMuscles: ['Tobillo'],
            setupInstructions: 'Puntas de los pies firmes sobre el suelo o un escalón con apoyo para estabilidad.',
            executionCue: 'Eleva los talones al máximo sintiendo el pico de contracción durante 1 segundo. Baja en 3 segundos.',
            commonMistake: 'Rebotar en la parte baja sin controlar la fase excéntrica.',
            tempoEccentricSeconds: 3,
            tempoIsometricSeconds: 1,
            tempoConcentricSeconds: 1,
          },
        },
      ],
    },
    {
      id: 'day_martes',
      dayOfWeekLetter: 'M',
      dayOfWeekName: 'Martes',
      dayNumberInPlan: 2,
      title: 'Torso y empuje',
      summary: 'Press militar con mancuernas, flexiones en déficit y elevaciones laterales.',
      targetMinutes: 40,
      targetCalories: 340,
      muscleGroups: ['Pectoral', 'Hombros', 'Tríceps'],
      status: todayId === 'day_martes' ? 'Hoy' : 'Plan',
      exercises: [
        {
          id: 'ex_m1',
          name: 'Press militar mancuernas',
          summary: '4 series · 10 reps',
          targetValueText: '16 kg',
          coachTip: 'Core apretado, sube vertical sin arquear la zona lumbar.',
          sets: makeSets(4, 16, 10, 90),
          isCompleted: false,
          metricUnit: 'reps',
          equipmentType: 'dumbbells',
          supersetGroup: 'A',
        },
        {
          id: 'ex_m2',
          name: 'Flexiones controladas',
          summary: '3 series · 12 reps',
          targetValueText: 'Corporal',
          coachTip: 'Baja en 3 segundos y empuja con fuerza desde el pecho.',
          sets: makeSets(3, 0, 12, 75),
          isCompleted: false,
          metricUnit: 'reps',
          equipmentType: 'bodyweight',
          supersetGroup: 'A',
        },
        {
          id: 'ex_m3',
          name: 'Elevaciones laterales',
          summary: '3 series · 15 reps',
          targetValueText: '8 kg',
          coachTip: 'Lidera con los codos y aguanta medio segundo en la cúspide.',
          sets: makeSets(3, 8, 15, 60),
          isCompleted: false,
          metricUnit: 'reps',
          equipmentType: 'dumbbells',
          supersetGroup: 'B',
        },
      ],
    },
    {
      id: 'day_miercoles',
      dayOfWeekLetter: 'X',
      dayOfWeekName: 'Miércoles',
      dayNumberInPlan: null,
      title: 'Descanso',
      summary: 'Recuperación activa y caminata ligera.',
      targetMinutes: 0,
      targetCalories: 0,
      muscleGroups: [],
      status: 'Descanso',
      exercises: [],
    },
    {
      id: 'day_jueves',
      dayOfWeekLetter: 'J',
      dayOfWeekName: 'Jueves',
      dayNumberInPlan: 3,
      title: 'Tracción y core',
      summary: 'Remo con mancuernas, curl alterno y plancha abdominal isométrica.',
      targetMinutes: 38,
      targetCalories: 310,
      muscleGroups: ['Espalda', 'Bíceps', 'Abdomen'],
      status: todayId === 'day_jueves' ? 'Hoy' : 'Plan',
      exercises: [
        {
          id: 'ex_j1',
          name: 'Remo unilateral mancuerna',
          summary: '4 series · 10 reps',
          targetValueText: '18 kg',
          coachTip: 'Tira llevando el codo hacia la cadera, sin girar el torso.',
          sets: makeSets(4, 18, 10, 90),
          isCompleted: false,
          metricUnit: 'reps',
          equipmentType: 'dumbbells',
          supersetGroup: 'A',
        },
        {
          id: 'ex_j2',
          name: 'Curl de bíceps alterno',
          summary: '3 series · 12 reps',
          targetValueText: '10 kg',
          coachTip: 'Codos pegados al cuerpo, supinación completa en la subida.',
          sets: makeSets(3, 10, 12, 60),
          isCompleted: false,
          metricUnit: 'reps',
          equipmentType: 'dumbbells',
          supersetGroup: 'A',
        },
        {
          id: 'ex_j3',
          name: 'Plancha abdominal',
          summary: '3 series · 45 s',
          targetValueText: 'Corporal',
          coachTip: 'Glúteos y abdomen en tensión constante, línea recta perfecta.',
          sets: makeSets(3, 0, 45, 60),
          isCompleted: false,
          metricUnit: 'seconds',
          equipmentType: 'bodyweight',
          supersetGroup: 'B',
        },
      ],
    },
    {
      id: 'day_viernes',
      dayOfWeekLetter: 'V',
      dayOfWeekName: 'Viernes',
      dayNumberInPlan: 4,
      title: 'Cuerpo completo y acondicionamiento',
      summary: 'Circuitos metabólicos y ejercicios multiarticulares.',
      targetMinutes: 45,
      targetCalories: 390,
      muscleGroups: ['Cuerpo completo'],
      status: todayId === 'day_viernes' ? 'Hoy' : 'Plan',
      exercises: [
        {
          id: 'ex_v1',
          name: 'Goblet squat',
          summary: '4 series · 12 reps',
          targetValueText: '20 kg',
          coachTip: 'Pecho alto, codos por dentro de las rodillas al bajar.',
          sets: makeSets(4, 20, 12, 90),
          isCompleted: false,
          metricUnit: 'reps',
          equipmentType: 'dumbbells',
          supersetGroup: 'A',
        },
        {
          id: 'ex_v2',
          name: 'Flexiones explosivas',
          summary: '3 series · 10 reps',
          targetValueText: 'Corporal',
          coachTip: 'Explosividad en la subida, amortigua la bajada con control.',
          sets: makeSets(3, 0, 10, 75),
          isCompleted: false,
          metricUnit: 'reps',
          equipmentType: 'bodyweight',
          supersetGroup: 'A',
        },
        {
          id: 'ex_v3',
          name: 'Mountain climbers',
          summary: '3 series · 30 s',
          targetValueText: 'Corporal',
          coachTip: 'Rodillas hacia el pecho a ritmo constante, cadera baja.',
          sets: makeSets(3, 0, 30, 45),
          isCompleted: false,
          metricUnit: 'seconds',
          equipmentType: 'bodyweight',
          supersetGroup: 'B',
        },
      ],
    },
    {
      id: 'day_sabado',
      dayOfWeekLetter: 'S',
      dayOfWeekName: 'Sábado',
      dayNumberInPlan: null,
      title: 'Descanso',
      summary: 'Día libre para recuperación neuromuscular.',
      targetMinutes: 0,
      targetCalories: 0,
      muscleGroups: [],
      status: 'Descanso',
      exercises: [],
    },
    {
      id: 'day_domingo',
      dayOfWeekLetter: 'D',
      dayOfWeekName: 'Domingo',
      dayNumberInPlan: null,
      title: 'Descanso',
      summary: 'Preparación de la siguiente semana de entrenamiento.',
      targetMinutes: 0,
      targetCalories: 0,
      muscleGroups: [],
      status: 'Descanso',
      exercises: [],
    },
  ];

  // Mark Monday as done only if today is later in the week
  if (todayId === 'day_lunes') {
    days[0].status = 'Hoy';
  }

  return {
    id: 'plan_mock_semana_4',
    title: 'Tu semana',
    weekNumber: 2,
    mesocycleWeek: 2,
    isDeloadWeek: false,
    days,
    createdAt: new Date().toISOString(),
  };
}

export function generateCustomPlan(profile: UserProfile, variant = 0): WorkoutPlan {
  const onlyBodyweight =
    profile.trainingEnvironment === 'bodyweightHome' ||
    profile.availableEquipment.includes('Solo peso corporal') ||
    profile.availableEquipment.length === 0;
  const requestedDays = Math.min(6, Math.max(2, profile.daysPerWeek));
  const todayId = getCurrentDayId();
  const normalizedVariant = Math.abs(variant) % 3;

  const activeDayMap: Record<number, number[]> = {
    2: [0, 3],
    3: [0, 2, 4],
    4: [0, 1, 3, 4],
    5: [0, 1, 2, 3, 4],
    6: [0, 1, 2, 3, 4, 5],
  };
  const activeIndices = activeDayMap[requestedDays] ?? [0, 1, 3, 4];

  const variantData = [
    {
      focus: 'Fuerza y Estabilidad',
      bw: [
        'Piernas y glúteos · Fuerza',
        'Empuje y core · Control',
        'Acondicionamiento y estabilidad',
        'Tracción y core funcional',
        'Circuito de fuerza base',
        'Movilidad y resistencia',
      ],
      gym: [
        'Pierna y glúteo · Fuerza',
        'Torso y empuje · Fuerza',
        'Cuerpo completo y fuerza',
        'Tracción y core · Fuerza',
        'Cuerpo completo y potencia',
        'Torso y brazos · Tensión',
      ],
    },
    {
      focus: 'Hipertrofia Funcional y Potencia',
      bw: [
        'Piernas y glúteos · Potencia',
        'Torso y empuje · Volumen',
        'Potencia y reactividad',
        'Tracción y espalda · Densidad',
        'Circuito alta intensidad',
        'Estabilidad funcional',
      ],
      gym: [
        'Pierna y glúteo · Hipertrofia',
        'Torso y empuje · Volumen',
        'Cuerpo completo funcional',
        'Tracción y espalda · Densidad',
        'Acondicionamiento muscular',
        'Brazos y hombros · Bombeo',
      ],
    },
    {
      focus: 'Resistencia Metabólica y Core',
      bw: [
        'Circuito metabólico de piernas',
        'Empuje metabólico y core',
        'Cuerpo completo alta cadencia',
        'Tracción dinámica y resistencia',
        'Circuito metabólico quemagrasa',
        'Capacidad de trabajo',
      ],
      gym: [
        'Piernas y cadena posterior',
        'Empuje y hombro metabólico',
        'Complejo metabólico con mancuernas',
        'Espalda y bíceps densidad',
        'Cuerpo completo y pulsaciones',
        'Resistencia neuromuscular',
      ],
    },
  ][normalizedVariant];

  const baseDays = [
    { id: 'day_lunes', letter: 'L', name: 'Lunes', muscles: ['Cuádriceps', 'Glúteos'], mins: 35, cals: 300 },
    { id: 'day_martes', letter: 'M', name: 'Martes', muscles: ['Pectoral', 'Hombros'], mins: 40, cals: 330 },
    { id: 'day_miercoles', letter: 'X', name: 'Miércoles', muscles: ['Cuerpo completo'], mins: 35, cals: 290 },
    { id: 'day_jueves', letter: 'J', name: 'Jueves', muscles: ['Espalda', 'Core'], mins: 38, cals: 310 },
    { id: 'day_viernes', letter: 'V', name: 'Viernes', muscles: ['Cuerpo completo'], mins: 42, cals: 360 },
    { id: 'day_sabado', letter: 'S', name: 'Sábado', muscles: ['Brazos', 'Hombros'], mins: 30, cals: 250 },
    { id: 'day_domingo', letter: 'D', name: 'Domingo', muscles: [], mins: 0, cals: 0 },
  ];

  const makeExercisesForDay = (dayIdx: number, dayId: string): Exercise[] => {
    if (onlyBodyweight) {
      const addGroups = (items: Exercise[]): Exercise[] =>
        items.map((item, idx) => ({
          ...item,
          supersetGroup: item.supersetGroup ?? (idx < 2 ? 'A' : idx < 4 ? 'B' : 'C'),
        }));

      if (dayIdx === 0) {
        return addGroups([
          {
            id: `ex_bw_${dayId}_1`,
            name: profile.isSilentMode ? 'Sentadilla profunda isométrica' : 'Sentadilla controlada',
            summary: '3 series · 12 reps',
            targetValueText: 'Corporal',
            coachTip: 'Baja en 3 segundos y mantén la tensión en el punto más bajo.',
            sets: makeSets(3, 0, 12, 60),
            isCompleted: false,
            metricUnit: 'reps',
            equipmentType: 'bodyweight',
          },
          {
            id: `ex_bw_${dayId}_2`,
            name: 'Zancadas hacia atrás',
            summary: '3 series · 10 reps/lado',
            targetValueText: 'Corporal',
            coachTip: 'Espalda erguida y empuje limpio desde el talón delantero.',
            sets: makeSets(3, 0, 10, 60),
            isCompleted: false,
            metricUnit: 'repsPerSide',
            equipmentType: 'bodyweight',
          },
          {
            id: `ex_bw_${dayId}_3`,
            name: 'Plancha con toque de hombros',
            summary: '3 series · 40 s',
            targetValueText: 'Corporal',
            coachTip: 'Caderas estables, evita balancear el tronco hacia los lados.',
            sets: makeSets(3, 0, 40, 45),
            isCompleted: false,
            metricUnit: 'seconds',
            equipmentType: 'bodyweight',
          },
        ]);
      }
      if (dayIdx === 1) {
        return addGroups([
          {
            id: `ex_bw_${dayId}_1`,
            name: 'Flexiones controladas',
            summary: '3 series · 12 reps',
            targetValueText: 'Corporal',
            coachTip: 'Baja en 3 segundos y empuja con fuerza desde el pecho.',
            sets: makeSets(3, 0, 12, 60),
            isCompleted: false,
            metricUnit: 'reps',
            equipmentType: 'bodyweight',
          },
          {
            id: `ex_bw_${dayId}_2`,
            name: 'Fondos en silla o banco',
            summary: '3 series · 10 reps',
            targetValueText: 'Corporal',
            coachTip: 'Codos hacia atrás cerca del cuerpo, hombros abajo.',
            sets: makeSets(3, 0, 10, 60),
            isCompleted: false,
            metricUnit: 'reps',
            equipmentType: 'bodyweight',
          },
          {
            id: `ex_bw_${dayId}_3`,
            name: 'Plancha abdominal frontal',
            summary: '3 series · 45 s',
            targetValueText: 'Corporal',
            coachTip: 'Glúteos y abdomen en tensión continua, línea recta perfecta.',
            sets: makeSets(3, 0, 45, 45),
            isCompleted: false,
            metricUnit: 'seconds',
            equipmentType: 'bodyweight',
          },
        ]);
      }
      return addGroups([
        {
          id: `ex_bw_${dayId}_1`,
          name: 'Sentadilla sumo isométrica',
          summary: '3 series · 12 reps',
          targetValueText: 'Corporal',
          coachTip: 'Pies más anchos que hombros con puntas a 45 grados.',
          sets: makeSets(3, 0, 12, 60),
          isCompleted: false,
          metricUnit: 'reps',
          equipmentType: 'bodyweight',
        },
        {
          id: `ex_bw_${dayId}_2`,
          name: 'Puente de glúteo unilateral',
          summary: '3 series · 12 reps/lado',
          targetValueText: 'Corporal',
          coachTip: 'Pausa de 1 segundo arriba apretando el glúteo al máximo.',
          sets: makeSets(3, 0, 12, 60),
          isCompleted: false,
          metricUnit: 'repsPerSide',
          equipmentType: 'bodyweight',
        },
        {
          id: `ex_bw_${dayId}_3`,
          name: 'Dead bug con tensión',
          summary: '3 series · 40 s',
          targetValueText: 'Corporal',
          coachTip: 'Zona lumbar pegada firmemente al suelo en todo momento.',
          sets: makeSets(3, 0, 40, 45),
          isCompleted: false,
          metricUnit: 'seconds',
          equipmentType: 'bodyweight',
        },
      ]);
    }

    // Gym / equipmentHome exercises
    const baseMock = createMockWeekPlan();
    const matchDay = baseMock.days[dayIdx];
    if (matchDay && matchDay.exercises.length > 0) {
      return matchDay.exercises.map((ex, i) => ({
        ...ex,
        id: `ex_g_${dayId}_${i + 1}_v${normalizedVariant}`,
        supersetGroup: ex.supersetGroup ?? (i < 2 ? 'A' : i < 4 ? 'B' : 'C'),
        sets: ex.sets.map((s) => ({
          ...s,
          targetKilos: s.targetKilos > 0 ? s.targetKilos + normalizedVariant * 2 : 0,
          actualKilos: s.targetKilos > 0 ? s.targetKilos + normalizedVariant * 2 : 0,
          isCompleted: false,
        })),
        targetValueText:
          ex.equipmentType === 'bodyweight'
            ? 'Corporal'
            : `${Math.round((ex.sets[0]?.targetKilos ?? 12) + normalizedVariant * 2)} kg`,
        isCompleted: false,
      }));
    }

    return [
      {
        id: `ex_g_${dayId}_1`,
        name: 'Sentadilla goblet con mancuerna',
        summary: '4 series · 10 reps',
        targetValueText: `${18 + normalizedVariant * 2} kg`,
        coachTip: 'Pecho alto y descenso en 3 segundos.',
        sets: makeSets(4, 18 + normalizedVariant * 2, 10, 90),
        isCompleted: false,
        metricUnit: 'reps',
        equipmentType: 'dumbbells',
        supersetGroup: 'A',
      },
      {
        id: `ex_g_${dayId}_2`,
        name: 'Remo inclinado con mancuernas',
        summary: '3 series · 12 reps',
        targetValueText: `${14 + normalizedVariant * 2} kg`,
        coachTip: 'Espalda neutra y tracción hacia la cadera.',
        sets: makeSets(3, 14 + normalizedVariant * 2, 12, 75),
        isCompleted: false,
        metricUnit: 'reps',
        equipmentType: 'dumbbells',
        supersetGroup: 'A',
      },
      {
        id: `ex_g_${dayId}_3`,
        name: 'Plancha abdominal',
        summary: '3 series · 45 s',
        targetValueText: 'Corporal',
        coachTip: 'Tensión abdominal continua sin arquear la lumbar.',
        sets: makeSets(3, 0, 45, 60),
        isCompleted: false,
        metricUnit: 'seconds',
        equipmentType: 'bodyweight',
        supersetGroup: 'B',
      },
    ];
  };

  let counter = 1;
  const generatedDays: DailyWorkout[] = baseDays.map((d, idx) => {
    const isTraining = activeIndices.includes(idx);
    const isToday = d.id === todayId;
    if (isTraining) {
      const title = onlyBodyweight
        ? variantData.bw[Math.min(idx, variantData.bw.length - 1)]
        : variantData.gym[Math.min(idx, variantData.gym.length - 1)];
      const dayNumberInPlan = counter++;
      return {
        id: d.id,
        dayOfWeekLetter: d.letter,
        dayOfWeekName: d.name,
        dayNumberInPlan,
        title,
        summary: onlyBodyweight
          ? `Rutina enfocada en ${variantData.focus.toLowerCase()} con autocarga y control estricto.`
          : `Rutina estructurada para ${variantData.focus.toLowerCase()} adaptada a tu equipo.`,
        targetMinutes: d.mins,
        targetCalories: d.cals,
        muscleGroups: d.muscles,
        status: isToday ? 'Hoy' : 'Plan',
        exercises: makeExercisesForDay(idx, d.id),
      };
    }

    return {
      id: d.id,
      dayOfWeekLetter: d.letter,
      dayOfWeekName: d.name,
      dayNumberInPlan: null,
      title: 'Descanso',
      summary: 'Día programado para recuperación neuromuscular y descanso.',
      targetMinutes: 0,
      targetCalories: 0,
      muscleGroups: [],
      status: 'Descanso',
      exercises: [],
    };
  });

  return {
    id: `plan_v${normalizedVariant}_${Date.now().toString(36)}`,
    title: `Tu semana · ${variantData.focus}`,
    weekNumber: 1 + normalizedVariant,
    mesocycleWeek: (normalizedVariant % 4) + 1,
    isDeloadWeek: false,
    days: generatedDays,
    createdAt: new Date().toISOString(),
  };
}
