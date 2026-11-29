import {
  User,
  signInWithPopup,
  signInWithEmailAndPassword,
  createUserWithEmailAndPassword,
  updateProfile,
  signOut,
  deleteUser,
} from 'firebase/auth';
import {
  collection,
  doc,
  getDoc,
  getDocs,
  onSnapshot,
  orderBy,
  query,
  setDoc,
  deleteDoc,
  increment,
  serverTimestamp,
  Timestamp,
  Unsubscribe,
} from 'firebase/firestore';
import { httpsCallable } from 'firebase/functions';
import {
  ActiveSessionState,
  DailyWorkout,
  ExerciseCatalogItem,
  ExperienceLevel,
  FitnessGoal,
  PerceivedEffort,
  TrainingEnvironment,
  UserProfile,
  WeightEntry,
  WorkoutPlan,
  WorkoutSessionRecord,
} from '../types/models';
import {
  auth,
  db,
  functions,
  googleProvider,
  handleFirestoreError,
  OperationType,
} from './firebase';
import { generateCustomPlan } from '../data/mockData';
import {
  applyProgressionsToPlan,
  calculateAdjustments,
} from '../engines/progressionEngine';

const INTERRUPTED_SESSION_STORAGE_KEY = 'pesocoach_interrupted_workout_session_v2';

// ============================================================================
// Normalization & Defensive Payload Sanitizers (synchronized with firestore.rules)
// ============================================================================

function clamp(value: number, min: number, max: number): number {
  if (!Number.isFinite(value)) return min;
  return Math.min(max, Math.max(min, value));
}

function toIsoDate(value: unknown, fallback = new Date().toISOString()): string {
  if (!value) return fallback;
  if (typeof value === 'string') {
    return /^\d{4}-\d{2}-\d{2}/.test(value) ? value.slice(0, 50) : fallback;
  }
  if (value instanceof Timestamp) {
    return value.toDate().toISOString();
  }
  if (typeof value === 'object' && value !== null && 'toDate' in value && typeof (value as { toDate: () => Date }).toDate === 'function') {
    return (value as { toDate: () => Date }).toDate().toISOString();
  }
  return fallback;
}

function sanitizeEmail(email: string, fallbackUid: string): string {
  const trimmed = (email || '').trim().slice(0, 255);
  const regex = /^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$/;
  if (regex.test(trimmed)) return trimmed;
  return `${fallbackUid.slice(0, 20).replace(/[^a-zA-Z0-9]/g, 'u')}@pesocoach.app`;
}

function sanitizeTrainingEnvironment(env?: string): TrainingEnvironment {
  if (env === 'bodyweightHome' || env === 'equipmentHome' || env === 'gym') {
    return env;
  }
  return 'equipmentHome';
}

export function buildFirestoreUserPayload(profile: UserProfile, uid: string): Record<string, unknown> {
  const payload: Record<string, unknown> = {
    id: uid,
    email: sanitizeEmail(profile.email, uid),
    name: (profile.name || 'Atleta').trim().slice(0, 100) || 'Atleta',
    currentWeight: Number(clamp(profile.currentWeight, 20.0, 400.0).toFixed(1)),
    targetWeight: Number(clamp(profile.targetWeight, 20.0, 400.0).toFixed(1)),
    heightCm: Math.round(clamp(profile.heightCm, 50, 300)),
    age: Math.round(clamp(profile.age, 13, 120)),
    primaryGoal: (profile.primaryGoal || 'Perder grasa').slice(0, 50),
    daysPerWeek: Math.round(clamp(profile.daysPerWeek, 1, 7)),
    experienceLevel: (profile.experienceLevel || 'Intermedio').slice(0, 50),
    availableEquipment: (profile.availableEquipment || []).slice(0, 30).map((s) => String(s).slice(0, 60)),
    completedSessionsCount: Math.round(clamp(profile.completedSessionsCount ?? 0, 0, 100000)),
    memberSince: toIsoDate(profile.memberSince),
    updatedAt: new Date().toISOString(),
    trainingEnvironment: sanitizeTrainingEnvironment(profile.trainingEnvironment),
    isSilentMode: Boolean(profile.isSilentMode),
  };

  if (profile.currentPlanId && profile.currentPlanId.trim().length > 0) {
    payload.currentPlanId = profile.currentPlanId.trim().slice(0, 100);
  }
  return payload;
}

export function parseUserProfile(uid: string, data: Record<string, unknown>): UserProfile {
  return {
    id: typeof data.id === 'string' ? data.id : uid,
    email: typeof data.email === 'string' ? data.email : '',
    name: typeof data.name === 'string' && data.name.length > 0 ? data.name : 'Atleta',
    currentWeight: typeof data.currentWeight === 'number' ? data.currentWeight : 78.0,
    targetWeight: typeof data.targetWeight === 'number' ? data.targetWeight : 73.0,
    heightCm: typeof data.heightCm === 'number' ? data.heightCm : 175,
    age: typeof data.age === 'number' ? data.age : 30,
    primaryGoal: (data.primaryGoal as FitnessGoal) || 'Perder grasa',
    daysPerWeek: typeof data.daysPerWeek === 'number' ? data.daysPerWeek : 4,
    experienceLevel: (data.experienceLevel as ExperienceLevel) || 'Intermedio',
    availableEquipment: Array.isArray(data.availableEquipment)
      ? data.availableEquipment.map(String)
      : ['Mancuernas'],
    completedSessionsCount:
      typeof data.completedSessionsCount === 'number' ? data.completedSessionsCount : 0,
    memberSince: toIsoDate(data.memberSince),
    currentPlanId: typeof data.currentPlanId === 'string' ? data.currentPlanId : undefined,
    updatedAt: data.updatedAt ? toIsoDate(data.updatedAt) : undefined,
    hasCompletedOnboarding: true,
    trainingEnvironment: sanitizeTrainingEnvironment(
      typeof data.trainingEnvironment === 'string' ? data.trainingEnvironment : undefined
    ),
    isSilentMode: Boolean(data.isSilentMode),
  };
}

export function buildFirestoreWeightPayload(entry: WeightEntry): Record<string, unknown> {
  const payload: Record<string, unknown> = {
    id: entry.id.slice(0, 100),
    weightKg: Number(clamp(entry.weightKg, 20.0, 400.0).toFixed(1)),
    date: toIsoDate(entry.date),
  };
  if (entry.note && entry.note.trim().length > 0) {
    payload.note = entry.note.trim().slice(0, 500);
  }
  return payload;
}

function isPlainObject(value: unknown): value is Record<string, unknown> {
  if (typeof value !== 'object' || value === null) return false;
  const proto = Object.getPrototypeOf(value);
  return proto === Object.prototype || proto === null;
}

/**
 * Recursively strips `undefined` properties from plain objects and arrays
 * while preserving Firestore sentinels (FieldValue, Timestamp) and Date objects.
 */
function stripUndefinedDeep<T>(value: T): T {
  if (Array.isArray(value)) {
    return value
      .filter((item) => item !== undefined)
      .map((item) => stripUndefinedDeep(item)) as unknown as T;
  }
  if (isPlainObject(value)) {
    const cleaned: Record<string, unknown> = {};
    for (const [key, val] of Object.entries(value)) {
      if (val !== undefined) {
        cleaned[key] = stripUndefinedDeep(val);
      }
    }
    return cleaned as T;
  }
  return value;
}

export function buildFirestorePlanPayload(plan: WorkoutPlan): Record<string, unknown> {
  return stripUndefinedDeep({
    id: plan.id.slice(0, 100),
    title: (plan.title || 'Tu semana').trim().slice(0, 100),
    weekNumber: Math.round(clamp(plan.weekNumber || 1, 1, 520)),
    days: (plan.days || []).slice(0, 14),
    createdAt: toIsoDate(plan.createdAt),
    mesocycleWeek: Math.round(clamp(plan.mesocycleWeek || 1, 1, 4)),
    isDeloadWeek: Boolean(plan.isDeloadWeek),
  });
}

export function buildFirestoreSessionPayload(record: WorkoutSessionRecord): Record<string, unknown> {
  const payload: Record<string, unknown> = {
    id: record.id.slice(0, 100),
    workoutId: record.workoutId.slice(0, 100),
    workoutTitle: (record.workoutTitle || 'Sesión').slice(0, 100),
    date: toIsoDate(record.date),
    durationSeconds: Math.round(clamp(record.durationSeconds, 0, 86400)),
    completedSetsCount: Math.round(clamp(record.completedSetsCount, 0, 500)),
    totalSetsCount: Math.round(clamp(record.totalSetsCount, 0, 500)),
    completedExercisesCount: Math.round(clamp(record.completedExercisesCount, 0, 100)),
    totalExercisesCount: Math.round(clamp(record.totalExercisesCount, 0, 100)),
    exerciseSummaries: (record.exerciseSummaries || []).slice(0, 50),
    coachFeedback: (record.coachFeedback || '').slice(0, 2000),
  };
  if (record.perceivedEffort) {
    payload.perceivedEffort = String(record.perceivedEffort).slice(0, 50);
  }
  return stripUndefinedDeep(payload);
}

function normalizeWorkoutPlan(raw: Record<string, unknown>, fallbackId: string): WorkoutPlan {
  const days = Array.isArray(raw.days) ? (raw.days as DailyWorkout[]) : [];
  return {
    id: typeof raw.id === 'string' && raw.id ? raw.id : fallbackId,
    title: typeof raw.title === 'string' && raw.title ? raw.title : 'Tu semana',
    weekNumber: typeof raw.weekNumber === 'number' ? raw.weekNumber : 1,
    mesocycleWeek: typeof raw.mesocycleWeek === 'number' ? clamp(Math.round(raw.mesocycleWeek), 1, 4) : 1,
    isDeloadWeek: Boolean(raw.isDeloadWeek),
    createdAt: toIsoDate(raw.createdAt),
    days: days.map((d, idx) => ({
      id: d.id || `day_${idx}`,
      dayOfWeekLetter: d.dayOfWeekLetter || 'L',
      dayOfWeekName: d.dayOfWeekName || 'Día',
      dayNumberInPlan: typeof d.dayNumberInPlan === 'number' ? d.dayNumberInPlan : null,
      title: d.title || 'Descanso',
      summary: d.summary || '',
      targetMinutes: typeof d.targetMinutes === 'number' ? d.targetMinutes : 0,
      targetCalories: typeof d.targetCalories === 'number' ? d.targetCalories : 0,
      muscleGroups: Array.isArray(d.muscleGroups) ? d.muscleGroups : [],
      status: d.status || 'Plan',
      exercises: Array.isArray(d.exercises)
        ? d.exercises.map((ex, eIdx) => ({
            id: ex.id || `ex_${idx}_${eIdx}`,
            ...(typeof ex.catalogId === 'string' && ex.catalogId ? { catalogId: ex.catalogId } : {}),
            name: ex.name || 'Ejercicio',
            summary: ex.summary || `${ex.sets?.length ?? 3} series`,
            targetValueText: ex.targetValueText || 'Corporal',
            coachTip: ex.coachTip || 'Controla la técnica y respira en cada repetición.',
            isCompleted: Boolean(ex.isCompleted),
            metricUnit: ex.metricUnit || 'reps',
            equipmentType: ex.equipmentType || 'bodyweight',
            ...(typeof ex.supersetGroup === 'string' && ex.supersetGroup
              ? { supersetGroup: ex.supersetGroup }
              : {}),
            ...(ex.technicalGuide ? { technicalGuide: stripUndefinedDeep(ex.technicalGuide) } : {}),
            sets: Array.isArray(ex.sets)
              ? ex.sets.map((s, sIdx) => ({
                  id: s.id || `set_${idx}_${eIdx}_${sIdx}`,
                  setNumber: typeof s.setNumber === 'number' ? s.setNumber : sIdx + 1,
                  targetKilos: typeof s.targetKilos === 'number' ? s.targetKilos : 0,
                  targetReps: typeof s.targetReps === 'number' ? s.targetReps : 10,
                  actualKilos: typeof s.actualKilos === 'number' ? s.actualKilos : s.targetKilos ?? 0,
                  actualReps: typeof s.actualReps === 'number' ? s.actualReps : s.targetReps ?? 10,
                  isCompleted: Boolean(s.isCompleted),
                  restSeconds: typeof s.restSeconds === 'number' ? s.restSeconds : 90,
                }))
              : [],
          }))
        : [],
    })),
  };
}

// ============================================================================
// Authentication
// ============================================================================

export async function signInWithGooglePopup(): Promise<User> {
  const result = await signInWithPopup(auth, googleProvider);
  return result.user;
}

export async function signInWithEmail(email: string, password: string): Promise<User> {
  const result = await signInWithEmailAndPassword(auth, email.trim(), password);
  return result.user;
}

export async function signUpWithEmail(name: string, email: string, password: string): Promise<User> {
  const result = await createUserWithEmailAndPassword(auth, email.trim(), password);
  if (name.trim()) {
    await updateProfile(result.user, { displayName: name.trim().slice(0, 100) });
  }
  return result.user;
}

export async function signOutUser(): Promise<void> {
  await signOut(auth);
}

// ============================================================================
// User Profile Service
// ============================================================================

export async function fetchUserProfile(uid: string): Promise<UserProfile | null> {
  const path = `users/${uid}`;
  try {
    const snap = await getDoc(doc(db, 'users', uid));
    if (!snap.exists()) return null;
    return parseUserProfile(uid, snap.data());
  } catch (error) {
    handleFirestoreError(error, OperationType.GET, path);
  }
}

export function subscribeToUserProfile(
  uid: string,
  onData: (profile: UserProfile | null) => void,
  onError?: (err: Error) => void
): Unsubscribe {
  const path = `users/${uid}`;
  return onSnapshot(
    doc(db, 'users', uid),
    (snap) => {
      if (!snap.exists()) {
        onData(null);
      } else {
        onData(parseUserProfile(uid, snap.data()));
      }
    },
    (error) => {
      try {
        handleFirestoreError(error, OperationType.GET, path);
      } catch (wrapped) {
        if (onError && wrapped instanceof Error) onError(wrapped);
      }
    }
  );
}

export async function saveUserProfileToFirestore(uid: string, profile: UserProfile): Promise<void> {
  const path = `users/${uid}`;
  try {
    const payload = buildFirestoreUserPayload(profile, uid);
    await setDoc(doc(db, 'users', uid), payload, { merge: true });
  } catch (error) {
    handleFirestoreError(error, OperationType.WRITE, path);
  }
}

// ============================================================================
// Weight Service
// ============================================================================

export function subscribeToWeights(
  uid: string,
  onData: (entries: WeightEntry[]) => void,
  onError?: (err: Error) => void
): Unsubscribe {
  const path = `users/${uid}/weights`;
  const q = query(collection(db, 'users', uid, 'weights'), orderBy('date', 'asc'));
  return onSnapshot(
    q,
    (snapshot) => {
      const items: WeightEntry[] = snapshot.docs.map((d) => {
        const data = d.data();
        return {
          id: typeof data.id === 'string' ? data.id : d.id,
          weightKg: typeof data.weightKg === 'number' ? data.weightKg : 0,
          date: toIsoDate(data.date),
          note: typeof data.note === 'string' ? data.note : undefined,
        };
      });
      onData(items);
    },
    (error) => {
      try {
        handleFirestoreError(error, OperationType.LIST, path);
      } catch (wrapped) {
        if (onError && wrapped instanceof Error) onError(wrapped);
      }
    }
  );
}

export async function saveWeightEntryToFirestore(
  uid: string,
  entry: WeightEntry,
  fullProfile?: UserProfile
): Promise<void> {
  const path = `users/${uid}/weights/${entry.id}`;
  try {
    const payload = buildFirestoreWeightPayload(entry);
    await setDoc(doc(db, 'users', uid, 'weights', entry.id), payload, { merge: true });

    if (fullProfile) {
      const updatedUser = buildFirestoreUserPayload(
        { ...fullProfile, currentWeight: entry.weightKg },
        uid
      );
      await setDoc(doc(db, 'users', uid), updatedUser, { merge: true });
    }
  } catch (error) {
    handleFirestoreError(error, OperationType.WRITE, path);
  }
}

// ============================================================================
// Workout Plan Service & Cloud Function Bridge (europe-west1)
// ============================================================================

export function subscribeToPlans(
  uid: string,
  currentPlanId: string | undefined,
  onData: (plan: WorkoutPlan | null, allPlans: WorkoutPlan[]) => void,
  onError?: (err: Error) => void
): Unsubscribe {
  const path = `users/${uid}/plans`;
  const q = query(collection(db, 'users', uid, 'plans'), orderBy('createdAt', 'desc'));
  return onSnapshot(
    q,
    (snapshot) => {
      const allPlans = snapshot.docs.map((d) => normalizeWorkoutPlan(d.data(), d.id));
      if (allPlans.length === 0) {
        onData(null, []);
        return;
      }
      const active =
        (currentPlanId ? allPlans.find((p) => p.id === currentPlanId) : undefined) ?? allPlans[0];
      onData(active, allPlans);
    },
    (error) => {
      try {
        handleFirestoreError(error, OperationType.LIST, path);
      } catch (wrapped) {
        if (onError && wrapped instanceof Error) onError(wrapped);
      }
    }
  );
}

export async function saveWorkoutPlanToFirestore(
  uid: string,
  plan: WorkoutPlan,
  profile?: UserProfile
): Promise<void> {
  const path = `users/${uid}/plans/${plan.id}`;
  try {
    const payload = buildFirestorePlanPayload(plan);
    await setDoc(doc(db, 'users', uid, 'plans', plan.id), payload, { merge: true });
    if (profile) {
      const userPayload = buildFirestoreUserPayload({ ...profile, currentPlanId: plan.id }, uid);
      await setDoc(doc(db, 'users', uid), userPayload, { merge: true });
    }
  } catch (error) {
    handleFirestoreError(error, OperationType.WRITE, path);
  }
}

export async function generatePlanHybrid(
  profile: UserProfile,
  uid: string | null,
  variant = 0,
  weekNumber = 1
): Promise<{
  plan: WorkoutPlan;
  source: 'gemini_ai' | 'cloud_function' | 'local_engine';
}> {
  // 1. Primary path: Full-stack server-side Gemini API (/api/generate-workout-plan)
  // Executes the exact 4-module biomechanical pipeline + CANONICAL_CATALOG without CORS issues.
  if (typeof fetch !== 'undefined') {
    try {
      const response = await fetch('/api/generate-workout-plan', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({
          userProfile: {
            primaryGoal: profile.primaryGoal,
            experienceLevel: profile.experienceLevel,
            currentWeight: profile.currentWeight,
            targetWeight: profile.targetWeight,
            heightCm: profile.heightCm,
            age: profile.age,
            daysPerWeek: profile.daysPerWeek,
            availableEquipment: profile.availableEquipment,
            trainingEnvironment: profile.trainingEnvironment,
            isSilentMode: profile.isSilentMode,
          },
          weekNumber,
          variant,
        }),
      });

      if (response.ok) {
        const data = (await response.json()) as {
          success?: boolean;
          plan?: Record<string, unknown>;
          source?: string;
        };
        if (data.success && data.plan) {
          const aiPlan = normalizeWorkoutPlan(
            data.plan,
            (data.plan.id as string) || `plan_ai_${Date.now().toString(36)}`
          );
          if (uid && auth.currentUser) {
            await saveWorkoutPlanToFirestore(uid, aiPlan, profile);
          }
          return {
            plan: aiPlan,
            source: data.source === 'gemini_ai' ? 'gemini_ai' : 'local_engine',
          };
        }
      }
    } catch (apiErr) {
      console.warn(
        '[PesoCoach] Ruta /api/generate-workout-plan no accesible, intentando Cloud Function:',
        apiErr instanceof Error ? apiErr.message : String(apiErr)
      );
    }
  }

  // 2. Secondary path: Firebase Cloud Function (europe-west1) for standalone mobile builds
  if (uid && auth.currentUser) {
    try {
      const callable = httpsCallable<
        { userProfile: Record<string, unknown> },
        { success?: boolean; plan?: Record<string, unknown> }
      >(functions, 'generateWorkoutPlan');

      const result = await callable({
        userProfile: {
          primaryGoal: profile.primaryGoal,
          experienceLevel: profile.experienceLevel,
          currentWeight: profile.currentWeight,
          targetWeight: profile.targetWeight,
          heightCm: profile.heightCm,
          age: profile.age,
          daysPerWeek: profile.daysPerWeek,
          availableEquipment: profile.availableEquipment,
          trainingEnvironment: profile.trainingEnvironment,
          isSilentMode: profile.isSilentMode,
        },
      });

      if (result.data?.success && result.data.plan) {
        const remotePlan = normalizeWorkoutPlan(
          result.data.plan,
          (result.data.plan.id as string) || `plan_cf_${Date.now().toString(36)}`
        );
        await saveWorkoutPlanToFirestore(uid, remotePlan, profile);
        return { plan: remotePlan, source: 'cloud_function' };
      }
    } catch (err) {
      console.warn(
        '[PesoCoach] Cloud Function generateWorkoutPlan no disponible, usando motor local:',
        err instanceof Error ? err.message : String(err)
      );
    }
  }

  // 3. Offline deterministic adaptive local engine fallback
  const localPlan = generateCustomPlan(profile, variant);
  if (uid && auth.currentUser) {
    await saveWorkoutPlanToFirestore(uid, localPlan, profile);
  }
  return { plan: localPlan, source: 'local_engine' };
}

// ============================================================================
// Workout Sessions & Active Session Recovery
// ============================================================================

export function subscribeToSessions(
  uid: string,
  onData: (records: WorkoutSessionRecord[]) => void,
  onError?: (err: Error) => void
): Unsubscribe {
  const path = `users/${uid}/sessions`;
  const q = query(collection(db, 'users', uid, 'sessions'), orderBy('date', 'desc'));
  return onSnapshot(
    q,
    (snapshot) => {
      const records: WorkoutSessionRecord[] = snapshot.docs.map((d) => {
        const data = d.data();
        return {
          id: typeof data.id === 'string' ? data.id : d.id,
          workoutId: typeof data.workoutId === 'string' ? data.workoutId : '',
          workoutTitle: typeof data.workoutTitle === 'string' ? data.workoutTitle : 'Sesión',
          date: toIsoDate(data.date),
          durationSeconds: typeof data.durationSeconds === 'number' ? data.durationSeconds : 0,
          completedSetsCount: typeof data.completedSetsCount === 'number' ? data.completedSetsCount : 0,
          totalSetsCount: typeof data.totalSetsCount === 'number' ? data.totalSetsCount : 0,
          completedExercisesCount:
            typeof data.completedExercisesCount === 'number' ? data.completedExercisesCount : 0,
          totalExercisesCount:
            typeof data.totalExercisesCount === 'number' ? data.totalExercisesCount : 0,
          exerciseSummaries: Array.isArray(data.exerciseSummaries) ? data.exerciseSummaries : [],
          coachFeedback: typeof data.coachFeedback === 'string' ? data.coachFeedback : '',
          perceivedEffort: data.perceivedEffort as PerceivedEffort | undefined,
        };
      });
      onData(records);
    },
    (error) => {
      try {
        handleFirestoreError(error, OperationType.LIST, path);
      } catch (wrapped) {
        if (onError && wrapped instanceof Error) onError(wrapped);
      }
    }
  );
}

export async function saveCompletedSessionToFirestore(
  uid: string,
  record: WorkoutSessionRecord,
  updatedPlan: WorkoutPlan,
  profile: UserProfile
): Promise<void> {
  const sessionPath = `users/${uid}/sessions/${record.id}`;
  try {
    await setDoc(
      doc(db, 'users', uid, 'sessions', record.id),
      buildFirestoreSessionPayload(record)
    );
    await setDoc(
      doc(db, 'users', uid, 'plans', updatedPlan.id),
      buildFirestorePlanPayload(updatedPlan),
      { merge: true }
    );
    await setDoc(
      doc(db, 'users', uid),
      {
        ...buildFirestoreUserPayload(profile, uid),
        completedSessionsCount: increment(1),
      },
      { merge: true }
    );
  } catch (error) {
    handleFirestoreError(error, OperationType.WRITE, sessionPath);
  }
}

export async function applyProgressionToFirestore(
  uid: string,
  effort: PerceivedEffort,
  record: WorkoutSessionRecord,
  plan: WorkoutPlan,
  workout: DailyWorkout
): Promise<WorkoutPlan> {
  const adjustments = calculateAdjustments(workout, effort);
  const progressivePlan = applyProgressionsToPlan(plan, record.workoutId, adjustments);

  const sessionPath = `users/${uid}/sessions/${record.id}`;
  try {
    await setDoc(
      doc(db, 'users', uid, 'sessions', record.id),
      buildFirestoreSessionPayload({ ...record, perceivedEffort: effort }),
      { merge: true }
    );
    await setDoc(
      doc(db, 'users', uid, 'plans', progressivePlan.id),
      buildFirestorePlanPayload(progressivePlan),
      { merge: true }
    );
  } catch (error) {
    handleFirestoreError(error, OperationType.UPDATE, sessionPath);
  }
  return progressivePlan;
}

export function persistActiveSessionLocalAndRemote(
  state: ActiveSessionState | null,
  uid: string | null,
  syncRemote = true
): void {
  if (!state) {
    clearActiveSessionLocalAndRemote(uid);
    return;
  }

  const stamped: ActiveSessionState = {
    ...state,
    lastSavedTimestamp: new Date().toISOString(),
  };

  try {
    if (typeof localStorage !== 'undefined') {
      localStorage.setItem(INTERRUPTED_SESSION_STORAGE_KEY, JSON.stringify(stamped));
    }
  } catch {
    // Ignore storage quota errors
  }

  if (syncRemote && uid && auth.currentUser) {
    const remoteState = {
      workoutId: state.workout.id.slice(0, 100),
      workoutTitle: state.workout.title.slice(0, 100),
      currentExerciseIndex: state.currentExerciseIndex,
      currentSetIndex: state.currentSetIndex,
      elapsedSeconds: state.elapsedSeconds,
      isResting: state.isResting,
      lastSaved: serverTimestamp(),
    };
    setDoc(doc(db, 'users', uid, 'activeSession', 'current'), remoteState).catch((err) => {
      console.warn('[PesoCoach] No se pudo sincronizar activeSession/current:', err);
    });
  }
}

export function loadInterruptedSessionLocal(): ActiveSessionState | null {
  try {
    if (typeof localStorage === 'undefined') return null;
    const raw = localStorage.getItem(INTERRUPTED_SESSION_STORAGE_KEY);
    if (!raw) return null;
    const parsed = JSON.parse(raw) as ActiveSessionState;
    if (parsed.lastSavedTimestamp) {
      const ageMs = Date.now() - new Date(parsed.lastSavedTimestamp).getTime();
      if (ageMs > 24 * 60 * 60 * 1000) {
        localStorage.removeItem(INTERRUPTED_SESSION_STORAGE_KEY);
        return null;
      }
    }
    return parsed;
  } catch {
    return null;
  }
}

export function clearActiveSessionLocalAndRemote(uid: string | null): void {
  try {
    if (typeof localStorage !== 'undefined') {
      localStorage.removeItem(INTERRUPTED_SESSION_STORAGE_KEY);
    }
  } catch {
    // ignore
  }
  if (uid && auth.currentUser) {
    deleteDoc(doc(db, 'users', uid, 'activeSession', 'current')).catch(() => {
      // ignore if doc doesn't exist
    });
  }
}

// ============================================================================
// Canonical Exercise Catalog (Read-only for authenticated users)
// ============================================================================

export async function fetchCanonicalExerciseCatalog(): Promise<ExerciseCatalogItem[]> {
  if (!auth.currentUser) return [];
  try {
    const snap = await getDocs(collection(db, 'exercise_catalog'));
    return snap.docs.map((d) => ({
      id: d.id,
      name: String(d.data().name || d.id),
      primaryMuscles: Array.isArray(d.data().primaryMuscles) ? d.data().primaryMuscles : undefined,
      secondaryMuscles: Array.isArray(d.data().secondaryMuscles) ? d.data().secondaryMuscles : undefined,
      setupInstructions: typeof d.data().setupInstructions === 'string' ? d.data().setupInstructions : undefined,
      executionCue: typeof d.data().executionCue === 'string' ? d.data().executionCue : undefined,
      commonMistake: typeof d.data().commonMistake === 'string' ? d.data().commonMistake : undefined,
      equipment: typeof d.data().equipment === 'string' ? d.data().equipment : undefined,
    }));
  } catch {
    return [];
  }
}

// ============================================================================
// GDPR Export & Cascading Account Deletion
// ============================================================================

export function buildGdprExportPayload(
  profile: UserProfile,
  weights: WeightEntry[],
  plans: WorkoutPlan[],
  sessions: WorkoutSessionRecord[]
): string {
  return JSON.stringify(
    {
      app: 'PesoCoach',
      exportedAt: new Date().toISOString(),
      profile,
      weights,
      plans,
      sessions,
    },
    null,
    2
  );
}

export async function deleteAccountAndAllUserData(uid: string): Promise<void> {
  const subcollections = [
    'weights',
    'plans',
    'sessions',
    'activeSession',
    'notificationSettings',
  ] as const;
  for (const sub of subcollections) {
    const colPath = `users/${uid}/${sub}`;
    try {
      const snap = await getDocs(collection(db, 'users', uid, sub));
      await Promise.all(snap.docs.map((d) => deleteDoc(d.ref)));
    } catch (error) {
      handleFirestoreError(error, OperationType.DELETE, colPath);
    }
  }

  try {
    await deleteDoc(doc(db, 'users', uid));
  } catch (error) {
    handleFirestoreError(error, OperationType.DELETE, `users/${uid}`);
  }

  clearActiveSessionLocalAndRemote(null);

  if (auth.currentUser && auth.currentUser.uid === uid) {
    await deleteUser(auth.currentUser);
  }
}
