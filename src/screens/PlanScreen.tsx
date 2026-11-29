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
  ChevronDown,
  ChevronUp,
  Play,
  RefreshCw,
  Check,
  Clock,
  Sparkles,
} from 'lucide-react';
import { Palette, Radii, Fonts } from '../theme/palette';
import { DailyWorkout, Exercise, WorkoutPlan } from '../types/models';
import {
  Chip,
  EditorialTitle,
  ExerciseRow,
  GlassCard,
  Kicker,
  MatteCard,
  PrimaryButton,
  SecondaryButton,
} from '../components/RNDesignSystem';
import { getMesocyclePhase } from '../engines/progressionEngine';

interface PlanScreenProps {
  plan: WorkoutPlan;
  planSource: 'gemini_ai' | 'cloud_function' | 'local_engine' | 'firestore';
  onStartWorkout: (workout: DailyWorkout) => void;
  onRegeneratePlan: () => void;
  onOpenExerciseGuide: (exercise: Exercise) => void;
}

export const PlanScreen: React.FC<PlanScreenProps> = ({
  plan,
  planSource,
  onStartWorkout,
  onRegeneratePlan,
  onOpenExerciseGuide,
}) => {
  const { width } = useWindowDimensions();
  const isDesktop = width >= 900;

  const initialExpanded =
    plan.days.find((d) => d.status === 'Hoy')?.id ??
    plan.days.find((d) => d.exercises.length > 0)?.id ??
    null;

  const [expandedDayId, setExpandedDayId] = useState<string | null>(initialExpanded);
  const phase = getMesocyclePhase(plan.mesocycleWeek);

  const trainingDays = plan.days.filter((d) => d.status !== 'Descanso');
  const completedCount = trainingDays.filter((d) => d.status === 'Hecho').length;

  return (
    <ScrollView contentContainerStyle={[styles.scrollContent, isDesktop && styles.scrollDesktop]}>
      <View style={styles.pageInner}>
        <View style={styles.headerBlock}>
          <Kicker>PLANIFICACIÓN SEMANAL</Kicker>
          <EditorialTitle
            text={plan.title}
            accentWord={plan.title.split(' ').slice(-1)[0]}
            size={isDesktop ? 42 : 36}
          />
        </View>

        {/* Mesocycle Hero Card (max 1 glass card per screen) */}
        <GlassCard style={styles.mesocycleHero}>
          <View style={styles.heroTopRow}>
            <View style={{ flex: 1, gap: 6 }}>
              <View style={styles.badgesRow}>
                <Chip label={`Semana ${plan.weekNumber}`} variant="accent" />
                <Chip
                  label={`Mesociclo ${phase.week}/4 · ${phase.badgeText}`}
                  variant={plan.isDeloadWeek ? 'gold' : 'default'}
                />
                {planSource === 'gemini_ai' ? (
                  <Chip label="Gemini IA" variant="gold" />
                ) : planSource === 'cloud_function' ? (
                  <Chip label="Cloud IA" variant="gold" />
                ) : null}
              </View>
              <Text style={styles.heroSub}>{phase.subtitle}</Text>
            </View>

            <SecondaryButton
              label="Regenerar semana"
              onPress={onRegeneratePlan}
              icon={<RefreshCw size={15} color={Palette.paper} />}
              style={{ minHeight: 44 }}
            />
          </View>

          <View style={styles.progressBarWrap}>
            <View style={styles.progressBarHeader}>
              <Text style={styles.progressLabel}>Progreso de la semana</Text>
              <Text style={styles.progressCount}>
                {completedCount} de {Math.max(1, trainingDays.length)} completadas
              </Text>
            </View>
            <View style={styles.progressTrack}>
              <View
                style={[
                  styles.progressFill,
                  {
                    width: `${Math.round(
                      (completedCount / Math.max(1, trainingDays.length)) * 100
                    )}%` as unknown as number,
                  },
                ]}
              />
            </View>
          </View>
        </GlassCard>

        {/* 7-Day Matte Cards List */}
        <View style={[styles.daysList, isDesktop && styles.daysGridDesktop]}>
          {plan.days.map((day) => {
            const isRest = day.status === 'Descanso' || day.exercises.length === 0;
            const isExpanded = expandedDayId === day.id;
            const isDone = day.status === 'Hecho';
            const isToday = day.status === 'Hoy';

            return (
              <MatteCard
                key={day.id}
                style={[
                  styles.dayCard,
                  isToday && styles.dayCardToday,
                  isDesktop && styles.dayCardDesktop,
                ]}
              >
                <Pressable
                  onPress={() => {
                    if (!isRest) {
                      setExpandedDayId(isExpanded ? null : day.id);
                    }
                  }}
                  style={styles.dayHeaderPress}
                >
                  <View
                    style={[
                      styles.dayLetterBox,
                      isToday && styles.dayLetterToday,
                      isDone && styles.dayLetterDone,
                    ]}
                  >
                    {isDone ? (
                      <Check size={16} color={Palette.champagne} strokeWidth={2.5} />
                    ) : (
                      <Text
                        style={[
                          styles.dayLetterText,
                          isToday && { color: Palette.paper },
                        ]}
                      >
                        {day.dayOfWeekLetter}
                      </Text>
                    )}
                  </View>

                  <View style={{ flex: 1, gap: 3 }}>
                    <View style={styles.dayTitleRow}>
                      <Text style={styles.dayName}>{day.dayOfWeekName}</Text>
                      <Chip
                        label={day.status}
                        variant={
                          isToday ? 'accent' : isDone ? 'gold' : 'subtle'
                        }
                      />
                    </View>
                    <Text style={[styles.dayWorkoutTitle, isRest && { color: Palette.textSecondary }]}>
                      {day.title}
                    </Text>
                    {!isRest ? (
                      <View style={styles.dayMetaInline}>
                        <Clock size={12} color={Palette.textTertiary} />
                        <Text style={styles.dayMetaText}>
                          {day.targetMinutes} min · {day.exercises.length} ejercicios
                        </Text>
                      </View>
                    ) : null}
                  </View>

                  {!isRest ? (
                    <View style={styles.expandIconWrap}>
                      {isExpanded ? (
                        <ChevronUp size={18} color={Palette.textSecondary} />
                      ) : (
                        <ChevronDown size={18} color={Palette.textSecondary} />
                      )}
                    </View>
                  ) : null}
                </Pressable>

                {isExpanded && !isRest ? (
                  <View style={styles.expandedBody}>
                    <Text style={styles.daySummary}>{day.summary}</Text>
                    <View style={styles.exercisesStack}>
                      {day.exercises.map((ex, idx) => (
                        <ExerciseRow
                          key={ex.id}
                          exercise={ex}
                          index={idx}
                          onPressGuide={() => onOpenExerciseGuide(ex)}
                        />
                      ))}
                    </View>
                    <PrimaryButton
                      label={isDone ? 'Repetir esta sesión' : 'Iniciar esta sesión'}
                      onPress={() => onStartWorkout(day)}
                      icon={<Play size={16} color={Palette.paper} fill={Palette.paper} />}
                    />
                  </View>
                ) : null}
              </MatteCard>
            );
          })}
        </View>

        <View style={styles.footerNote}>
          <Sparkles size={14} color={Palette.gold} />
          <Text style={styles.footerNoteText}>
            Al terminar cada entrenamiento, PesoCoach ajusta automáticamente las cargas de la próxima semana según tu esfuerzo percibido.
          </Text>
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
    gap: 6,
  },
  mesocycleHero: {
    gap: 16,
  },
  heroTopRow: {
    flexDirection: 'row',
    alignItems: 'center',
    justifyContent: 'space-between',
    flexWrap: 'wrap',
    gap: 14,
  },
  badgesRow: {
    flexDirection: 'row',
    flexWrap: 'wrap',
    gap: 8,
  },
  heroSub: {
    color: Palette.textSecondary,
    fontSize: 14,
    lineHeight: 20,
  },
  progressBarWrap: {
    gap: 8,
  },
  progressBarHeader: {
    flexDirection: 'row',
    justifyContent: 'space-between',
    alignItems: 'center',
  },
  progressLabel: {
    color: Palette.textSecondary,
    fontSize: 12,
    fontWeight: '600',
  },
  progressCount: {
    color: Palette.champagne,
    fontSize: 13,
    fontWeight: '600',
    fontVariant: ['tabular-nums'],
  },
  progressTrack: {
    height: 6,
    borderRadius: 3,
    backgroundColor: Palette.borderStrong,
    overflow: 'hidden',
  },
  progressFill: {
    height: '100%',
    backgroundColor: Palette.red,
    borderRadius: 3,
  },
  daysList: {
    gap: 10,
  },
  daysGridDesktop: {
    gap: 12,
  },
  dayCard: {
    padding: 0,
    overflow: 'hidden',
  },
  dayCardDesktop: {
    width: '100%',
  },
  dayCardToday: {
    borderColor: Palette.redBorderTint,
  },
  dayHeaderPress: {
    minHeight: 72,
    padding: 16,
    flexDirection: 'row',
    alignItems: 'center',
    gap: 14,
  },
  dayLetterBox: {
    width: 40,
    height: 40,
    borderRadius: 12,
    backgroundColor: Palette.surfaceElevated,
    borderWidth: 1,
    borderColor: Palette.borderStrong,
    alignItems: 'center',
    justifyContent: 'center',
  },
  dayLetterToday: {
    backgroundColor: Palette.red,
    borderColor: Palette.redHi,
  },
  dayLetterDone: {
    backgroundColor: Palette.goldTint,
    borderColor: Palette.goldBorderTint,
  },
  dayLetterText: {
    color: Palette.textSecondary,
    fontSize: 15,
    fontWeight: '700',
  },
  dayTitleRow: {
    flexDirection: 'row',
    alignItems: 'center',
    gap: 8,
  },
  dayName: {
    color: Palette.textSecondary,
    fontSize: 12,
    fontWeight: '600',
    textTransform: 'uppercase',
    letterSpacing: 0.8,
  },
  dayWorkoutTitle: {
    color: Palette.paper,
    fontSize: 16,
    fontWeight: '700',
    fontFamily: Fonts.sans,
  },
  dayMetaInline: {
    flexDirection: 'row',
    alignItems: 'center',
    gap: 5,
    marginTop: 2,
  },
  dayMetaText: {
    color: Palette.textTertiary,
    fontSize: 12,
    fontVariant: ['tabular-nums'],
  },
  expandIconWrap: {
    width: 36,
    height: 36,
    alignItems: 'center',
    justifyContent: 'center',
  },
  expandedBody: {
    paddingHorizontal: 16,
    paddingBottom: 16,
    paddingTop: 4,
    gap: 14,
    borderTopWidth: 1,
    borderTopColor: Palette.borderSubtle,
  },
  daySummary: {
    color: Palette.textSecondary,
    fontSize: 13,
    lineHeight: 19,
  },
  exercisesStack: {
    gap: 8,
  },
  footerNote: {
    flexDirection: 'row',
    alignItems: 'center',
    gap: 10,
    paddingHorizontal: 6,
  },
  footerNoteText: {
    flex: 1,
    color: Palette.textTertiary,
    fontSize: 12,
    lineHeight: 18,
  },
});
