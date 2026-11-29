import React, { useState } from 'react';
import {
  View,
  Text,
  ScrollView,
  Pressable,
  StyleSheet,
  useWindowDimensions,
} from 'react-native';
import {
  Play,
  Clock,
  Flame,
  RotateCcw,
  Moon,
  Footprints,
  Droplets,
  CheckCircle2,
} from 'lucide-react';
import { Palette, Radii, Fonts } from '../theme/palette';
import {
  ActiveSessionState,
  DailyWorkout,
  Exercise,
  UserProfile,
  WorkoutPlan,
} from '../types/models';
import {
  Chip,
  CoachTipCard,
  DayStrip,
  EditorialTitle,
  ExerciseRow,
  GlassCard,
  Kicker,
  MatteCard,
  NumberCard,
  PrimaryButton,
  SecondaryButton,
} from '../components/RNDesignSystem';
import { formatSpanishDecimal, getMesocyclePhase } from '../engines/progressionEngine';
import { getCurrentDayId } from '../data/mockData';

interface HoyScreenProps {
  profile: UserProfile;
  plan: WorkoutPlan;
  latestWeight: number;
  interruptedSession: ActiveSessionState | null;
  onStartWorkout: (workout: DailyWorkout) => void;
  onResumeInterrupted: () => void;
  onDiscardInterrupted: () => void;
  onOpenExerciseGuide: (exercise: Exercise) => void;
  onGoToPlan: () => void;
}

export const HoyScreen: React.FC<HoyScreenProps> = ({
  profile,
  plan,
  latestWeight,
  interruptedSession,
  onStartWorkout,
  onResumeInterrupted,
  onDiscardInterrupted,
  onOpenExerciseGuide,
  onGoToPlan,
}) => {
  const { width } = useWindowDimensions();
  const isDesktop = width >= 900;

  const defaultDayId =
    plan.days.find((d) => d.status === 'Hoy')?.id ??
    plan.days.find((d) => d.id === getCurrentDayId())?.id ??
    plan.days.find((d) => d.exercises.length > 0)?.id ??
    plan.days[0]?.id ??
    '';

  const [selectedDayId, setSelectedDayId] = useState(defaultDayId);

  const selectedDay =
    plan.days.find((d) => d.id === selectedDayId) ?? plan.days[0];
  const phase = getMesocyclePhase(plan.mesocycleWeek);

  const completedDaysCount = plan.days.filter((d) => d.status === 'Hecho').length;
  const totalTrainingDays = plan.days.filter((d) => d.status !== 'Descanso').length;

  const isRestDay = !selectedDay || selectedDay.status === 'Descanso' || selectedDay.exercises.length === 0;
  const weightRemaining = Math.max(0, latestWeight - profile.targetWeight);

  return (
    <ScrollView contentContainerStyle={[styles.scrollContent, isDesktop && styles.scrollDesktop]}>
      <View style={styles.pageInner}>
        {/* Header */}
        <View style={styles.headerBlock}>
          <View style={styles.headerTopRow}>
            <Kicker>
              SEMANA {plan.weekNumber} · {phase.badgeText.toUpperCase()}
            </Kicker>
            <Chip
              label={`${completedDaysCount}/${Math.max(1, totalTrainingDays)} sesiones`}
              variant="gold"
            />
          </View>
          <EditorialTitle
            text={`Hola, ${profile.name.split(' ')[0]}`}
            accentWord={profile.name.split(' ')[0]}
            size={isDesktop ? 44 : 38}
          />
        </View>

        {/* Interrupted Session Recovery Banner */}
        {interruptedSession ? (
          <MatteCard style={styles.recoveryBanner}>
            <View style={styles.recoveryLeft}>
              <RotateCcw size={18} color={Palette.gold} />
              <View style={{ flex: 1, gap: 2 }}>
                <Text style={styles.recoveryTitle}>Sesión en curso detectada</Text>
                <Text style={styles.recoverySub}>
                  {interruptedSession.workout.title} · Ejercicio{' '}
                  {interruptedSession.currentExerciseIndex + 1}
                </Text>
              </View>
            </View>
            <View style={styles.recoveryActions}>
              <SecondaryButton
                label="Descartar"
                onPress={onDiscardInterrupted}
                style={{ minHeight: 40, paddingHorizontal: 12 }}
              />
              <PrimaryButton
                label="Reanudar"
                onPress={onResumeInterrupted}
                style={{ minHeight: 40, paddingHorizontal: 14 }}
              />
            </View>
          </MatteCard>
        ) : null}

        {/* 7-Day Selector Strip */}
        <DayStrip
          days={plan.days}
          selectedDayId={selectedDay?.id ?? ''}
          onSelectDay={setSelectedDayId}
        />

        {/* Responsive Main Grid */}
        <View style={[styles.mainGrid, isDesktop && styles.mainGridDesktop]}>
          {/* Left Column: Hero Card + KPIs */}
          <View style={[styles.primaryCol, isDesktop && { flex: 1.15 }]}>
            {isRestDay ? (
              <GlassCard style={styles.heroCard}>
                <View style={styles.heroHeaderRow}>
                  <Chip label={`${selectedDay?.dayOfWeekName ?? 'Hoy'} · Descanso`} variant="gold" />
                  <Moon size={18} color={Palette.champagne} />
                </View>

                <EditorialTitle
                  text="Recuperación activa"
                  accentWord="activa"
                  size={34}
                />

                <Text style={styles.heroSummary}>
                  {selectedDay?.summary ||
                    'Tu sistema nervioso y tejido muscular consolidan hoy las adaptaciones de fuerza.'}
                </Text>

                <View style={styles.restTipsList}>
                  <View style={styles.restTipItem}>
                    <Footprints size={16} color={Palette.redText} />
                    <Text style={styles.restTipText}>
                      Objetivo suave: 8.000 pasos a ritmo conversacional.
                    </Text>
                  </View>
                  <View style={styles.restTipItem}>
                    <Droplets size={16} color={Palette.champagne} />
                    <Text style={styles.restTipText}>
                      Hidratación y 7–8 h de descanso para optimizar la próxima sesión.
                    </Text>
                  </View>
                </View>

                <SecondaryButton
                  label="Ver mi semana completa"
                  onPress={onGoToPlan}
                />
              </GlassCard>
            ) : (
              <GlassCard highlighted style={styles.heroCard}>
                <View style={styles.heroHeaderRow}>
                  <Chip
                    label={
                      selectedDay.status === 'Hecho'
                        ? `${selectedDay.dayOfWeekName} · Completado`
                        : `${selectedDay.dayOfWeekName} · Día ${selectedDay.dayNumberInPlan ?? 1}`
                    }
                    variant={selectedDay.status === 'Hecho' ? 'gold' : 'accent'}
                  />
                  {selectedDay.status === 'Hecho' ? (
                    <CheckCircle2 size={18} color={Palette.gold} />
                  ) : null}
                </View>

                <EditorialTitle
                  text={selectedDay.title}
                  accentWord={selectedDay.title.split(' ').slice(-1)[0]}
                  size={34}
                />

                <Text style={styles.heroSummary}>{selectedDay.summary}</Text>

                <View style={styles.heroMetaRow}>
                  <View style={styles.heroMetaItem}>
                    <Clock size={15} color={Palette.textSecondary} />
                    <Text style={styles.heroMetaText}>{selectedDay.targetMinutes} min</Text>
                  </View>
                  <View style={styles.heroMetaItem}>
                    <Flame size={15} color={Palette.redText} />
                    <Text style={styles.heroMetaText}>
                      {selectedDay.exercises.length} ejercicios
                    </Text>
                  </View>
                  {selectedDay.muscleGroups.slice(0, 2).map((m) => (
                    <Chip key={m} label={m} variant="subtle" />
                  ))}
                </View>

                <PrimaryButton
                  label={
                    selectedDay.status === 'Hecho'
                      ? 'Repetir sesión'
                      : 'Empezar entrenamiento'
                  }
                  onPress={() => onStartWorkout(selectedDay)}
                  icon={<Play size={17} color={Palette.paper} fill={Palette.paper} />}
                />
              </GlassCard>
            )}

            {/* Quick KPI Strip */}
            <View style={styles.kpiRow}>
              <NumberCard
                label="Peso actual"
                value={formatSpanishDecimal(latestWeight)}
                unit="kg"
                footnote={
                  weightRemaining > 0
                    ? `A ${formatSpanishDecimal(weightRemaining)} kg de tu meta`
                    : 'Meta alcanzada'
                }
              />
              <NumberCard
                label="Sesiones totales"
                value={String(profile.completedSessionsCount)}
                footnote={phase.name}
                accent
              />
            </View>
          </View>

          {/* Right Column: Exercises Preview + Coach Tip */}
          <View style={[styles.secondaryCol, isDesktop && { flex: 1 }]}>
            {!isRestDay ? (
              <View style={styles.sectionBlock}>
                <View style={styles.sectionHeader}>
                  <Text style={styles.sectionTitle}>Bloque de ejercicios</Text>
                  <Text style={styles.sectionCaption}>Toca un ejercicio para ver la guía técnica</Text>
                </View>
                <View style={styles.exerciseList}>
                  {selectedDay.exercises.map((ex, idx) => (
                    <ExerciseRow
                      key={ex.id}
                      exercise={ex}
                      index={idx}
                      onPressGuide={() => onOpenExerciseGuide(ex)}
                    />
                  ))}
                </View>
              </View>
            ) : null}

            <CoachTipCard
              label={`FASE DEL MESOCICLO · SEMANA ${phase.week}/4`}
              text={phase.subtitle}
            />
          </View>
        </View>
      </View>
    </ScrollView>
  );
};

const styles = StyleSheet.create({
  scrollContent: {
    paddingHorizontal: 18,
    paddingTop: 20,
    paddingBottom: 108,
  },
  scrollDesktop: {
    paddingHorizontal: 28,
    paddingTop: 28,
    paddingBottom: 48,
  },
  pageInner: {
    width: '100%',
    maxWidth: 1120,
    alignSelf: 'center',
    gap: 20,
  },
  headerBlock: {
    gap: 8,
  },
  headerTopRow: {
    flexDirection: 'row',
    alignItems: 'center',
    justifyContent: 'space-between',
    flexWrap: 'wrap',
    gap: 8,
  },
  recoveryBanner: {
    borderColor: Palette.goldBorderTint,
    gap: 12,
  },
  recoveryLeft: {
    flexDirection: 'row',
    alignItems: 'center',
    gap: 10,
  },
  recoveryTitle: {
    color: Palette.champagne,
    fontSize: 14,
    fontWeight: '700',
  },
  recoverySub: {
    color: Palette.textSecondary,
    fontSize: 13,
  },
  recoveryActions: {
    flexDirection: 'row',
    justifyContent: 'flex-end',
    gap: 8,
  },
  mainGrid: {
    gap: 18,
  },
  mainGridDesktop: {
    flexDirection: 'row',
    alignItems: 'flex-start',
    gap: 22,
  },
  primaryCol: {
    gap: 16,
  },
  secondaryCol: {
    gap: 16,
  },
  heroCard: {
    gap: 14,
  },
  heroHeaderRow: {
    flexDirection: 'row',
    alignItems: 'center',
    justifyContent: 'space-between',
  },
  heroSummary: {
    color: Palette.textSecondary,
    fontSize: 14,
    lineHeight: 21,
    fontFamily: Fonts.sans,
  },
  heroMetaRow: {
    flexDirection: 'row',
    alignItems: 'center',
    flexWrap: 'wrap',
    gap: 12,
  },
  heroMetaItem: {
    flexDirection: 'row',
    alignItems: 'center',
    gap: 5,
  },
  heroMetaText: {
    color: Palette.paper,
    fontSize: 13,
    fontWeight: '600',
    fontVariant: ['tabular-nums'],
  },
  restTipsList: {
    gap: 10,
    paddingVertical: 4,
  },
  restTipItem: {
    flexDirection: 'row',
    alignItems: 'center',
    gap: 10,
  },
  restTipText: {
    flex: 1,
    color: Palette.paper,
    fontSize: 13,
    lineHeight: 19,
  },
  kpiRow: {
    flexDirection: 'row',
    gap: 12,
  },
  sectionBlock: {
    gap: 10,
  },
  sectionHeader: {
    flexDirection: 'row',
    alignItems: 'baseline',
    justifyContent: 'space-between',
    flexWrap: 'wrap',
    gap: 6,
  },
  sectionTitle: {
    color: Palette.paper,
    fontSize: 16,
    fontWeight: '700',
    fontFamily: Fonts.sans,
  },
  sectionCaption: {
    color: Palette.textTertiary,
    fontSize: 12,
  },
  exerciseList: {
    gap: 8,
  },
});
