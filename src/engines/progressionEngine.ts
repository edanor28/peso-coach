import {
  DailyWorkout,
  Exercise,
  ExerciseEquipmentType,
  ExerciseMetricUnit,
  ExerciseTechnicalGuide,
  PerceivedEffort,
  ProgressionAdjustment,
  ExerciseProgressionCategory,
  WorkoutPlan,
} from '../types/models';

export interface MesocyclePhaseInfo {
  week: number;
  name: string;
  badgeText: string;
  subtitle: string;
  variant: 'calibration' | 'volume' | 'intensity' | 'deload';
}

export function getMesocyclePhase(week: number): MesocyclePhaseInfo {
  const normalized = (((week - 1) % 4) + 4) % 4 + 1;
  switch (normalized) {
    case 1:
      return {
        week: 1,
        name: 'Calibración',
        badgeText: 'Calibración',
        subtitle: 'Adaptación neuromuscular y calibración de cargas base (RIR 2-3).',
        variant: 'calibration',
      };
    case 2:
      return {
        week: 2,
        name: '+Volumen',
        badgeText: '+Volumen',
        subtitle: 'Sobrecarga de volumen: +1 repetición o +5 segundos por serie.',
        variant: 'volume',
      };
    case 3:
      return {
        week: 3,
        name: '+Intensidad',
        badgeText: '+Intensidad',
        subtitle: 'Intensificación de carga (+1 a 2 kg) o tempo excéntrico controlado.',
        variant: 'intensity',
      };
    default:
      return {
        week: 4,
        name: 'Descarga Activa',
        badgeText: 'Descarga Activa',
        subtitle: 'Descarga activa (-30% series) para supercompensación articular.',
        variant: 'deload',
      };
  }
}

export function resolveTechnicalGuide(exercise: Exercise): ExerciseTechnicalGuide {
  if (exercise.technicalGuide) return exercise.technicalGuide;
  const lower = exercise.name.toLowerCase();
  if (lower.includes('sentadilla') || lower.includes('squat')) {
    return {
      primaryMuscles: ['Cuádriceps', 'Glúteos'],
      secondaryMuscles: ['Isquiotibiales', 'Core'],
      setupInstructions: 'Pies a la anchura de hombros, puntas ligeramente hacia afuera. Mirada al frente y core firme.',
      executionCue: 'Inhala mientras desciendes en 3 segundos abriendo rodillas. Rompe el paralelo y empuja desde los talones.',
      commonMistake: 'Despegar los talones del suelo o permitir que las rodillas colapsen hacia adentro.',
      tempoEccentricSeconds: 3,
      tempoIsometricSeconds: 1,
      tempoConcentricSeconds: 1,
    };
  }
  if (lower.includes('zancada') || lower.includes('lunge')) {
    return {
      primaryMuscles: ['Cuádriceps', 'Glúteos'],
      secondaryMuscles: ['Gemelos', 'Core'],
      setupInstructions: 'Pies paralelos a la anchura de caderas. Mancuernas relajadas a los lados y torso erguido.',
      executionCue: 'Paso amplio y controlado. Desciende verticalmente hasta que la rodilla trasera casi roce el suelo.',
      commonMistake: 'Inclinar el torso en exceso hacia adelante o golpear la rodilla trasera bruscamente contra el suelo.',
      tempoEccentricSeconds: 2,
      tempoIsometricSeconds: 1,
      tempoConcentricSeconds: 1,
    };
  }
  if (lower.includes('peso muerto') || lower.includes('deadlift')) {
    return {
      primaryMuscles: ['Isquiotibiales', 'Glúteos'],
      secondaryMuscles: ['Erectores espinales', 'Dorsales'],
      setupInstructions: 'Pies a la anchura de caderas con rodillas semiflexionadas. Mancuernas pegadas a los muslos.',
      executionCue: 'Bisagra de cadera hacia atrás manteniendo la espalda neutra. Siente tensión pura en isquiotibiales y sube empujando cadera.',
      commonMistake: 'Redondear la espalda lumbar para bajar más o convertir el movimiento en una sentadilla.',
      tempoEccentricSeconds: 3,
      tempoIsometricSeconds: 1,
      tempoConcentricSeconds: 1,
    };
  }
  if (lower.includes('flexion') || lower.includes('push')) {
    return {
      primaryMuscles: ['Pectoral mayor', 'Tríceps'],
      secondaryMuscles: ['Deltoides anterior', 'Core'],
      setupInstructions: 'Manos a la anchura de hombros, dedos extendidos. Cuerpo formando una línea recta desde talones a cabeza.',
      executionCue: 'Baja en 3 segundos manteniendo los codos a 45 grados del torso. Toca el pecho y empuja con potencia.',
      commonMistake: 'Dejar caer la cadera hacia abajo arqueando la columna lumbar o abrir los codos a 90 grados.',
      tempoEccentricSeconds: 3,
      tempoIsometricSeconds: 1,
      tempoConcentricSeconds: 1,
    };
  }
  if (lower.includes('plancha') || exercise.metricUnit === 'seconds') {
    return {
      primaryMuscles: ['Recto abdominal', 'Transverso'],
      secondaryMuscles: ['Glúteos', 'Hombros'],
      setupInstructions: 'Apoya los antebrazos bajo los hombros. Piernas estiradas en apoyo metatarsal.',
      executionCue: 'Retroversión pélvica: aprieta glúteos fuertemente y empuja el suelo con los codos creando tensión global.',
      commonMistake: 'Hundir la pelvis hacia el suelo o levantar los glúteos en triángulo perdiendo la tensión abdominal.',
      tempoEccentricSeconds: 1,
      tempoIsometricSeconds: 1,
      tempoConcentricSeconds: 1,
    };
  }
  return {
    primaryMuscles: ['Músculos principales'],
    secondaryMuscles: ['Estabilizadores'],
    setupInstructions: 'Adopta una postura estable y neutra con el core activo.',
    executionCue: 'Realiza la fase excéntrica en 3 segundos con control total y contracción firme al subir.',
    commonMistake: 'Acelerar el movimiento usando inercia y rebotes en vez de tensión muscular continua.',
    tempoEccentricSeconds: 3,
    tempoIsometricSeconds: 1,
    tempoConcentricSeconds: 1,
  };
}

export function categorizeExercise(exercise: Exercise): ExerciseProgressionCategory {
  if (exercise.metricUnit === 'seconds') return 'isometric';
  if (exercise.equipmentType === 'bodyweight') return 'calisthenics';
  const lower = exercise.name.toLowerCase();
  if (
    lower.includes('sentadilla') ||
    lower.includes('squat') ||
    lower.includes('peso muerto') ||
    lower.includes('deadlift') ||
    lower.includes('militar') ||
    lower.includes('press') ||
    lower.includes('remo')
  ) {
    return 'compound';
  }
  return 'accessory';
}

export function calculateAdjustments(
  workout: DailyWorkout,
  effort: PerceivedEffort
): ProgressionAdjustment[] {
  return workout.exercises.map((exercise) => {
    const category = categorizeExercise(exercise);
    const completedSets = exercise.sets.filter((s) => s.isCompleted).length;
    const totalSets = Math.max(1, exercise.sets.length);
    const allSetsCompleted = completedSets >= totalSets;
    const isTimed = exercise.metricUnit === 'seconds';
    const isBodyweight = exercise.equipmentType === 'bodyweight';

    const lastCompleted = [...exercise.sets].reverse().find((s) => s.isCompleted);
    const baseKilos = lastCompleted?.actualKilos ?? exercise.sets[0]?.targetKilos ?? 0;
    const baseReps = lastCompleted?.actualReps ?? exercise.sets[0]?.targetReps ?? (isTimed ? 30 : 10);

    if (!allSetsCompleted || effort === 'Duro') {
      const badgeText = isTimed
        ? `Consolidar ${baseReps} s`
        : isBodyweight
          ? `Consolidar ${baseReps} reps`
          : `Consolidar ${Math.round(baseKilos)} kg`;
      return {
        exerciseId: exercise.id,
        exerciseName: exercise.name,
        category,
        currentKilos: baseKilos,
        nextKilos: baseKilos,
        currentReps: baseReps,
        nextReps: baseReps,
        isTimed,
        progressionDeltaText: 'Consolidar',
        summaryBadgeText: badgeText,
        isPositive: false,
        reasonText: !allSetsCompleted
          ? 'Se mantendrán los objetivos hasta completar todas las series con técnica limpia.'
          : 'Sesión muy exigente. Consolidaremos los mismos kilos la próxima semana para asentar la técnica.',
      };
    }

    let nextKilos = baseKilos;
    let nextReps = baseReps;
    let deltaText = 'Igual';
    let badgeText = '';
    let reason = '';

    if (effort === 'Fácil') {
      if (category === 'compound') {
        nextKilos = baseKilos + 2;
        deltaText = '+2 kg';
        badgeText = `Próx: ${Math.round(nextKilos)} kg (+2 kg)`;
        reason = 'Completaste las series con holgura. Subimos 2 kg para mantener la adaptación neuromuscular.';
      } else if (category === 'accessory') {
        nextKilos = baseKilos + 1;
        deltaText = '+1 kg';
        badgeText = `Próx: ${Math.round(nextKilos)} kg (+1 kg)`;
        reason = 'Buen control en accesorio. Incremento mínimo de 1 kg para proteger articulaciones.';
      } else if (category === 'calisthenics') {
        nextReps = baseReps + 2;
        deltaText = '+2 reps';
        badgeText = `Próx: ${nextReps} reps (+2)`;
        reason = 'Facilidad en autocarga. Añadimos 2 repeticiones por serie.';
      } else {
        nextReps = baseReps + 5;
        deltaText = '+5 s';
        badgeText = `Próx: ${nextReps} s (+5 s)`;
        reason = 'Gran estabilidad de core. Extendemos 5 segundos la tensión isométrica.';
      }
    } else {
      // Justo (RIR 1-2)
      if (category === 'compound') {
        nextKilos = baseKilos + 1;
        deltaText = '+1 kg';
        badgeText = `Próx: ${Math.round(nextKilos)} kg (+1 kg)`;
        reason = 'Estímulo perfecto en RIR 1-2. Incremento gradual de 1 kg para progresión continua.';
      } else if (category === 'accessory' || category === 'calisthenics') {
        nextReps = baseReps + 1;
        deltaText = '+1 rep';
        badgeText = `Próx: ${nextReps} reps (+1)`;
        reason = 'Añadimos 1 repetición con ritmo controlado y máxima calidad técnica.';
      } else {
        nextReps = baseReps + 5;
        deltaText = '+5 s';
        badgeText = `Próx: ${nextReps} s (+5 s)`;
        reason = 'Buena resistencia. Sumamos 5 segundos al tiempo bajo tensión.';
      }
    }

    return {
      exerciseId: exercise.id,
      exerciseName: exercise.name,
      category,
      currentKilos: baseKilos,
      nextKilos,
      currentReps: baseReps,
      nextReps,
      isTimed,
      progressionDeltaText: deltaText,
      summaryBadgeText: badgeText,
      isPositive: true,
      reasonText: reason,
    };
  });
}

export function getCoachFeedback(
  effort: PerceivedEffort,
  allCompleted: boolean,
  adjustments: ProgressionAdjustment[]
): string {
  if (!allCompleted) {
    return 'Completaste parte de la sesión. Mantendremos las cargas la próxima semana para consolidar la técnica y el volumen con seguridad.';
  }
  if (effort === 'Fácil') {
    const topEx = adjustments.find((a) => a.isPositive)?.exerciseName ?? 'tus ejercicios clave';
    return `Has entrenado con gran soltura y ritmo. La próxima semana subimos la sobrecarga en ${topEx} para seguir estimulando adaptaciones.`;
  }
  if (effort === 'Justo') {
    return 'Excelente intensidad en el punto dulce de estímulo (RIR 1-2). Ajustamos una progresión moderada y segura para la siguiente semana.';
  }
  return 'Sesión muy exigente cerca del límite de fatiga. Mantendremos los mismos pesos la próxima semana para consolidar la técnica sin sobreentrenar.';
}

export function applyProgressionsToPlan(
  plan: WorkoutPlan,
  workoutId: string,
  adjustments: ProgressionAdjustment[]
): WorkoutPlan {
  return {
    ...plan,
    days: plan.days.map((day) => {
      if (day.id !== workoutId) return day;
      return {
        ...day,
        status: 'Hecho',
        exercises: day.exercises.map((ex) => {
          const adj = adjustments.find((a) => a.exerciseId === ex.id || a.exerciseName === ex.name);
          if (!adj) return { ...ex, isCompleted: true };
          const isTimed = ex.metricUnit === 'seconds';
          const isBodyweight = ex.equipmentType === 'bodyweight';
          return {
            ...ex,
            targetValueText: isTimed || isBodyweight ? 'Corporal' : `${Math.round(adj.nextKilos)} kg`,
            summary: `${ex.sets.length} series · ${adj.nextReps} ${isTimed ? 's' : 'reps'}`,
            isCompleted: true,
            sets: ex.sets.map((s) => ({
              ...s,
              targetKilos: isBodyweight ? 0 : adj.nextKilos,
              targetReps: adj.nextReps,
              actualKilos: isBodyweight ? 0 : adj.nextKilos,
              actualReps: adj.nextReps,
              isCompleted: true,
            })),
          };
        }),
      };
    }),
  };
}

export function formatSpanishDecimal(value: number, decimals = 1): string {
  return value.toFixed(decimals).replace('.', ',');
}

export function getEquipmentLabel(type: ExerciseEquipmentType): string {
  return type === 'bodyweight' ? 'Peso corporal' : 'Con mancuernas';
}

export function getMetricLabel(unit: ExerciseMetricUnit, count: number): string {
  if (unit === 'seconds') return `${count} segundos`;
  if (unit === 'repsPerSide') return `${count} repeticiones por pierna`;
  return `${count} repeticiones`;
}
