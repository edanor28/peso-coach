import React, { useEffect, useRef, useState } from 'react';
import {
  View,
  Text,
  Pressable,
  ActivityIndicator,
  StyleSheet,
  useWindowDimensions,
} from 'react-native';
import { Bell, X } from 'lucide-react';
import { onAuthStateChanged, User } from 'firebase/auth';
import {
  ActiveSessionState,
  AppRoute,
  DailyWorkout,
  Exercise,
  ExercisePerformanceSummary,
  ForegroundPushMessage,
  NotificationSettings,
  PerceivedEffort,
  SessionExecutionMode,
  TabItem,
  UserProfile,
  WeightEntry,
  WorkoutPlan,
  WorkoutSessionRecord,
} from './types/models';
import {
  MOCK_USER_EDUARDO,
  createMockWeekPlan,
  createMockWeightEntries,
  generateCustomPlan,
} from './data/mockData';
import {
  applyProgressionsToPlan,
  calculateAdjustments,
} from './engines/progressionEngine';
import {
  computeNextStepAfterCompletedSet,
  hasNativeSupersets,
} from './engines/supersetEngine';
import { auth, testFirestoreConnection } from './services/firebase';
import {
  applyProgressionToFirestore,
  buildGdprExportPayload,
  clearActiveSessionLocalAndRemote,
  deleteAccountAndAllUserData,
  fetchUserProfile,
  generatePlanHybrid,
  loadInterruptedSessionLocal,
  persistActiveSessionLocalAndRemote,
  saveCompletedSessionToFirestore,
  saveUserProfileToFirestore,
  saveWeightEntryToFirestore,
  signInWithEmail,
  signInWithGooglePopup,
  signOutUser,
  signUpWithEmail,
  subscribeToPlans,
  subscribeToSessions,
  subscribeToUserProfile,
  subscribeToWeights,
} from './services/firestoreServices';
import {
  buildNextReminderPreview,
  getTodayPendingWorkout,
  loadLocalNotificationSettings,
  registerFcmPushNotifications,
  saveLocalNotificationSettings,
  saveNotificationSettingsToFirestore,
  showWorkoutBrowserNotification,
  subscribeForegroundFcmMessages,
  subscribeToNotificationSettings,
} from './services/messagingService';
import { Palette, Radii } from './theme/palette';
import { ErrorBoundary } from './components/ErrorBoundary';
import {
  AmbientBackground,
  DesktopTopNav,
  FloatingTabBar,
} from './components/RNDesignSystem';
import {
  AuthScreen,
  GeneratingPlanScreen,
  OnboardingScreen,
  PlanErrorScreen,
} from './screens/AuthOnboardingScreens';
import { HoyScreen } from './screens/HoyScreen';
import { PlanScreen } from './screens/PlanScreen';
import { ProgressScreen } from './screens/ProgressScreen';
import { ProfileScreen } from './screens/ProfileScreen';
import {
  ActiveSessionScreen,
  ExerciseGuideModal,
  RestScreen,
  SessionSummaryScreen,
} from './screens/SessionScreens';

const PesoCoachRoot: React.FC = () => {
  const { width } = useWindowDimensions();
  const isDesktop = width >= 900;

  const [authReady, setAuthReady] = useState(false);
  const [firebaseUser, setFirebaseUser] = useState<User | null>(null);
  const [isDemoMode, setIsDemoMode] = useState(false);

  const [route, setRoute] = useState<AppRoute>({ type: 'auth' });
  const [activeTab, setActiveTab] = useState<TabItem>('hoy');

  const [profile, setProfile] = useState<UserProfile>(MOCK_USER_EDUARDO);
  const [plan, setPlan] = useState<WorkoutPlan>(() => createMockWeekPlan());
  const [allPlans, setAllPlans] = useState<WorkoutPlan[]>([]);
  const [planSource, setPlanSource] = useState<
    'gemini_ai' | 'cloud_function' | 'local_engine' | 'firestore'
  >('local_engine');
  const [planVariant, setPlanVariant] = useState(0);
  const [weights, setWeights] = useState<WeightEntry[]>(() => createMockWeightEntries());
  const [sessions, setSessions] = useState<WorkoutSessionRecord[]>([]);

  const [activeSession, setActiveSession] = useState<ActiveSessionState | null>(null);
  const [interruptedSession, setInterruptedSession] = useState<ActiveSessionState | null>(() =>
    loadInterruptedSessionLocal()
  );
  const [previewGuideExercise, setPreviewGuideExercise] = useState<Exercise | null>(null);
  const [notificationSettings, setNotificationSettings] = useState<NotificationSettings>(() =>
    loadLocalNotificationSettings()
  );
  const [foregroundBanner, setForegroundBanner] = useState<ForegroundPushMessage | null>(null);
  const [asyncError, setAsyncError] = useState<Error | null>(null);

  const sessionIntervalRef = useRef<ReturnType<typeof setInterval> | null>(null);

  // Propagate async Firestore listener errors into ErrorBoundary cleanly
  if (asyncError) {
    throw asyncError;
  }

  // Startup connection validation
  useEffect(() => {
    void testFirestoreConnection();
  }, []);

  // Firebase Auth listener
  useEffect(() => {
    const unsub = onAuthStateChanged(auth, async (user) => {
      setFirebaseUser(user);
      if (user) {
        setIsDemoMode(false);
        try {
          const existingProfile = await fetchUserProfile(user.uid);
          if (existingProfile) {
            setProfile(existingProfile);
            setRoute({ type: 'mainApp' });
          } else {
            setProfile({
              ...MOCK_USER_EDUARDO,
              id: user.uid,
              email: user.email || `${user.uid.slice(0, 12)}@pesocoach.app`,
              name: user.displayName || 'Atleta',
              completedSessionsCount: 0,
              memberSince: new Date().toISOString(),
              hasCompletedOnboarding: false,
            });
            setRoute({ type: 'onboarding' });
          }
        } catch (err) {
          if (err instanceof Error) setAsyncError(err);
        }
      } else if (!isDemoMode) {
        setRoute({ type: 'auth' });
      }
      setAuthReady(true);
    });
    return () => unsub();
  }, [isDemoMode]);

  // Real-time Firestore subscriptions when authenticated
  useEffect(() => {
    if (!firebaseUser) return;
    const uid = firebaseUser.uid;

    const unsubProfile = subscribeToUserProfile(
      uid,
      (remoteProfile) => {
        if (remoteProfile) {
          setProfile(remoteProfile);
        }
      },
      (err) => setAsyncError(err)
    );

    const unsubWeights = subscribeToWeights(
      uid,
      (remoteWeights) => {
        setWeights(remoteWeights);
      },
      (err) => setAsyncError(err)
    );

    const unsubSessions = subscribeToSessions(
      uid,
      (remoteSessions) => {
        setSessions(remoteSessions);
      },
      (err) => setAsyncError(err)
    );

    const unsubNotifs = subscribeToNotificationSettings(
      uid,
      (remoteSettings) => {
        if (remoteSettings) {
          setNotificationSettings(remoteSettings);
        }
      },
      (err) => setAsyncError(err)
    );

    return () => {
      unsubProfile();
      unsubWeights();
      unsubSessions();
      unsubNotifs();
    };
  }, [firebaseUser]);

  // Subscribe to foreground Firebase Cloud Messaging push messages
  useEffect(() => {
    let unsub: (() => void) | null = null;
    void subscribeForegroundFcmMessages((msg) => {
      setForegroundBanner(msg);
    }).then((fn) => {
      unsub = fn;
    });
    return () => {
      if (unsub) unsub();
    };
  }, []);

  // Client-side daily schedule check (fires exact-minute workout reminder while app is open)
  useEffect(() => {
    if (!notificationSettings.enabled) return;

    const checkSchedule = () => {
      const now = new Date();
      const hh = String(now.getHours()).padStart(2, '0');
      const mm = String(now.getMinutes()).padStart(2, '0');
      const currentHHMM = `${hh}:${mm}`;
      const todayKey = now.toISOString().slice(0, 10);

      if (currentHHMM !== notificationSettings.reminderTime) return;
      if (notificationSettings.lastNotifiedDate === todayKey) return;

      const todayWorkout = getTodayPendingWorkout(plan);
      if (notificationSettings.trainingDaysOnly && !todayWorkout) return;

      const title = todayWorkout
        ? `PesoCoach · ${todayWorkout.title}`
        : 'PesoCoach · Recordatorio diario';
      const body = todayWorkout
        ? `Es hora de entrenar (${todayWorkout.targetMinutes} min · ${todayWorkout.exercises.length} ejercicios).`
        : 'Revisa tu plan semanal y registra tu progreso de hoy.';

      const updated: NotificationSettings = {
        ...notificationSettings,
        lastNotifiedDate: todayKey,
        updatedAt: now.toISOString(),
      };
      setNotificationSettings(updated);
      if (firebaseUser) {
        void saveNotificationSettingsToFirestore(firebaseUser.uid, updated);
      } else {
        saveLocalNotificationSettings(updated);
      }

      void showWorkoutBrowserNotification(title, body);
      setForegroundBanner({
        id: `local_sched_${Date.now().toString(36)}`,
        title,
        body,
        workoutId: todayWorkout?.id,
        receivedAt: now.toISOString(),
      });
    };

    checkSchedule();
    const timer = setInterval(checkSchedule, 30000);
    return () => clearInterval(timer);
  }, [notificationSettings, plan, firebaseUser]);

  // Plan subscription keyed by user & currentPlanId
  useEffect(() => {
    if (!firebaseUser) return;
    const unsubPlans = subscribeToPlans(
      firebaseUser.uid,
      profile.currentPlanId,
      (activePlan, plansList) => {
        setAllPlans(plansList);
        if (activePlan) {
          setPlan(activePlan);
          setPlanSource('firestore');
        }
      },
      (err) => setAsyncError(err)
    );
    return () => unsubPlans();
  }, [firebaseUser, profile.currentPlanId]);

  // Active session elapsed & rest countdown tick
  useEffect(() => {
    if (sessionIntervalRef.current) {
      clearInterval(sessionIntervalRef.current);
      sessionIntervalRef.current = null;
    }

    if (!activeSession) return;

    sessionIntervalRef.current = setInterval(() => {
      setActiveSession((prev) => {
        if (!prev) return null;
        const nextElapsed = prev.sessionStartDate
          ? Math.max(0, Math.floor((Date.now() - new Date(prev.sessionStartDate).getTime()) / 1000))
          : prev.elapsedSeconds + 1;

        if (prev.isResting) {
          const nextRest = prev.restEndDate
            ? Math.max(0, Math.ceil((new Date(prev.restEndDate).getTime() - Date.now()) / 1000))
            : Math.max(0, prev.restRemainingSeconds - 1);

          if (nextRest <= 0) {
            const advanced = advanceAfterRest(prev);
            const updated: ActiveSessionState = {
              ...advanced,
              elapsedSeconds: nextElapsed,
            };
            persistActiveSessionLocalAndRemote(updated, firebaseUser?.uid ?? null, false);
            setRoute({ type: 'activeSession', workoutId: updated.workout.id });
            return updated;
          }

          return {
            ...prev,
            elapsedSeconds: nextElapsed,
            restRemainingSeconds: nextRest,
          };
        }

        const nextState: ActiveSessionState = {
          ...prev,
          elapsedSeconds: nextElapsed,
          setElapsedSeconds: prev.isSetTimerRunning
            ? prev.setElapsedSeconds + 1
            : prev.setElapsedSeconds,
        };
        if (nextElapsed % 10 === 0) {
          persistActiveSessionLocalAndRemote(nextState, firebaseUser?.uid ?? null, false);
        }
        return nextState;
      });
    }, 1000);

    return () => {
      if (sessionIntervalRef.current) {
        clearInterval(sessionIntervalRef.current);
      }
    };
  }, [Boolean(activeSession), firebaseUser?.uid]);

  const advanceAfterRest = (state: ActiveSessionState): ActiveSessionState => {
    const resolution = computeNextStepAfterCompletedSet(
      state.workout,
      state.currentExerciseIndex,
      state.currentSetIndex,
      state.executionMode
    );

    return {
      ...state,
      currentExerciseIndex: resolution.nextExerciseIndex,
      currentSetIndex: resolution.nextSetIndex,
      isResting: false,
      restRemainingSeconds: 0,
      restEndDate: null,
      setElapsedSeconds: 0,
      isSetTimerRunning: false,
      nextTransitionLabel: undefined,
    };
  };

  // ============================================================================
  // Handlers: Auth, Onboarding & Plan Generation
  // ============================================================================

  const handleEnterDemo = () => {
    setIsDemoMode(true);
    setProfile(MOCK_USER_EDUARDO);
    setPlan(createMockWeekPlan());
    setWeights(createMockWeightEntries());
    setRoute({ type: 'mainApp' });
  };

  const runPlanGeneration = async (targetProfile: UserProfile, variantOverride?: number) => {
    setRoute({ type: 'generatingPlan', stageIndex: 0 });
    const nextVariant = variantOverride ?? planVariant;

    let currentStage = 0;
    const stageInterval = setInterval(() => {
      currentStage = Math.min(3, currentStage + 1);
      setRoute((prev) =>
        prev.type === 'generatingPlan'
          ? { type: 'generatingPlan', stageIndex: currentStage }
          : prev
      );
    }, 520);

    const minVisibilityDelay = new Promise<void>((resolve) =>
      setTimeout(resolve, 1950)
    );

    try {
      const [{ plan: generated, source }] = await Promise.all([
        generatePlanHybrid(targetProfile, firebaseUser?.uid ?? null, nextVariant),
        minVisibilityDelay,
      ]);
      setRoute({ type: 'generatingPlan', stageIndex: 3 });
      await new Promise<void>((resolve) => setTimeout(resolve, 240));
      setPlan(generated);
      setPlanSource(source);
      setPlanVariant(nextVariant + 1);
      setProfile((prev) => ({ ...prev, currentPlanId: generated.id }));
      setRoute({ type: 'mainApp' });
    } catch (err) {
      setRoute({
        type: 'planError',
        message:
          err instanceof Error
            ? err.message
            : 'No pudimos generar tu plan semanal en este momento.',
      });
    } finally {
      clearInterval(stageInterval);
    }
  };

  const handleCompleteOnboarding = async (completedProfile: UserProfile) => {
    setProfile(completedProfile);
    if (firebaseUser) {
      await saveUserProfileToFirestore(firebaseUser.uid, completedProfile);
      const initialEntry: WeightEntry = {
        id: `w_init_${Date.now().toString(36)}`,
        weightKg: completedProfile.currentWeight,
        date: new Date().toISOString(),
        note: 'Peso inicial',
      };
      await saveWeightEntryToFirestore(firebaseUser.uid, initialEntry, completedProfile);
    } else {
      setWeights([
        {
          id: `w_init_${Date.now().toString(36)}`,
          weightKg: completedProfile.currentWeight,
          date: new Date().toISOString(),
          note: 'Peso inicial',
        },
      ]);
    }
    await runPlanGeneration(completedProfile, 0);
  };

  // ============================================================================
  // Handlers: Session Execution
  // ============================================================================

  const handleStartWorkout = (workout: DailyWorkout) => {
    const clonedWorkout: DailyWorkout = JSON.parse(JSON.stringify(workout));
    let initialEx = 0;
    let initialSet = 0;
    for (let eIdx = 0; eIdx < clonedWorkout.exercises.length; eIdx++) {
      const sIdx = clonedWorkout.exercises[eIdx].sets.findIndex((s) => !s.isCompleted);
      if (sIdx !== -1) {
        initialEx = eIdx;
        initialSet = sIdx;
        break;
      }
    }

    const firstRest =
      clonedWorkout.exercises[initialEx]?.sets[initialSet]?.restSeconds ?? 90;
    const defaultMode: SessionExecutionMode = hasNativeSupersets(clonedWorkout.exercises)
      ? 'interleaved'
      : 'sequential';

    const initialState: ActiveSessionState = {
      workout: clonedWorkout,
      currentExerciseIndex: initialEx,
      currentSetIndex: initialSet,
      elapsedSeconds: 0,
      isResting: false,
      restRemainingSeconds: firstRest,
      restTotalSeconds: firstRest,
      sessionStartDate: new Date().toISOString(),
      restEndDate: null,
      executionMode: defaultMode,
      setElapsedSeconds: 0,
      isSetTimerRunning: false,
    };

    setActiveSession(initialState);
    setInterruptedSession(null);
    persistActiveSessionLocalAndRemote(initialState, firebaseUser?.uid ?? null, true);
    setRoute({ type: 'activeSession', workoutId: clonedWorkout.id });
  };

  const handleResumeInterrupted = () => {
    if (!interruptedSession) return;
    const resumed: ActiveSessionState = {
      ...interruptedSession,
      executionMode:
        interruptedSession.executionMode ??
        (hasNativeSupersets(interruptedSession.workout.exercises)
          ? 'interleaved'
          : 'sequential'),
      setElapsedSeconds: interruptedSession.setElapsedSeconds ?? 0,
      isSetTimerRunning: false,
      sessionStartDate: new Date(
        Date.now() - interruptedSession.elapsedSeconds * 1000
      ).toISOString(),
    };
    setActiveSession(resumed);
    setInterruptedSession(null);
    if (resumed.isResting && resumed.restRemainingSeconds > 0) {
      setRoute({ type: 'activeRest' });
    } else {
      setRoute({ type: 'activeSession', workoutId: resumed.workout.id });
    }
  };

  const handleDiscardInterrupted = () => {
    setInterruptedSession(null);
    clearActiveSessionLocalAndRemote(firebaseUser?.uid ?? null);
  };

  const handleSelectExercise = (exIdx: number) => {
    setActiveSession((prev) => {
      if (!prev) return null;
      const targetEx = prev.workout.exercises[exIdx];
      const nextSet = targetEx ? Math.max(0, targetEx.sets.findIndex((s) => !s.isCompleted)) : 0;
      const updated: ActiveSessionState = {
        ...prev,
        currentExerciseIndex: exIdx,
        currentSetIndex: nextSet === -1 ? 0 : nextSet,
        setElapsedSeconds: 0,
        isSetTimerRunning: false,
      };
      persistActiveSessionLocalAndRemote(updated, firebaseUser?.uid ?? null, true);
      return updated;
    });
  };

  const handleToggleExecutionMode = (mode: SessionExecutionMode) => {
    setActiveSession((prev) => {
      if (!prev) return null;
      const updated: ActiveSessionState = {
        ...prev,
        executionMode: mode,
      };
      persistActiveSessionLocalAndRemote(updated, firebaseUser?.uid ?? null, true);
      return updated;
    });
  };

  const handleToggleSetTimer = () => {
    setActiveSession((prev) => {
      if (!prev) return null;
      return {
        ...prev,
        isSetTimerRunning: !prev.isSetTimerRunning,
      };
    });
  };

  const handleResetSetTimer = () => {
    setActiveSession((prev) => {
      if (!prev) return null;
      return {
        ...prev,
        setElapsedSeconds: 0,
        isSetTimerRunning: false,
      };
    });
  };

  const handleUpdateSet = (exIdx: number, setIdx: number, kilos: number, reps: number) => {
    setActiveSession((prev) => {
      if (!prev) return null;
      const nextWorkout: DailyWorkout = {
        ...prev.workout,
        exercises: prev.workout.exercises.map((ex, i) =>
          i !== exIdx
            ? ex
            : {
                ...ex,
                sets: ex.sets.map((s, j) =>
                  j !== setIdx ? s : { ...s, actualKilos: kilos, actualReps: reps }
                ),
              }
        ),
      };
      const updated = { ...prev, workout: nextWorkout };
      persistActiveSessionLocalAndRemote(updated, firebaseUser?.uid ?? null, true);
      return updated;
    });
  };

  const handleCompleteCurrentSet = () => {
    if (!activeSession) return;
    const exIdx = activeSession.currentExerciseIndex;
    const setIdx = activeSession.currentSetIndex;

    const nextWorkout: DailyWorkout = {
      ...activeSession.workout,
      exercises: activeSession.workout.exercises.map((ex, i) =>
        i !== exIdx
          ? ex
          : {
              ...ex,
              sets: ex.sets.map((s, j) =>
                j !== setIdx ? s : { ...s, isCompleted: true }
              ),
            }
      ),
    };

    const nextStep = computeNextStepAfterCompletedSet(
      nextWorkout,
      exIdx,
      setIdx,
      activeSession.executionMode
    );

    if (nextStep.allDone) {
      const updated: ActiveSessionState = {
        ...activeSession,
        workout: nextWorkout,
        isResting: false,
        restRemainingSeconds: 0,
        restEndDate: null,
        setElapsedSeconds: 0,
        isSetTimerRunning: false,
        nextTransitionLabel: undefined,
      };
      setActiveSession(updated);
      persistActiveSessionLocalAndRemote(updated, firebaseUser?.uid ?? null, true);
      return;
    }

    if (!nextStep.shouldRest) {
      // Interleaved superset partner transition (no rest between A1 -> A2)
      const updated: ActiveSessionState = {
        ...activeSession,
        workout: nextWorkout,
        currentExerciseIndex: nextStep.nextExerciseIndex,
        currentSetIndex: nextStep.nextSetIndex,
        isResting: false,
        restRemainingSeconds: 0,
        restEndDate: null,
        setElapsedSeconds: 0,
        isSetTimerRunning: false,
        nextTransitionLabel: nextStep.transitionLabel,
      };
      setActiveSession(updated);
      persistActiveSessionLocalAndRemote(updated, firebaseUser?.uid ?? null, true);
      setRoute({ type: 'activeSession', workoutId: updated.workout.id });
      return;
    }

    const updated: ActiveSessionState = {
      ...activeSession,
      workout: nextWorkout,
      isResting: true,
      restRemainingSeconds: nextStep.restSeconds,
      restTotalSeconds: nextStep.restSeconds,
      restEndDate: new Date(Date.now() + nextStep.restSeconds * 1000).toISOString(),
      setElapsedSeconds: 0,
      isSetTimerRunning: false,
      nextTransitionLabel: nextStep.transitionLabel,
    };

    setActiveSession(updated);
    persistActiveSessionLocalAndRemote(updated, firebaseUser?.uid ?? null, true);
    setRoute({ type: 'activeRest' });
  };

  const handleAdjustRest = (delta: number) => {
    setActiveSession((prev) => {
      if (!prev || !prev.isResting) return prev;
      const nextRemaining = prev.restRemainingSeconds + delta;
      if (nextRemaining <= 0) {
        const advanced = advanceAfterRest(prev);
        persistActiveSessionLocalAndRemote(advanced, firebaseUser?.uid ?? null, true);
        setRoute({ type: 'activeSession', workoutId: advanced.workout.id });
        return advanced;
      }
      const updated: ActiveSessionState = {
        ...prev,
        restRemainingSeconds: nextRemaining,
        restTotalSeconds: Math.max(prev.restTotalSeconds, nextRemaining),
        restEndDate: new Date(Date.now() + nextRemaining * 1000).toISOString(),
      };
      persistActiveSessionLocalAndRemote(updated, firebaseUser?.uid ?? null, true);
      return updated;
    });
  };

  const handleSkipRest = () => {
    setActiveSession((prev) => {
      if (!prev) return null;
      const advanced = advanceAfterRest(prev);
      persistActiveSessionLocalAndRemote(advanced, firebaseUser?.uid ?? null, true);
      setRoute({ type: 'activeSession', workoutId: advanced.workout.id });
      return advanced;
    });
  };

  const handleDiscardActiveSession = () => {
    setActiveSession(null);
    clearActiveSessionLocalAndRemote(firebaseUser?.uid ?? null);
    setRoute({ type: 'mainApp' });
  };

  const handleFinishSession = async () => {
    if (!activeSession) return;

    let completedSets = 0;
    let totalSets = 0;
    let completedExercises = 0;
    const summaries: ExercisePerformanceSummary[] = [];

    for (const ex of activeSession.workout.exercises) {
      const exDone = ex.sets.filter((s) => s.isCompleted).length;
      const exTotal = Math.max(1, ex.sets.length);
      completedSets += exDone;
      totalSets += ex.sets.length;

      if (exDone >= exTotal) {
        completedExercises += 1;
        const targetK = ex.sets[0]?.targetKilos ?? 0;
        const actualK = ex.sets[ex.sets.length - 1]?.actualKilos ?? targetK;
        const diff = actualK - targetK;
        summaries.push({
          exerciseName: ex.name,
          progressionText:
            diff > 0
              ? `+${Math.round(diff)} kg`
              : diff < 0
                ? `${Math.round(diff)} kg`
                : 'Completado',
          isPositive: diff >= 0,
        });
      } else if (exDone > 0) {
        summaries.push({
          exerciseName: ex.name,
          progressionText: `Incompleto (${exDone}/${exTotal} series)`,
          isPositive: false,
        });
      } else {
        summaries.push({
          exerciseName: ex.name,
          progressionText: `Saltado (0/${exTotal})`,
          isPositive: false,
        });
      }
    }

    const totalEx = activeSession.workout.exercises.length;
    const feedback =
      completedSets === 0
        ? 'Sesión finalizada sin series completadas. Descansa y vuelve con fuerza.'
        : completedExercises < totalEx
          ? `Completaste ${completedSets} de ${totalSets} series. Consolidaremos el volumen en la próxima sesión.`
          : 'Excelente sesión. Completaste todas las series con buen control técnico.';

    const record: WorkoutSessionRecord = {
      id: `sess_${Date.now().toString(36)}`,
      workoutId: activeSession.workout.id,
      workoutTitle: activeSession.workout.title,
      date: new Date().toISOString(),
      durationSeconds: Math.max(60, activeSession.elapsedSeconds),
      completedSetsCount: completedSets,
      totalSetsCount: totalSets,
      completedExercisesCount: completedExercises,
      totalExercisesCount: totalEx,
      exerciseSummaries: summaries,
      coachFeedback: feedback,
    };

    const updatedPlan: WorkoutPlan = {
      ...plan,
      days: plan.days.map((d) =>
        d.id !== activeSession.workout.id
          ? d
          : {
              ...d,
              status: completedExercises >= totalEx && totalEx > 0 ? 'Hecho' : d.status,
              exercises: d.exercises.map((orig) => {
                const doneEx = activeSession.workout.exercises.find((e) => e.id === orig.id);
                const isComplete =
                  Boolean(doneEx) &&
                  doneEx!.sets.length > 0 &&
                  doneEx!.sets.every((s) => s.isCompleted);
                return { ...orig, isCompleted: isComplete || orig.isCompleted };
              }),
            }
      ),
    };

    setPlan(updatedPlan);
    setProfile((prev) => ({
      ...prev,
      completedSessionsCount: prev.completedSessionsCount + 1,
    }));
    setSessions((prev) => [record, ...prev]);

    const finishedWorkout = activeSession.workout;
    setActiveSession(null);
    clearActiveSessionLocalAndRemote(firebaseUser?.uid ?? null);

    if (firebaseUser) {
      await saveCompletedSessionToFirestore(firebaseUser.uid, record, updatedPlan, profile);
    }

    setRoute({ type: 'sessionSummary', record, workout: finishedWorkout });
  };

  const handleSaveEffortAndClose = async (effort: PerceivedEffort) => {
    if (route.type !== 'sessionSummary') return;
    const { record, workout } = route;

    if (firebaseUser) {
      const progressivePlan = await applyProgressionToFirestore(
        firebaseUser.uid,
        effort,
        record,
        plan,
        workout
      );
      setPlan(progressivePlan);
    } else {
      const adjustments = calculateAdjustments(workout, effort);
      setPlan((prev) => applyProgressionsToPlan(prev, record.workoutId, adjustments));
    }

    setActiveTab('hoy');
    setRoute({ type: 'mainApp' });
  };

  // ============================================================================
  // Handlers: Weight & Profile
  // ============================================================================

  const handleAddWeight = async (weightKg: number, note?: string) => {
    const todayIso = new Date().toISOString();
    const todayDayKey = todayIso.slice(0, 10);
    const existing = weights.find((w) => w.date.slice(0, 10) === todayDayKey);

    const entry: WeightEntry = {
      id: existing ? existing.id : `w_${Date.now().toString(36)}`,
      weightKg,
      date: todayIso,
      note,
    };

    setWeights((prev) => {
      const withoutDup = prev.filter((w) => w.id !== entry.id);
      return [...withoutDup, entry].sort(
        (a, b) => new Date(a.date).getTime() - new Date(b.date).getTime()
      );
    });
    const updatedProfile = { ...profile, currentWeight: weightKg };
    setProfile(updatedProfile);

    if (firebaseUser) {
      await saveWeightEntryToFirestore(firebaseUser.uid, entry, updatedProfile);
    }
  };

  const handleUpdateProfile = async (updated: UserProfile) => {
    setProfile(updated);
    if (firebaseUser) {
      await saveUserProfileToFirestore(firebaseUser.uid, updated);
    }
  };

  const persistNotificationSettings = async (next: NotificationSettings) => {
    setNotificationSettings(next);
    if (firebaseUser) {
      await saveNotificationSettingsToFirestore(firebaseUser.uid, next);
    } else {
      saveLocalNotificationSettings(next);
    }
  };

  const handleToggleNotifications = async (enabled: boolean): Promise<string> => {
    if (!enabled) {
      const updated: NotificationSettings = {
        ...notificationSettings,
        enabled: false,
        updatedAt: new Date().toISOString(),
      };
      await persistNotificationSettings(updated);
      return 'Recordatorios diarios desactivados.';
    }

    const result = await registerFcmPushNotifications();
    const updated: NotificationSettings = {
      ...notificationSettings,
      enabled: result.permission !== 'denied',
      permissionStatus: result.permission,
      fcmToken: result.token ?? notificationSettings.fcmToken,
      updatedAt: new Date().toISOString(),
    };
    await persistNotificationSettings(updated);
    return result.statusMessage;
  };

  const handleUpdateNotificationSchedule = async (
    reminderTime: string,
    trainingDaysOnly: boolean
  ) => {
    const updated: NotificationSettings = {
      ...notificationSettings,
      reminderTime,
      trainingDaysOnly,
      updatedAt: new Date().toISOString(),
    };
    await persistNotificationSettings(updated);
  };

  const handleSendTestReminder = async (): Promise<string> => {
    const preview = buildNextReminderPreview(plan, notificationSettings);
    const title = preview.targetWorkout
      ? `PesoCoach · ${preview.targetWorkout.title}`
      : 'PesoCoach · Tu entrenamiento semanal';
    const body = preview.targetWorkout
      ? `Es tu hora (${notificationSettings.reminderTime}): ${preview.detail}.`
      : `Recordatorio diario activo a las ${notificationSettings.reminderTime}.`;

    const shownSystem = await showWorkoutBrowserNotification(title, body);
    setForegroundBanner({
      id: `test_${Date.now().toString(36)}`,
      title,
      body,
      workoutId: preview.targetWorkout?.id,
      receivedAt: new Date().toISOString(),
    });

    return shownSystem
      ? 'Notificación push de prueba enviada al sistema y a la app.'
      : 'Vista previa de recordatorio mostrada en la app.';
  };

  const handleSignOut = async () => {
    setIsDemoMode(false);
    await signOutUser();
    setRoute({ type: 'auth' });
  };

  const handleDeleteAccount = async () => {
    if (firebaseUser) {
      await deleteAccountAndAllUserData(firebaseUser.uid);
    }
    setIsDemoMode(false);
    setWeights(createMockWeightEntries());
    setPlan(createMockWeekPlan());
    setSessions([]);
    setRoute({ type: 'auth' });
  };

  const latestWeight =
    weights.length > 0 ? weights[weights.length - 1].weightKg : profile.currentWeight;

  // ============================================================================
  // Render
  // ============================================================================

  if (!authReady) {
    return (
      <AmbientBackground>
        <View style={styles.loadingCenter}>
          <ActivityIndicator size="large" color={Palette.redHi} />
        </View>
      </AmbientBackground>
    );
  }

  return (
    <AmbientBackground>
      {route.type === 'auth' ? (
        <AuthScreen
          initialSignUp={route.initialSignUp}
          onGoogleAuth={async () => {
            await signInWithGooglePopup();
          }}
          onEmailSignIn={async (email, password) => {
            await signInWithEmail(email, password);
          }}
          onEmailSignUp={async (name, email, password) => {
            await signUpWithEmail(name, email, password);
          }}
          onDemoEnter={handleEnterDemo}
        />
      ) : null}

      {route.type === 'onboarding' ? (
        <OnboardingScreen
          initialProfile={profile}
          onComplete={handleCompleteOnboarding}
        />
      ) : null}

      {route.type === 'generatingPlan' ? (
        <GeneratingPlanScreen stageIndex={route.stageIndex} />
      ) : null}

      {route.type === 'planError' ? (
        <PlanErrorScreen
          message={route.message}
          onRetry={() => void runPlanGeneration(profile)}
          onFallbackLocal={() => {
            const localPlan = generateCustomPlan(profile, planVariant);
            setPlan(localPlan);
            setPlanSource('local_engine');
            setRoute({ type: 'mainApp' });
          }}
        />
      ) : null}

      {route.type === 'activeSession' && activeSession ? (
        <ActiveSessionScreen
          session={activeSession}
          isSilentMode={profile.isSilentMode}
          onSelectExercise={handleSelectExercise}
          onUpdateSet={handleUpdateSet}
          onCompleteCurrentSet={handleCompleteCurrentSet}
          onToggleExecutionMode={handleToggleExecutionMode}
          onToggleSetTimer={handleToggleSetTimer}
          onResetSetTimer={handleResetSetTimer}
          onFinishSession={() => void handleFinishSession()}
          onDiscardSession={handleDiscardActiveSession}
        />
      ) : null}

      {route.type === 'activeRest' && activeSession ? (
        <RestScreen
          session={activeSession}
          onAdjustRest={handleAdjustRest}
          onSkipRest={handleSkipRest}
        />
      ) : null}

      {route.type === 'sessionSummary' ? (
        <SessionSummaryScreen
          record={route.record}
          workout={route.workout}
          onSaveEffortAndClose={handleSaveEffortAndClose}
        />
      ) : null}

      {route.type === 'mainApp' ? (
        <View style={styles.mainShell}>
          {isDesktop ? (
            <DesktopTopNav
              activeTab={activeTab}
              onSelectTab={setActiveTab}
              userName={profile.name}
            />
          ) : null}

          <View style={styles.mainBody}>
            {activeTab === 'hoy' ? (
              <HoyScreen
                profile={profile}
                plan={plan}
                latestWeight={latestWeight}
                interruptedSession={interruptedSession}
                onStartWorkout={handleStartWorkout}
                onResumeInterrupted={handleResumeInterrupted}
                onDiscardInterrupted={handleDiscardInterrupted}
                onOpenExerciseGuide={setPreviewGuideExercise}
                onGoToPlan={() => setActiveTab('plan')}
              />
            ) : null}

            {activeTab === 'plan' ? (
              <PlanScreen
                plan={plan}
                planSource={planSource}
                onStartWorkout={handleStartWorkout}
                onRegeneratePlan={() => void runPlanGeneration(profile)}
                onOpenExerciseGuide={setPreviewGuideExercise}
              />
            ) : null}

            {activeTab === 'progreso' ? (
              <ProgressScreen
                entries={weights}
                targetWeight={profile.targetWeight}
                onAddWeight={handleAddWeight}
              />
            ) : null}

            {activeTab === 'perfil' ? (
              <ProfileScreen
                profile={profile}
                plan={plan}
                sessions={sessions}
                weights={weights}
                notificationSettings={notificationSettings}
                isAuthenticated={Boolean(firebaseUser)}
                onUpdateProfile={handleUpdateProfile}
                onToggleNotifications={handleToggleNotifications}
                onUpdateNotificationSchedule={handleUpdateNotificationSchedule}
                onSendTestReminder={handleSendTestReminder}
                onExportData={() =>
                  buildGdprExportPayload(
                    profile,
                    weights,
                    allPlans.length > 0 ? allPlans : [plan],
                    sessions
                  )
                }
                onSignOut={handleSignOut}
                onGoToAuth={() => setRoute({ type: 'auth' })}
                onDeleteAccount={handleDeleteAccount}
              />
            ) : null}
          </View>

          {foregroundBanner ? (
            <View style={styles.pushBannerWrap}>
              <View style={styles.pushBannerCard}>
                <View style={styles.pushBannerIcon}>
                  <Bell size={16} color={Palette.champagne} />
                </View>
                <View style={{ flex: 1, gap: 2 }}>
                  <Text style={styles.pushBannerTitle} numberOfLines={1}>
                    {foregroundBanner.title}
                  </Text>
                  <Text style={styles.pushBannerBody} numberOfLines={2}>
                    {foregroundBanner.body}
                  </Text>
                </View>
                <Pressable
                  onPress={() => {
                    const targetWorkout = foregroundBanner.workoutId
                      ? plan.days.find((d) => d.id === foregroundBanner.workoutId)
                      : getTodayPendingWorkout(plan);
                    setForegroundBanner(null);
                    if (targetWorkout && targetWorkout.exercises.length > 0) {
                      handleStartWorkout(targetWorkout);
                    } else {
                      setActiveTab('hoy');
                    }
                  }}
                  style={styles.pushBannerCta}
                >
                  <Text style={styles.pushBannerCtaText}>Entrenar</Text>
                </Pressable>
                <Pressable
                  onPress={() => setForegroundBanner(null)}
                  style={styles.pushBannerClose}
                >
                  <X size={15} color={Palette.textSecondary} />
                </Pressable>
              </View>
            </View>
          ) : null}

          <FloatingTabBar activeTab={activeTab} onSelectTab={setActiveTab} />

          <ExerciseGuideModal
            exercise={previewGuideExercise}
            isSilentMode={profile.isSilentMode}
            onClose={() => setPreviewGuideExercise(null)}
          />
        </View>
      ) : null}
    </AmbientBackground>
  );
};

export function App() {
  return (
    <ErrorBoundary>
      <PesoCoachRoot />
    </ErrorBoundary>
  );
}

export default App;

const styles = StyleSheet.create({
  loadingCenter: {
    flex: 1,
    alignItems: 'center',
    justifyContent: 'center',
  },
  mainShell: {
    flex: 1,
  },
  mainBody: {
    flex: 1,
  },
  pushBannerWrap: {
    position: 'absolute',
    top: 16,
    left: 16,
    right: 16,
    alignItems: 'center',
    zIndex: 60,
  },
  pushBannerCard: {
    width: '100%',
    maxWidth: 540,
    flexDirection: 'row',
    alignItems: 'center',
    gap: 10,
    backgroundColor: Palette.matte,
    borderRadius: Radii.xl,
    borderWidth: 1,
    borderColor: Palette.goldBorderTint,
    paddingHorizontal: 14,
    paddingVertical: 12,
  },
  pushBannerIcon: {
    width: 34,
    height: 34,
    borderRadius: 10,
    backgroundColor: Palette.burgundy,
    borderWidth: 1,
    borderColor: Palette.red,
    alignItems: 'center',
    justifyContent: 'center',
  },
  pushBannerTitle: {
    color: Palette.paper,
    fontSize: 13,
    fontWeight: '700',
  },
  pushBannerBody: {
    color: Palette.textSecondary,
    fontSize: 12,
    lineHeight: 16,
  },
  pushBannerCta: {
    paddingHorizontal: 11,
    paddingVertical: 7,
    borderRadius: Radii.sm,
    backgroundColor: Palette.red,
  },
  pushBannerCtaText: {
    color: Palette.paper,
    fontSize: 12,
    fontWeight: '700',
  },
  pushBannerClose: {
    width: 30,
    height: 30,
    alignItems: 'center',
    justifyContent: 'center',
  },
});
