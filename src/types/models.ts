export type FitnessGoal = 'Perder grasa' | 'Ganar fuerza' | 'Sentirme mejor';
export type ExperienceLevel = 'Principiante' | 'Intermedio' | 'Avanzado';
export type TrainingEnvironment = 'bodyweightHome' | 'equipmentHome' | 'gym';

export interface UserProfile {
  id: string;
  email: string;
  name: string;
  currentWeight: number;
  targetWeight: number;
  heightCm: number;
  age: number;
  primaryGoal: FitnessGoal;
  daysPerWeek: number;
  experienceLevel: ExperienceLevel;
  availableEquipment: string[];
  completedSessionsCount: number;
  memberSince: string; // ISO 8601 string
  currentPlanId?: string;
  updatedAt?: string;
  hasCompletedOnboarding: boolean;
  trainingEnvironment: TrainingEnvironment;
  isSilentMode: boolean;
}

export type ExerciseMetricUnit = 'reps' | 'repsPerSide' | 'seconds';
export type ExerciseEquipmentType = 'bodyweight' | 'dumbbells' | 'barbell' | 'machine';

export interface ExerciseTechnicalGuide {
  primaryMuscles: string[];
  secondaryMuscles: string[];
  setupInstructions: string;
  executionCue: string;
  commonMistake: string;
  tempoEccentricSeconds: number;
  tempoIsometricSeconds: number;
  tempoConcentricSeconds: number;
}

export interface WorkoutSet {
  id: string;
  setNumber: number;
  targetKilos: number;
  targetReps: number;
  actualKilos: number;
  actualReps: number;
  isCompleted: boolean;
  restSeconds: number;
}

export interface Exercise {
  id: string;
  catalogId?: string;
  name: string;
  summary: string;
  targetValueText: string;
  coachTip: string;
  sets: WorkoutSet[];
  isCompleted: boolean;
  metricUnit: ExerciseMetricUnit;
  equipmentType: ExerciseEquipmentType;
  supersetGroup?: string;
  technicalGuide?: ExerciseTechnicalGuide;
}

export type DayStatus = 'Hecho' | 'Hoy' | 'Plan' | 'Descanso';

export interface DailyWorkout {
  id: string;
  dayOfWeekLetter: string;
  dayOfWeekName: string;
  dayNumberInPlan: number | null;
  title: string;
  summary: string;
  targetMinutes: number;
  targetCalories: number;
  muscleGroups: string[];
  status: DayStatus;
  exercises: Exercise[];
}

export interface WorkoutPlan {
  id: string;
  title: string;
  weekNumber: number;
  days: DailyWorkout[];
  createdAt: string; // ISO 8601 string
  mesocycleWeek: number;
  isDeloadWeek: boolean;
}

export interface WeightEntry {
  id: string;
  weightKg: number;
  date: string; // ISO 8601 string
  note?: string;
}

export type PerceivedEffort = 'Fácil' | 'Justo' | 'Duro';

export interface ExercisePerformanceSummary {
  exerciseName: string;
  progressionText: string;
  isPositive: boolean;
}

export interface WorkoutSessionRecord {
  id: string;
  workoutId: string;
  workoutTitle: string;
  date: string;
  durationSeconds: number;
  completedSetsCount: number;
  totalSetsCount: number;
  completedExercisesCount: number;
  totalExercisesCount: number;
  exerciseSummaries: ExercisePerformanceSummary[];
  coachFeedback: string;
  perceivedEffort?: PerceivedEffort;
}

export type ExerciseProgressionCategory = 'compound' | 'accessory' | 'calisthenics' | 'isometric';

export interface ProgressionAdjustment {
  exerciseId: string;
  exerciseName: string;
  category: ExerciseProgressionCategory;
  currentKilos: number;
  nextKilos: number;
  currentReps: number;
  nextReps: number;
  isTimed: boolean;
  progressionDeltaText: string;
  summaryBadgeText: string;
  isPositive: boolean;
  reasonText: string;
}

export interface ExerciseCatalogItem {
  id: string;
  name: string;
  primaryMuscles?: string[];
  secondaryMuscles?: string[];
  setupInstructions?: string;
  executionCue?: string;
  commonMistake?: string;
  equipment?: string;
}

export type TabItem = 'hoy' | 'plan' | 'progreso' | 'perfil';
export type WeightRange = '1S' | '1M' | '3M' | '6M' | 'Todo';

export type SessionExecutionMode = 'sequential' | 'interleaved';

export type AppRoute =
  | { type: 'auth'; initialSignUp?: boolean }
  | { type: 'onboarding' }
  | { type: 'generatingPlan'; stageIndex?: number }
  | { type: 'planError'; message: string }
  | { type: 'mainApp' }
  | { type: 'activeSession'; workoutId: string }
  | { type: 'activeRest' }
  | { type: 'sessionSummary'; record: WorkoutSessionRecord; workout: DailyWorkout };

export interface ActiveSessionState {
  workout: DailyWorkout;
  currentExerciseIndex: number;
  currentSetIndex: number;
  executionMode: SessionExecutionMode;
  elapsedSeconds: number;
  setElapsedSeconds: number;
  isSetTimerRunning: boolean;
  isResting: boolean;
  restRemainingSeconds: number;
  restTotalSeconds: number;
  nextTransitionLabel?: string;
  sessionStartDate?: string;
  restEndDate?: string | null;
  lastSavedTimestamp?: string;
}

export type NotificationPermissionStatus =
  | 'default'
  | 'granted'
  | 'denied'
  | 'unsupported';

export interface NotificationSettings {
  enabled: boolean;
  reminderTime: string; // "HH:MM" 24h
  timezone: string;
  trainingDaysOnly: boolean;
  fcmToken?: string;
  permissionStatus: NotificationPermissionStatus;
  lastNotifiedDate?: string; // "YYYY-MM-DD"
  updatedAt: string;
}

export interface ForegroundPushMessage {
  id: string;
  title: string;
  body: string;
  workoutId?: string;
  receivedAt: string;
}
