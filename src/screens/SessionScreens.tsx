import React, { useState } from 'react';
import {
  View,
  Text,
  ScrollView,
  Pressable,
  Modal,
  TextInput,
  StyleSheet,
  useWindowDimensions,
} from 'react-native';
import {
  X,
  Check,
  BookOpen,
  Clock,
  SkipForward,
  Minus,
  Plus,
  AlertTriangle,
  Award,
  Sparkles,
  Layers,
  ArrowRight,
  ListOrdered,
} from 'lucide-react';
import { Palette, Radii, Fonts } from '../theme/palette';
import {
  ActiveSessionState,
  DailyWorkout,
  Exercise,
  PerceivedEffort,
  SessionExecutionMode,
  WorkoutSessionRecord,
  WorkoutSet,
} from '../types/models';
import {
  Chip,
  CoachTipCard,
  DestructiveButton,
  EditorialTitle,
  GlassCard,
  Kicker,
  MatteCard,
  NumberCard,
  OptionChip,
  PrimaryButton,
  ProgressSegments,
  RestTimerDisc,
  SecondaryButton,
  SetRow,
} from '../components/RNDesignSystem';
import { TempoMetronome } from '../components/TempoMetronome';
import { Exercise3DViewer } from '../components/Exercise3DViewer';
import { ExerciseGuide3DScene } from '../components/ExerciseGuide3DScene';
import {
  calculateAdjustments,
  formatSpanishDecimal,
  getCoachFeedback,
  getEquipmentLabel,
  getMetricLabel,
  resolveTechnicalGuide,
} from '../engines/progressionEngine';
import {
  getExerciseSlotMap,
  getInterleavedBlocks,
  previewNextStep,
} from '../engines/supersetEngine';

function formatElapsed(seconds: number): string {
  const mins = Math.floor(seconds / 60);
  const secs = seconds % 60;
  return `${String(mins).padStart(2, '0')}:${String(secs).padStart(2, '0')}`;
}

// ============================================================================
// 1. ExerciseGuideModal (Technical Guide + Tempo Metronome)
// ============================================================================

export const ExerciseGuideModal: React.FC<{
  exercise: Exercise | null;
  isSilentMode: boolean;
  onClose: () => void;
}> = ({ exercise, isSilentMode, onClose }) => {
  if (!exercise) return null;
  const guide = resolveTechnicalGuide(exercise);

  return (
    <Modal visible={Boolean(exercise)} transparent animationType="fade" onRequestClose={onClose}>
      <View style={styles.modalOverlay}>
        <View style={styles.guideSheet}>
          <View style={styles.sheetHandle} />
          <View style={styles.modalHeader}>
            <View style={{ flex: 1, gap: 4 }}>
              <Kicker>GUÍA TÉCNICA</Kicker>
              <EditorialTitle text={exercise.name} size={28} />
            </View>
            <Pressable onPress={onClose} style={styles.closeBtn}>
              <X size={18} color={Palette.textSecondary} />
            </Pressable>
          </View>

          <ScrollView contentContainerStyle={{ gap: 14, paddingBottom: 8 }}>
            <View style={styles.chipsWrap}>
              <Chip label={getEquipmentLabel(exercise.equipmentType)} variant="accent" />
              {guide.primaryMuscles.map((m) => (
                <Chip key={m} label={m} variant="gold" />
              ))}
              {guide.secondaryMuscles.map((m) => (
                <Chip key={m} label={m} variant="subtle" />
              ))}
            </View>

            <ExerciseGuide3DScene exercise={exercise} />

            <MatteCard style={styles.guideBlock}>
              <Text style={styles.guideBlockTitle}>Posición inicial</Text>
              <Text style={styles.guideBlockBody}>{guide.setupInstructions}</Text>
            </MatteCard>

            <MatteCard style={styles.guideBlock}>
              <Text style={styles.guideBlockTitle}>Ejecución clave</Text>
              <Text style={styles.guideBlockBody}>{guide.executionCue}</Text>
            </MatteCard>

            <MatteCard style={[styles.guideBlock, { borderColor: Palette.redBorderTint }]}>
              <Text style={[styles.guideBlockTitle, { color: Palette.redText }]}>
                Error frecuente a evitar
              </Text>
              <Text style={styles.guideBlockBody}>{guide.commonMistake}</Text>
            </MatteCard>

            <TempoMetronome
              eccentricSeconds={guide.tempoEccentricSeconds}
              isometricSeconds={guide.tempoIsometricSeconds}
              concentricSeconds={guide.tempoConcentricSeconds}
              isSilentMode={isSilentMode}
            />
          </ScrollView>

          <PrimaryButton label="Entendido" onPress={onClose} />
        </View>
      </View>
    </Modal>
  );
};

// ============================================================================
// 2. QuickSetEditModal
// ============================================================================

const QuickSetEditModal: React.FC<{
  visible: boolean;
  setItem: WorkoutSet | null;
  isTimed: boolean;
  isBodyweight: boolean;
  onClose: () => void;
  onSave: (kilos: number, reps: number) => void;
}> = ({ visible, setItem, isTimed, isBodyweight, onClose, onSave }) => {
  const [kilosStr, setKilosStr] = useState(
    setItem ? formatSpanishDecimal(setItem.actualKilos, setItem.actualKilos % 1 === 0 ? 0 : 1) : '0'
  );
  const [repsStr, setRepsStr] = useState(setItem ? String(setItem.actualReps) : '10');

  React.useEffect(() => {
    if (setItem) {
      setKilosStr(
        formatSpanishDecimal(setItem.actualKilos, setItem.actualKilos % 1 === 0 ? 0 : 1)
      );
      setRepsStr(String(setItem.actualReps));
    }
  }, [setItem]);

  if (!setItem) return null;

  const adjustKilos = (delta: number) => {
    const curr = parseFloat(kilosStr.replace(',', '.')) || 0;
    const next = Math.max(0, curr + delta);
    setKilosStr(formatSpanishDecimal(next, next % 1 === 0 ? 0 : 1));
  };

  const adjustReps = (delta: number) => {
    const curr = parseInt(repsStr, 10) || 0;
    const next = Math.max(1, curr + delta);
    setRepsStr(String(next));
  };

  const handleSave = () => {
    const parsedKilos = isBodyweight ? 0 : Math.max(0, parseFloat(kilosStr.replace(',', '.')) || 0);
    const parsedReps = Math.max(1, parseInt(repsStr, 10) || setItem.targetReps);
    onSave(parsedKilos, parsedReps);
    onClose();
  };

  return (
    <Modal visible={visible} transparent animationType="fade" onRequestClose={onClose}>
      <View style={styles.modalOverlay}>
        <View style={styles.modalSheet}>
          <View style={styles.sheetHandle} />
          <View style={styles.modalHeader}>
            <View>
              <Kicker>AJUSTE RÁPIDO</Kicker>
              <EditorialTitle text={`Serie ${setItem.setNumber}`} size={28} />
            </View>
            <Pressable onPress={onClose} style={styles.closeBtn}>
              <X size={18} color={Palette.textSecondary} />
            </Pressable>
          </View>

          {!isBodyweight ? (
            <View style={styles.stepperBlock}>
              <Text style={styles.stepperLabel}>Carga (kg)</Text>
              <View style={styles.stepperRow}>
                <Pressable onPress={() => adjustKilos(-2)} style={styles.stepperBtn}>
                  <Minus size={18} color={Palette.paper} />
                </Pressable>
                <TextInput
                  value={kilosStr}
                  onChangeText={setKilosStr}
                  keyboardType="decimal-pad"
                  style={styles.stepperInput}
                />
                <Pressable onPress={() => adjustKilos(2)} style={styles.stepperBtn}>
                  <Plus size={18} color={Palette.paper} />
                </Pressable>
              </View>
            </View>
          ) : null}

          <View style={styles.stepperBlock}>
            <Text style={styles.stepperLabel}>
              {isTimed ? 'Duración (segundos)' : 'Repeticiones'}
            </Text>
            <View style={styles.stepperRow}>
              <Pressable onPress={() => adjustReps(isTimed ? -5 : -1)} style={styles.stepperBtn}>
                <Minus size={18} color={Palette.paper} />
              </Pressable>
              <TextInput
                value={repsStr}
                onChangeText={setRepsStr}
                keyboardType="number-pad"
                style={styles.stepperInput}
              />
              <Pressable onPress={() => adjustReps(isTimed ? 5 : 1)} style={styles.stepperBtn}>
                <Plus size={18} color={Palette.paper} />
              </Pressable>
            </View>
          </View>

          <View style={styles.modalActions}>
            <SecondaryButton label="Cancelar" onPress={onClose} style={{ flex: 1 }} />
            <PrimaryButton label="Aplicar" onPress={handleSave} style={{ flex: 1.3 }} />
          </View>
        </View>
      </View>
    </Modal>
  );
};

// ============================================================================
// 3. ConfirmDiscardModal
// ============================================================================

const ConfirmDiscardModal: React.FC<{
  visible: boolean;
  onCancel: () => void;
  onConfirmDiscard: () => void;
}> = ({ visible, onCancel, onConfirmDiscard }) => (
  <Modal visible={visible} transparent animationType="fade" onRequestClose={onCancel}>
    <View style={styles.modalOverlay}>
      <View style={styles.modalSheet}>
        <View style={styles.sheetHandle} />
        <View style={styles.warningIcon}>
          <AlertTriangle size={22} color={Palette.redText} />
        </View>
        <EditorialTitle text="¿Abandonar la sesión?" accentWord="sesión?" size={28} />
        <Text style={styles.modalSub}>
          Se descartará el progreso de esta sesión sin guardarlo en tu historial de entrenamientos.
        </Text>
        <View style={{ gap: 10 }}>
          <PrimaryButton label="Seguir entrenando" onPress={onCancel} />
          <DestructiveButton label="Descartar sesión" onPress={onConfirmDiscard} />
        </View>
      </View>
    </View>
  </Modal>
);

// ============================================================================
// 4. ActiveSessionScreen
// ============================================================================

interface ActiveSessionScreenProps {
  session: ActiveSessionState;
  isSilentMode: boolean;
  onSelectExercise: (index: number) => void;
  onUpdateSet: (exIndex: number, setIndex: number, kilos: number, reps: number) => void;
  onCompleteCurrentSet: () => void;
  onToggleExecutionMode: (mode: SessionExecutionMode) => void;
  onToggleSetTimer: () => void;
  onResetSetTimer: () => void;
  onFinishSession: () => void;
  onDiscardSession: () => void;
}

export const ActiveSessionScreen: React.FC<ActiveSessionScreenProps> = ({
  session,
  isSilentMode,
  onSelectExercise,
  onUpdateSet,
  onCompleteCurrentSet,
  onToggleExecutionMode,
  onToggleSetTimer,
  onResetSetTimer,
  onFinishSession,
  onDiscardSession,
}) => {
  const { width } = useWindowDimensions();
  const isDesktop = width >= 900;

  const [showDiscardModal, setShowDiscardModal] = useState(false);
  const [guideExercise, setGuideExercise] = useState<Exercise | null>(null);
  const [editingSetIdx, setEditingSetIdx] = useState<number | null>(null);

  const currentExercise =
    session.workout.exercises[session.currentExerciseIndex] ?? session.workout.exercises[0];

  if (!currentExercise) {
    return null;
  }

  const isTimed = currentExercise.metricUnit === 'seconds';
  const isBodyweight = currentExercise.equipmentType === 'bodyweight';

  const totalSetsAll = session.workout.exercises.reduce((acc, e) => acc + e.sets.length, 0);
  const completedSetsAll = session.workout.exercises.reduce(
    (acc, e) => acc + e.sets.filter((s) => s.isCompleted).length,
    0
  );
  const allSetsDone = totalSetsAll > 0 && completedSetsAll >= totalSetsAll;

  const currentSet =
    currentExercise.sets[session.currentSetIndex] ??
    currentExercise.sets.find((s) => !s.isCompleted) ??
    currentExercise.sets[currentExercise.sets.length - 1];

  const isInterleaved = session.executionMode === 'interleaved';
  const blocks = getInterleavedBlocks(session.workout.exercises);
  const slotMap = getExerciseSlotMap(session.workout.exercises);
  const currentSlot = slotMap[session.currentExerciseIndex];
  const currentBlock = blocks.find((b) =>
    b.exerciseIndices.includes(session.currentExerciseIndex)
  );
  const nextStepPreview = previewNextStep(
    session.workout,
    session.currentExerciseIndex,
    session.currentSetIndex,
    session.executionMode
  );

  const maxSetsInCurrentBlock = currentBlock
    ? Math.max(
        1,
        ...currentBlock.exerciseIndices.map(
          (idx) => session.workout.exercises[idx]?.sets.length ?? 1
        )
      )
    : Math.max(1, currentExercise.sets.length);

  const completeButtonLabel = allSetsDone
    ? 'Finalizar y guardar sesión'
    : isInterleaved && nextStepPreview.isImmediatePartnerSwitch && nextStepPreview.nextSlotCode
      ? `Completar ${currentSlot?.slotCode ?? 'serie'} · Pasar a ${nextStepPreview.nextSlotCode}`
      : `Completar serie ${currentSet ? currentSet.setNumber : 1}`;

  return (
    <>
      <View style={styles.sessionRoot}>
        {/* Top Bar */}
        <View style={styles.sessionTopBar}>
          <Pressable onPress={() => setShowDiscardModal(true)} style={styles.closeBtn}>
            <X size={18} color={Palette.paper} />
          </Pressable>
          <View style={styles.sessionTopCenter}>
            <Text style={styles.sessionTopTitle} numberOfLines={1}>
              {session.workout.title}
            </Text>
            <View style={styles.timerBadge}>
              <Clock size={12} color={Palette.redText} />
              <Text style={styles.timerBadgeText}>{formatElapsed(session.elapsedSeconds)}</Text>
            </View>
          </View>
          <Pressable
            onPress={() => setGuideExercise(currentExercise)}
            style={styles.closeBtn}
          >
            <BookOpen size={18} color={Palette.champagne} />
          </Pressable>
        </View>

        <ScrollView contentContainerStyle={[styles.sessionScroll, isDesktop && styles.sessionScrollDesktop]}>
          <View style={styles.sessionInner}>
            <ProgressSegments
              total={session.workout.exercises.length}
              current={session.currentExerciseIndex + 1}
            />

            {/* Execution Mode Switcher (Sequential vs Interleaved Supersets) */}
            {session.workout.exercises.length >= 2 ? (
              <View style={styles.modeSwitchBar}>
                <Pressable
                  onPress={() => onToggleExecutionMode('sequential')}
                  style={[styles.modeBtn, !isInterleaved && styles.modeBtnActive]}
                >
                  <ListOrdered
                    size={14}
                    color={!isInterleaved ? Palette.paper : Palette.textSecondary}
                  />
                  <Text style={[styles.modeBtnText, !isInterleaved && styles.modeBtnTextActive]}>
                    Serie a serie
                  </Text>
                </Pressable>
                <Pressable
                  onPress={() => onToggleExecutionMode('interleaved')}
                  style={[styles.modeBtn, isInterleaved && styles.modeBtnActive]}
                >
                  <Layers
                    size={14}
                    color={isInterleaved ? Palette.paper : Palette.textSecondary}
                  />
                  <Text style={[styles.modeBtnText, isInterleaved && styles.modeBtnTextActive]}>
                    Series intercaladas
                  </Text>
                </Pressable>
              </View>
            ) : null}

            {/* Interleaved Superset Block Visualizer */}
            {isInterleaved && currentBlock && currentBlock.exerciseIndices.length > 1 ? (
              <MatteCard style={styles.interleavedCard}>
                <View style={styles.interleavedHeader}>
                  <View style={styles.interleavedTitleRow}>
                    <Layers size={14} color={Palette.gold} />
                    <Text style={styles.interleavedKicker}>
                      BLOQUE INTERCALADO {currentBlock.groupKey} · RONDA{' '}
                      {Math.min(maxSetsInCurrentBlock, (currentSet?.setNumber ?? 1))} DE{' '}
                      {maxSetsInCurrentBlock}
                    </Text>
                  </View>
                  <Chip
                    label={
                      nextStepPreview.isImmediatePartnerSwitch
                        ? 'Sin descanso al cambiar'
                        : 'Descanso al cierre de ronda'
                    }
                    variant={nextStepPreview.isImmediatePartnerSwitch ? 'accent' : 'gold'}
                  />
                </View>

                <View style={styles.interleavedSequenceRow}>
                  {currentBlock.exerciseIndices.map((memberIdx, pos) => {
                    const memberEx = session.workout.exercises[memberIdx];
                    const memberSlot = slotMap[memberIdx]?.slotCode ?? `${currentBlock.groupKey}${pos + 1}`;
                    const isCurrentMember = memberIdx === session.currentExerciseIndex;
                    const doneSets = memberEx.sets.filter((s) => s.isCompleted).length;
                    return (
                      <React.Fragment key={memberEx.id}>
                        <Pressable
                          onPress={() => onSelectExercise(memberIdx)}
                          style={[
                            styles.interleavedSlotItem,
                            isCurrentMember && styles.interleavedSlotItemActive,
                          ]}
                        >
                          <View style={styles.interleavedSlotTop}>
                            <Text
                              style={[
                                styles.interleavedSlotBadge,
                                isCurrentMember && { color: Palette.paper },
                              ]}
                            >
                              {memberSlot}
                            </Text>
                            <Text style={styles.interleavedSlotSets}>
                              {doneSets}/{memberEx.sets.length}
                            </Text>
                          </View>
                          <Text
                            style={[
                              styles.interleavedSlotName,
                              isCurrentMember && { color: Palette.paper },
                            ]}
                            numberOfLines={1}
                          >
                            {memberEx.name}
                          </Text>
                        </Pressable>
                        {pos < currentBlock.exerciseIndices.length - 1 ? (
                          <View style={styles.interleavedArrowWrap}>
                            <ArrowRight size={14} color={Palette.textTertiary} />
                          </View>
                        ) : null}
                      </React.Fragment>
                    );
                  })}
                </View>

                {!allSetsDone ? (
                  <Text style={styles.interleavedNextHint}>
                    Siguiente paso: {nextStepPreview.transitionLabel}
                  </Text>
                ) : null}
              </MatteCard>
            ) : null}

            {/* Exercise Switcher Pills */}
            <ScrollView horizontal showsHorizontalScrollIndicator={false} contentContainerStyle={styles.exTabsRow}>
              {session.workout.exercises.map((ex, idx) => {
                const isSelected = idx === session.currentExerciseIndex;
                const isExDone = ex.sets.length > 0 && ex.sets.every((s) => s.isCompleted);
                const slotCode = slotMap[idx]?.slotCode;
                const prefix = isInterleaved && slotCode ? `${slotCode} ·` : `${idx + 1}.`;
                return (
                  <Pressable
                    key={ex.id}
                    onPress={() => onSelectExercise(idx)}
                    style={[
                      styles.exTabPill,
                      isSelected && styles.exTabPillActive,
                    ]}
                  >
                    {isExDone ? <Check size={12} color={Palette.gold} strokeWidth={2.5} /> : null}
                    <Text
                      style={[
                        styles.exTabText,
                        isSelected && { color: Palette.paper },
                      ]}
                      numberOfLines={1}
                    >
                      {prefix} {ex.name}
                    </Text>
                  </Pressable>
                );
              })}
            </ScrollView>

            {/* Current Exercise Hero */}
            <GlassCard style={styles.exHeroCard}>
              <View style={styles.exHeroTop}>
                <Kicker>
                  {isInterleaved && currentSlot
                    ? `BLOQUE ${currentSlot.groupKey} · ${currentSlot.slotCode} · EJERCICIO ${session.currentExerciseIndex + 1} DE ${session.workout.exercises.length}`
                    : `EJERCICIO ${session.currentExerciseIndex + 1} DE ${session.workout.exercises.length}`}
                </Kicker>
                <Chip
                  label={getMetricLabel(currentExercise.metricUnit, currentSet?.targetReps ?? 10)}
                  variant="gold"
                />
              </View>
              <EditorialTitle text={currentExercise.name} size={32} />
              <Text style={styles.exHeroMeta}>
                {currentExercise.summary} · Objetivo: {currentExercise.targetValueText}
              </Text>
            </GlassCard>

            {/* 3D Biomechanical Exercise Coach + Live Set Stopwatch */}
            <Exercise3DViewer
              exercise={currentExercise}
              targetRepsOrSeconds={currentSet?.targetReps ?? 10}
              isSilentMode={isSilentMode}
              isSetTimerRunning={session.isSetTimerRunning}
              setElapsedSeconds={session.setElapsedSeconds}
              onToggleSetTimer={onToggleSetTimer}
              onResetSetTimer={onResetSetTimer}
              onAutoCompleteTimedSet={isTimed ? onCompleteCurrentSet : undefined}
            />

            <CoachTipCard text={currentExercise.coachTip} />

            {/* Sets List (Matte Cards) */}
            <View style={{ gap: 8 }}>
              <View style={styles.setsHeader}>
                <Text style={styles.setsTitle}>Series del ejercicio</Text>
                <Text style={styles.setsSub}>Toca cualquier serie para editar carga o reps</Text>
              </View>
              {currentExercise.sets.map((s, idx) => (
                <SetRow
                  key={s.id}
                  set={s}
                  isCurrent={!s.isCompleted && idx === session.currentSetIndex}
                  isTimed={isTimed}
                  isBodyweight={isBodyweight}
                  onEdit={() => setEditingSetIdx(idx)}
                />
              ))}
            </View>
          </View>
        </ScrollView>

        {/* Bottom Thumb-Zone Sticky Action Bar */}
        <View style={styles.stickyFooter}>
          <View style={styles.stickyFooterInner}>
            {allSetsDone ? (
              <PrimaryButton
                label="Finalizar y guardar sesión"
                onPress={onFinishSession}
                icon={<Award size={18} color={Palette.paper} />}
              />
            ) : (
              <View style={styles.footerSplitActions}>
                <SecondaryButton
                  label="Terminar"
                  onPress={onFinishSession}
                  style={{ flex: 0.65 }}
                />
                <PrimaryButton
                  label={completeButtonLabel}
                  onPress={onCompleteCurrentSet}
                  icon={<Check size={18} color={Palette.paper} strokeWidth={2.4} />}
                  style={{ flex: 1.7 }}
                />
              </View>
            )}
          </View>
        </View>
      </View>

      <ExerciseGuideModal
        exercise={guideExercise}
        isSilentMode={isSilentMode}
        onClose={() => setGuideExercise(null)}
      />

      <QuickSetEditModal
        visible={editingSetIdx !== null}
        setItem={editingSetIdx !== null ? currentExercise.sets[editingSetIdx] ?? null : null}
        isTimed={isTimed}
        isBodyweight={isBodyweight}
        onClose={() => setEditingSetIdx(null)}
        onSave={(kilos, reps) => {
          if (editingSetIdx !== null) {
            onUpdateSet(session.currentExerciseIndex, editingSetIdx, kilos, reps);
          }
        }}
      />

      <ConfirmDiscardModal
        visible={showDiscardModal}
        onCancel={() => setShowDiscardModal(false)}
        onConfirmDiscard={() => {
          setShowDiscardModal(false);
          onDiscardSession();
        }}
      />
    </>
  );
};

// ============================================================================
// 5. RestScreen
// ============================================================================

export const RestScreen: React.FC<{
  session: ActiveSessionState;
  onAdjustRest: (deltaSeconds: number) => void;
  onSkipRest: () => void;
}> = ({ session, onAdjustRest, onSkipRest }) => {
  const currentEx = session.workout.exercises[session.currentExerciseIndex];
  const nextLabel =
    session.nextTransitionLabel ||
    (currentEx && session.currentSetIndex + 1 < currentEx.sets.length
      ? `${currentEx.name} · Serie ${session.currentSetIndex + 2}`
      : session.workout.exercises[session.currentExerciseIndex + 1]?.name ??
        'Último tramo de la sesión');

  return (
    <View style={styles.restContainer}>
      <View style={styles.restInner}>
        <Kicker>TIEMPO DE RECUPERACIÓN</Kicker>
        <EditorialTitle text="Recupera el aliento" accentWord="aliento" size={36} />

        <View style={styles.restDiscWrapper}>
          <RestTimerDisc
            remainingSeconds={session.restRemainingSeconds}
            totalSeconds={session.restTotalSeconds}
          />
        </View>

        <MatteCard style={styles.nextUpCard}>
          <Text style={styles.nextUpLabel}>SIGUIENTE EN TU SESIÓN</Text>
          <Text style={styles.nextUpTitle}>{nextLabel}</Text>
        </MatteCard>

        <View style={styles.restAdjustRow}>
          <SecondaryButton
            label="-15 s"
            onPress={() => onAdjustRest(-15)}
            style={{ flex: 1 }}
          />
          <SecondaryButton
            label="+15 s"
            onPress={() => onAdjustRest(15)}
            style={{ flex: 1 }}
          />
        </View>

        <PrimaryButton
          label="Saltar descanso"
          onPress={onSkipRest}
          icon={<SkipForward size={17} color={Palette.paper} />}
          style={{ width: '100%' }}
        />
      </View>
    </View>
  );
};

// ============================================================================
// 6. SessionSummaryScreen
// ============================================================================

const EFFORT_OPTIONS: { value: PerceivedEffort; subtitle: string }[] = [
  { value: 'Fácil', subtitle: 'Sobró margen. Subiremos la carga o repeticiones la próxima semana.' },
  { value: 'Justo', subtitle: 'Estímulo óptimo (RIR 1–2). Progresión gradual y segura.' },
  { value: 'Duro', subtitle: 'Muy exigente. Consolidaremos las cargas actuales antes de subir.' },
];

export const SessionSummaryScreen: React.FC<{
  record: WorkoutSessionRecord;
  workout: DailyWorkout;
  onSaveEffortAndClose: (effort: PerceivedEffort) => Promise<void>;
}> = ({ record, workout, onSaveEffortAndClose }) => {
  const [effort, setEffort] = useState<PerceivedEffort>(record.perceivedEffort ?? 'Justo');
  const [saving, setSaving] = useState(false);

  const adjustments = calculateAdjustments(workout, effort);
  const allCompleted =
    record.totalExercisesCount > 0 &&
    record.completedExercisesCount >= record.totalExercisesCount;
  const feedback = getCoachFeedback(effort, allCompleted, adjustments);

  const handleConfirm = async () => {
    setSaving(true);
    try {
      await onSaveEffortAndClose(effort);
    } finally {
      setSaving(false);
    }
  };

  return (
    <ScrollView contentContainerStyle={styles.summaryScroll}>
      <View style={styles.summaryInner}>
        <View style={styles.summaryHeader}>
          <Kicker tone="gold">ENTRENAMIENTO COMPLETADO</Kicker>
          <EditorialTitle text="Sesión registrada" accentWord="registrada" size={38} />
          <Text style={styles.summarySub}>{record.workoutTitle}</Text>
        </View>

        <View style={styles.summaryKpiRow}>
          <NumberCard
            label="Duración"
            value={String(Math.max(1, Math.round(record.durationSeconds / 60)))}
            unit="min"
          />
          <NumberCard
            label="Series"
            value={`${record.completedSetsCount}/${record.totalSetsCount}`}
            accent
          />
          <NumberCard
            label="Ejercicios"
            value={`${record.completedExercisesCount}/${record.totalExercisesCount}`}
          />
        </View>

        {/* Effort Selector */}
        <View style={{ gap: 10 }}>
          <Text style={styles.setsTitle}>¿Cómo sentiste el esfuerzo hoy?</Text>
          {EFFORT_OPTIONS.map((opt) => (
            <OptionChip
              key={opt.value}
              title={opt.value}
              subtitle={opt.subtitle}
              selected={effort === opt.value}
              onPress={() => setEffort(opt.value)}
            />
          ))}
        </View>

        <CoachTipCard label="AJUSTE ADAPTATIVO PARA LA PRÓXIMA SEMANA" text={feedback} />

        {/* Exercise Progression Preview */}
        <View style={{ gap: 8 }}>
          <Text style={styles.setsTitle}>Progresión calculada</Text>
          {adjustments.map((adj) => (
            <MatteCard key={adj.exerciseId} style={styles.progressionRow}>
              <View style={{ flex: 1, gap: 2 }}>
                <Text style={styles.progressionName}>{adj.exerciseName}</Text>
                <Text style={styles.progressionReason}>{adj.reasonText}</Text>
              </View>
              <Chip
                label={adj.summaryBadgeText}
                variant={adj.isPositive ? 'gold' : 'subtle'}
              />
            </MatteCard>
          ))}
        </View>

        <PrimaryButton
          label={saving ? 'Aplicando progresión...' : 'Guardar y volver a Hoy'}
          onPress={handleConfirm}
          disabled={saving}
          icon={<Sparkles size={17} color={Palette.paper} />}
        />
      </View>
    </ScrollView>
  );
};

const styles = StyleSheet.create({
  sessionRoot: {
    flex: 1,
    minHeight: '100%' as unknown as number,
  },
  sessionTopBar: {
    height: 60,
    paddingHorizontal: 16,
    borderBottomWidth: 1,
    borderBottomColor: Palette.borderSubtle,
    backgroundColor: Palette.matte,
    flexDirection: 'row',
    alignItems: 'center',
    justifyContent: 'space-between',
    gap: 10,
  },
  closeBtn: {
    width: 44,
    height: 44,
    borderRadius: Radii.md,
    backgroundColor: Palette.surfaceElevated,
    borderWidth: 1,
    borderColor: Palette.borderSubtle,
    alignItems: 'center',
    justifyContent: 'center',
  },
  sessionTopCenter: {
    flex: 1,
    alignItems: 'center',
    gap: 3,
  },
  sessionTopTitle: {
    color: Palette.paper,
    fontSize: 15,
    fontWeight: '700',
  },
  timerBadge: {
    flexDirection: 'row',
    alignItems: 'center',
    gap: 5,
  },
  timerBadgeText: {
    color: Palette.redText,
    fontSize: 13,
    fontWeight: '700',
    fontVariant: ['tabular-nums'],
  },
  sessionScroll: {
    paddingHorizontal: 18,
    paddingTop: 18,
    paddingBottom: 112,
  },
  sessionScrollDesktop: {
    paddingHorizontal: 28,
  },
  sessionInner: {
    width: '100%',
    maxWidth: 740,
    alignSelf: 'center',
    gap: 16,
  },
  exTabsRow: {
    gap: 8,
    paddingVertical: 2,
  },
  modeSwitchBar: {
    flexDirection: 'row',
    backgroundColor: Palette.matte,
    borderRadius: Radii.md,
    borderWidth: 1,
    borderColor: Palette.borderSubtle,
    padding: 4,
    gap: 6,
  },
  modeBtn: {
    flex: 1,
    minHeight: 38,
    borderRadius: Radii.sm,
    flexDirection: 'row',
    alignItems: 'center',
    justifyContent: 'center',
    gap: 6,
    paddingHorizontal: 10,
  },
  modeBtnActive: {
    backgroundColor: Palette.burgundy,
    borderWidth: 1,
    borderColor: Palette.red,
  },
  modeBtnText: {
    color: Palette.textSecondary,
    fontSize: 12,
    fontWeight: '600',
  },
  modeBtnTextActive: {
    color: Palette.paper,
    fontWeight: '700',
  },
  interleavedCard: {
    gap: 10,
    borderColor: Palette.goldBorderTint,
    backgroundColor: Palette.matte,
  },
  interleavedHeader: {
    flexDirection: 'row',
    alignItems: 'center',
    justifyContent: 'space-between',
    flexWrap: 'wrap',
    gap: 8,
  },
  interleavedTitleRow: {
    flexDirection: 'row',
    alignItems: 'center',
    gap: 6,
  },
  interleavedKicker: {
    color: Palette.champagne,
    fontSize: 11,
    fontWeight: '700',
    letterSpacing: 1,
  },
  interleavedSequenceRow: {
    flexDirection: 'row',
    alignItems: 'center',
    gap: 8,
  },
  interleavedSlotItem: {
    flex: 1,
    backgroundColor: Palette.surfaceElevated,
    borderRadius: Radii.md,
    borderWidth: 1,
    borderColor: Palette.borderSubtle,
    paddingHorizontal: 10,
    paddingVertical: 8,
    gap: 2,
  },
  interleavedSlotItemActive: {
    backgroundColor: Palette.burgundy,
    borderColor: Palette.red,
  },
  interleavedSlotTop: {
    flexDirection: 'row',
    alignItems: 'center',
    justifyContent: 'space-between',
  },
  interleavedSlotBadge: {
    color: Palette.champagne,
    fontSize: 11,
    fontWeight: '800',
    letterSpacing: 0.8,
  },
  interleavedSlotSets: {
    color: Palette.textSecondary,
    fontSize: 11,
    fontWeight: '600',
    fontVariant: ['tabular-nums'],
  },
  interleavedSlotName: {
    color: Palette.textSecondary,
    fontSize: 12,
    fontWeight: '600',
  },
  interleavedArrowWrap: {
    alignItems: 'center',
    justifyContent: 'center',
  },
  interleavedNextHint: {
    color: Palette.blush,
    fontSize: 12,
    fontWeight: '600',
  },
  exTabPill: {
    minHeight: 40,
    paddingHorizontal: 14,
    borderRadius: Radii.md,
    backgroundColor: Palette.matte,
    borderWidth: 1,
    borderColor: Palette.borderSubtle,
    flexDirection: 'row',
    alignItems: 'center',
    gap: 6,
    maxWidth: 240,
  },
  exTabPillActive: {
    backgroundColor: Palette.burgundy,
    borderColor: Palette.red,
  },
  exTabText: {
    color: Palette.textSecondary,
    fontSize: 13,
    fontWeight: '600',
  },
  exHeroCard: {
    gap: 10,
  },
  exHeroTop: {
    flexDirection: 'row',
    alignItems: 'center',
    justifyContent: 'space-between',
    flexWrap: 'wrap',
    gap: 8,
  },
  exHeroMeta: {
    color: Palette.textSecondary,
    fontSize: 14,
  },
  setsHeader: {
    flexDirection: 'row',
    justifyContent: 'space-between',
    alignItems: 'baseline',
    flexWrap: 'wrap',
    gap: 6,
  },
  setsTitle: {
    color: Palette.paper,
    fontSize: 16,
    fontWeight: '700',
    fontFamily: Fonts.sans,
  },
  setsSub: {
    color: Palette.textTertiary,
    fontSize: 12,
  },
  stickyFooter: {
    borderTopWidth: 1,
    borderTopColor: Palette.borderSubtle,
    backgroundColor: Palette.matte,
    paddingHorizontal: 18,
    paddingVertical: 14,
  },
  stickyFooterInner: {
    width: '100%',
    maxWidth: 740,
    alignSelf: 'center',
  },
  footerSplitActions: {
    flexDirection: 'row',
    gap: 10,
  },
  restContainer: {
    flex: 1,
    justifyContent: 'center',
    padding: 24,
  },
  restInner: {
    width: '100%',
    maxWidth: 440,
    alignSelf: 'center',
    alignItems: 'center',
    gap: 18,
  },
  restDiscWrapper: {
    marginVertical: 6,
  },
  nextUpCard: {
    width: '100%',
    alignItems: 'center',
    gap: 4,
  },
  nextUpLabel: {
    color: Palette.textTertiary,
    fontSize: 11,
    fontWeight: '700',
    letterSpacing: 1.2,
  },
  nextUpTitle: {
    color: Palette.paper,
    fontSize: 16,
    fontWeight: '700',
    textAlign: 'center',
  },
  restAdjustRow: {
    width: '100%',
    flexDirection: 'row',
    gap: 12,
  },
  summaryScroll: {
    paddingHorizontal: 18,
    paddingVertical: 28,
  },
  summaryInner: {
    width: '100%',
    maxWidth: 680,
    alignSelf: 'center',
    gap: 20,
  },
  summaryHeader: {
    gap: 6,
  },
  summarySub: {
    color: Palette.textSecondary,
    fontSize: 15,
  },
  summaryKpiRow: {
    flexDirection: 'row',
    gap: 10,
  },
  progressionRow: {
    flexDirection: 'row',
    alignItems: 'center',
    gap: 12,
  },
  progressionName: {
    color: Palette.paper,
    fontSize: 14,
    fontWeight: '700',
  },
  progressionReason: {
    color: Palette.textSecondary,
    fontSize: 12,
    lineHeight: 17,
  },
  modalOverlay: {
    flex: 1,
    backgroundColor: Palette.overlayBackdrop,
    justifyContent: 'flex-end',
    alignItems: 'center',
    padding: 16,
  },
  modalSheet: {
    width: '100%',
    maxWidth: 460,
    backgroundColor: Palette.matte,
    borderRadius: Radii.xxl,
    borderWidth: 1,
    borderColor: Palette.borderStrong,
    padding: 22,
    gap: 16,
  },
  guideSheet: {
    width: '100%',
    maxWidth: 580,
    maxHeight: '90%' as unknown as number,
    backgroundColor: Palette.matte,
    borderRadius: Radii.xxl,
    borderWidth: 1,
    borderColor: Palette.borderStrong,
    padding: 22,
    gap: 14,
  },
  sheetHandle: {
    width: 40,
    height: 4,
    borderRadius: 2,
    backgroundColor: Palette.borderStrong,
    alignSelf: 'center',
  },
  modalHeader: {
    flexDirection: 'row',
    alignItems: 'flex-start',
    justifyContent: 'space-between',
    gap: 12,
  },
  chipsWrap: {
    flexDirection: 'row',
    flexWrap: 'wrap',
    gap: 8,
  },
  guideBlock: {
    gap: 5,
    backgroundColor: Palette.surfaceElevated,
  },
  guideBlockTitle: {
    color: Palette.champagne,
    fontSize: 13,
    fontWeight: '700',
  },
  guideBlockBody: {
    color: Palette.paper,
    fontSize: 14,
    lineHeight: 20,
  },
  stepperBlock: {
    gap: 8,
  },
  stepperLabel: {
    color: Palette.textSecondary,
    fontSize: 12,
    fontWeight: '600',
  },
  stepperRow: {
    flexDirection: 'row',
    alignItems: 'center',
    gap: 10,
  },
  stepperBtn: {
    width: 48,
    height: 48,
    borderRadius: Radii.md,
    backgroundColor: Palette.surfaceElevated,
    borderWidth: 1,
    borderColor: Palette.borderStrong,
    alignItems: 'center',
    justifyContent: 'center',
  },
  stepperInput: {
    flex: 1,
    height: 48,
    borderRadius: Radii.md,
    backgroundColor: Palette.surfaceElevated,
    borderWidth: 1,
    borderColor: Palette.borderStrong,
    color: Palette.paper,
    fontSize: 20,
    fontWeight: '700',
    textAlign: 'center',
    fontVariant: ['tabular-nums'],
  },
  modalActions: {
    flexDirection: 'row',
    gap: 10,
  },
  warningIcon: {
    width: 48,
    height: 48,
    borderRadius: 24,
    backgroundColor: Palette.redTint,
    borderWidth: 1,
    borderColor: Palette.redBorderTint,
    alignItems: 'center',
    justifyContent: 'center',
  },
  modalSub: {
    color: Palette.textSecondary,
    fontSize: 14,
    lineHeight: 20,
  },
});
