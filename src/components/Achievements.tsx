import React, { useMemo, useState } from 'react';
import { View, Text, Pressable, StyleSheet } from 'react-native';
import {
  Award,
  CalendarCheck,
  Check,
  Flame,
  Scale,
  Target,
  Trophy,
} from 'lucide-react';
import { Palette, Radii, Fonts } from '../theme/palette';
import {
  UserProfile,
  WeightEntry,
  WorkoutPlan,
  WorkoutSessionRecord,
} from '../types/models';
import { MatteCard } from './RNDesignSystem';
import { formatSpanishDecimal } from '../engines/progressionEngine';

export interface AchievementsProps {
  profile: UserProfile;
  sessions: WorkoutSessionRecord[];
  weights: WeightEntry[];
  plan: WorkoutPlan;
}

type MilestoneFilter = 'all' | 'unlocked' | 'in_progress';

interface MilestoneItem {
  id: string;
  title: string;
  description: string;
  current: number;
  target: number;
  unitLabel: string;
  unlocked: boolean;
  progressRatio: number;
  icon: 'award' | 'trophy' | 'calendar' | 'flame' | 'scale' | 'target';
}

function getMondayWeekKey(date: Date): string {
  const d = new Date(date.getFullYear(), date.getMonth(), date.getDate());
  const day = d.getDay(); // 0=Sun..6=Sat
  const diffToMonday = day === 0 ? -6 : 1 - day;
  d.setDate(d.getDate() + diffToMonday);
  const year = d.getFullYear();
  const month = String(d.getMonth() + 1).padStart(2, '0');
  const dayNum = String(d.getDate()).padStart(2, '0');
  return `${year}-${month}-${dayNum}`;
}

function addWeeksToKey(mondayKey: string, deltaWeeks: number): string {
  const [y, m, d] = mondayKey.split('-').map(Number);
  const dt = new Date(y, (m || 1) - 1, d || 1);
  dt.setDate(dt.getDate() + deltaWeeks * 7);
  const year = dt.getFullYear();
  const month = String(dt.getMonth() + 1).padStart(2, '0');
  const dayNum = String(dt.getDate()).padStart(2, '0');
  return `${year}-${month}-${dayNum}`;
}

/**
 * Calculates consecutive weeks meeting the weekly session threshold
 * using recorded WorkoutSessionRecord dates plus completed days in the active plan.
 */
function calculateConsecutiveConsistentWeeks(
  sessions: WorkoutSessionRecord[],
  plan: WorkoutPlan,
  daysPerWeek: number
): number {
  const minSessionsPerWeek = Math.max(1, Math.min(daysPerWeek, 2));
  const countsByWeek = new Map<string, number>();

  for (const session of sessions) {
    const parsed = new Date(session.date);
    if (!Number.isNaN(parsed.getTime())) {
      const key = getMondayWeekKey(parsed);
      countsByWeek.set(key, (countsByWeek.get(key) ?? 0) + 1);
    }
  }

  const currentWeekKey = getMondayWeekKey(new Date());
  const completedInCurrentPlan = plan.days.filter((d) => d.status === 'Hecho').length;
  if (completedInCurrentPlan > (countsByWeek.get(currentWeekKey) ?? 0)) {
    countsByWeek.set(currentWeekKey, completedInCurrentPlan);
  }

  const qualifyingWeeks = new Set<string>();
  for (const [weekKey, count] of countsByWeek.entries()) {
    if (count >= minSessionsPerWeek) {
      qualifyingWeeks.add(weekKey);
    }
  }

  if (qualifyingWeeks.size === 0) return 0;

  // Measure active streak ending in the current week or previous week
  const prevWeekKey = addWeeksToKey(currentWeekKey, -1);
  let cursor: string | null = qualifyingWeeks.has(currentWeekKey)
    ? currentWeekKey
    : qualifyingWeeks.has(prevWeekKey)
      ? prevWeekKey
      : null;

  let activeStreak = 0;
  while (cursor && qualifyingWeeks.has(cursor)) {
    activeStreak += 1;
    cursor = addWeeksToKey(cursor, -1);
  }

  // Also check best historical consecutive run so unlocked milestones persist
  const sortedKeys = Array.from(qualifyingWeeks).sort();
  let bestStreak = activeStreak;
  let running = 0;
  let prevKey: string | null = null;
  for (const key of sortedKeys) {
    if (prevKey && addWeeksToKey(prevKey, 1) === key) {
      running += 1;
    } else {
      running = 1;
    }
    if (running > bestStreak) {
      bestStreak = running;
    }
    prevKey = key;
  }

  return bestStreak;
}

const MilestoneIcon: React.FC<{
  type: MilestoneItem['icon'];
  unlocked: boolean;
}> = ({ type, unlocked }) => {
  const color = unlocked ? Palette.champagne : Palette.textTertiary;
  const size = 16;

  switch (type) {
    case 'award':
      return <Award size={size} color={color} strokeWidth={2} />;
    case 'trophy':
      return <Trophy size={size} color={color} strokeWidth={2} />;
    case 'calendar':
      return <CalendarCheck size={size} color={color} strokeWidth={2} />;
    case 'flame':
      return <Flame size={size} color={color} strokeWidth={2} />;
    case 'scale':
      return <Scale size={size} color={color} strokeWidth={2} />;
    case 'target':
      return <Target size={size} color={color} strokeWidth={2} />;
  }
};

export const Achievements: React.FC<AchievementsProps> = ({
  profile,
  sessions,
  weights,
  plan,
}) => {
  const [filter, setFilter] = useState<MilestoneFilter>('all');

  const { milestones, unlockedCount, consecutiveWeeks, nextMilestone } = useMemo(() => {
    const planCompletedCount = plan.days.filter((d) => d.status === 'Hecho').length;
    const totalSessions = Math.max(
      profile.completedSessionsCount,
      sessions.length,
      planCompletedCount
    );

    const streakWeeks = calculateConsecutiveConsistentWeeks(
      sessions,
      plan,
      profile.daysPerWeek
    );

    const sortedWeights = [...weights].sort(
      (a, b) => new Date(a.date).getTime() - new Date(b.date).getTime()
    );
    const weightEntriesCount = sortedWeights.length;

    const firstWeight = sortedWeights[0]?.weightKg ?? profile.currentWeight;
    const latestWeight =
      sortedWeights[sortedWeights.length - 1]?.weightKg ?? profile.currentWeight;
    const weightDiffTowardTarget =
      profile.targetWeight <= firstWeight
        ? Math.max(0, Number((firstWeight - latestWeight).toFixed(1)))
        : Math.max(0, Number((latestWeight - firstWeight).toFixed(1)));
    const targetReached =
      profile.targetWeight <= firstWeight
        ? latestWeight <= profile.targetWeight
        : latestWeight >= profile.targetWeight;

    const list: MilestoneItem[] = [
      {
        id: 'first_session',
        title: 'Primera sesión completada',
        description: 'Rompe la inercia y completa tu primer entrenamiento guiado.',
        current: Math.min(totalSessions, 1),
        target: 1,
        unitLabel: 'sesión',
        unlocked: totalSessions >= 1,
        progressRatio: Math.min(1, totalSessions / 1),
        icon: 'award',
      },
      {
        id: 'ten_sessions',
        title: '10 sesiones completadas',
        description: 'Construye el hábito entrenando de forma constante con tu plan.',
        current: Math.min(totalSessions, 10),
        target: 10,
        unitLabel: 'sesiones',
        unlocked: totalSessions >= 10,
        progressRatio: Math.min(1, totalSessions / 10),
        icon: 'trophy',
      },
      {
        id: 'consecutive_weeks',
        title: 'Constancia en semanas consecutivas',
        description: 'Cumple tus entrenamientos durante 2 semanas seguidas sin fallar.',
        current: Math.min(streakWeeks, 2),
        target: 2,
        unitLabel: 'semanas',
        unlocked: streakWeeks >= 2,
        progressRatio: Math.min(1, streakWeeks / 2),
        icon: 'calendar',
      },
      {
        id: 'twenty_five_sessions',
        title: '25 sesiones de fuerza',
        description: 'Nivel de constancia consolidado con sobrecarga progresiva.',
        current: Math.min(totalSessions, 25),
        target: 25,
        unitLabel: 'sesiones',
        unlocked: totalSessions >= 25,
        progressRatio: Math.min(1, totalSessions / 25),
        icon: 'flame',
      },
      {
        id: 'weight_tracking_7',
        title: 'Control de peso constante',
        description: 'Registra al menos 7 pesajes para afinar tu tendencia semanal.',
        current: Math.min(weightEntriesCount, 7),
        target: 7,
        unitLabel: 'registros',
        unlocked: weightEntriesCount >= 7,
        progressRatio: Math.min(1, weightEntriesCount / 7),
        icon: 'scale',
      },
      {
        id: 'target_momentum',
        title: 'Primer kilo hacia tu meta',
        description: `Avanza 1,0 kg hacia tu peso objetivo (${formatSpanishDecimal(profile.targetWeight)} kg).`,
        current: targetReached ? 1 : Math.min(weightDiffTowardTarget, 1),
        target: 1,
        unitLabel: 'kg',
        unlocked: targetReached || weightDiffTowardTarget >= 1,
        progressRatio: targetReached ? 1 : Math.min(1, weightDiffTowardTarget / 1),
        icon: 'target',
      },
    ];

    const unlocked = list.filter((m) => m.unlocked).length;
    const closestUpcoming =
      list
        .filter((m) => !m.unlocked)
        .sort((a, b) => b.progressRatio - a.progressRatio)[0] ?? null;

    return {
      milestones: list,
      unlockedCount: unlocked,
      consecutiveWeeks: streakWeeks,
      nextMilestone: closestUpcoming,
    };
  }, [profile, sessions, weights, plan]);

  const visibleMilestones = useMemo(() => {
    if (filter === 'unlocked') return milestones.filter((m) => m.unlocked);
    if (filter === 'in_progress') return milestones.filter((m) => !m.unlocked);
    return milestones;
  }, [milestones, filter]);

  const overallPercent = Math.round((unlockedCount / milestones.length) * 100);

  return (
    <MatteCard style={styles.card}>
      {/* Header & Summary */}
      <View style={styles.headerRow}>
        <View style={{ flex: 1, gap: 3 }}>
          <Text style={styles.title}>Logros y constancia</Text>
          <Text style={styles.subtitle}>
            {unlockedCount} de {milestones.length} desbloqueados · Racha:{' '}
            {consecutiveWeeks} {consecutiveWeeks === 1 ? 'semana' : 'semanas'}
          </Text>
        </View>
        <Text style={styles.percentText}>{overallPercent}%</Text>
      </View>

      {/* Overall progress track */}
      <View style={styles.overallTrack}>
        <View
          style={[
            styles.overallFill,
            { width: `${Math.max(4, overallPercent)}%` as unknown as number },
          ]}
        />
      </View>

      {/* Interactive Filter Tabs */}
      <View style={styles.filterRow}>
        {(
          [
            { key: 'all', label: `Todos (${milestones.length})` },
            { key: 'unlocked', label: `Logrados (${unlockedCount})` },
            {
              key: 'in_progress',
              label: `En progreso (${milestones.length - unlockedCount})`,
            },
          ] as const
        ).map((tab) => {
          const active = filter === tab.key;
          return (
            <Pressable
              key={tab.key}
              onPress={() => setFilter(tab.key)}
              accessibilityRole="button"
              style={[styles.filterBtn, active && styles.filterBtnActive]}
            >
              <Text
                style={[styles.filterText, active && styles.filterTextActive]}
                numberOfLines={1}
              >
                {tab.label}
              </Text>
            </Pressable>
          );
        })}
      </View>

      {/* Milestone List */}
      {visibleMilestones.length === 0 ? (
        <View style={styles.emptyBox}>
          <Text style={styles.emptyText}>
            {filter === 'unlocked'
              ? 'Completa tu primera sesión o registra tu peso para desbloquear tu primer logro.'
              : 'Has completado todos los logros disponibles. Excelente constancia.'}
          </Text>
        </View>
      ) : (
        <View style={styles.listWrap}>
          {visibleMilestones.map((item, idx) => {
            const isLast = idx === visibleMilestones.length - 1;
            const progressPct = Math.round(item.progressRatio * 100);
            const currentDisplay =
              item.unitLabel === 'kg'
                ? formatSpanishDecimal(item.current, 1)
                : String(item.current);
            const targetDisplay =
              item.unitLabel === 'kg'
                ? formatSpanishDecimal(item.target, 1)
                : String(item.target);

            return (
              <View
                key={item.id}
                style={[styles.itemRow, !isLast && styles.itemDivider]}
              >
                <View
                  style={[
                    styles.iconBox,
                    item.unlocked ? styles.iconBoxUnlocked : styles.iconBoxLocked,
                  ]}
                >
                  <MilestoneIcon type={item.icon} unlocked={item.unlocked} />
                </View>

                <View style={styles.itemContent}>
                  <View style={styles.itemTopLine}>
                    <Text
                      style={[
                        styles.itemTitle,
                        !item.unlocked && styles.itemTitleLocked,
                      ]}
                    >
                      {item.title}
                    </Text>

                    {item.unlocked ? (
                      <View style={styles.unlockedLabelWrap}>
                        <Check size={13} color={Palette.champagne} strokeWidth={2.5} />
                        <Text style={styles.unlockedLabel}>Logrado</Text>
                      </View>
                    ) : (
                      <Text style={styles.progressCounter}>
                        {currentDisplay}/{targetDisplay} {item.unitLabel}
                      </Text>
                    )}
                  </View>

                  <Text style={styles.itemDesc}>{item.description}</Text>

                  <View style={styles.itemBarTrack}>
                    <View
                      style={[
                        styles.itemBarFill,
                        item.unlocked
                          ? styles.itemBarFillUnlocked
                          : styles.itemBarFillActive,
                        { width: `${Math.max(item.unlocked ? 100 : progressPct, 0)}%` as unknown as number },
                      ]}
                    />
                  </View>
                </View>
              </View>
            );
          })}
        </View>
      )}

      {/* Next Milestone Motivation Cue */}
      {nextMilestone ? (
        <View style={styles.nextCueRow}>
          <Text style={styles.nextCueText}>
            Próximo hito: <Text style={styles.nextCueHighlight}>{nextMilestone.title}</Text> (
            {Math.round(nextMilestone.progressRatio * 100)}% completado)
          </Text>
        </View>
      ) : null}
    </MatteCard>
  );
};

const styles = StyleSheet.create({
  card: {
    gap: 14,
  },
  headerRow: {
    flexDirection: 'row',
    alignItems: 'center',
    justifyContent: 'space-between',
    gap: 12,
  },
  title: {
    color: Palette.paper,
    fontSize: 16,
    fontWeight: '700',
    fontFamily: Fonts.sans,
  },
  subtitle: {
    color: Palette.textSecondary,
    fontSize: 12,
    fontFamily: Fonts.sans,
    fontVariant: ['tabular-nums'],
  },
  percentText: {
    color: Palette.champagne,
    fontSize: 18,
    fontWeight: '700',
    fontFamily: Fonts.sans,
    fontVariant: ['tabular-nums'],
  },
  overallTrack: {
    height: 6,
    borderRadius: 999,
    backgroundColor: Palette.borderSubtle,
    overflow: 'hidden',
  },
  overallFill: {
    height: '100%',
    borderRadius: 999,
    backgroundColor: Palette.gold,
  },
  filterRow: {
    flexDirection: 'row',
    gap: 6,
    backgroundColor: Palette.surfaceElevated,
    padding: 4,
    borderRadius: Radii.md,
    borderWidth: 1,
    borderColor: Palette.borderSubtle,
  },
  filterBtn: {
    flex: 1,
    minHeight: 38,
    borderRadius: Radii.sm,
    alignItems: 'center',
    justifyContent: 'center',
    paddingHorizontal: 4,
  },
  filterBtnActive: {
    backgroundColor: Palette.matte,
    borderWidth: 1,
    borderColor: Palette.borderStrong,
  },
  filterText: {
    color: Palette.textSecondary,
    fontSize: 11,
    fontWeight: '600',
    fontFamily: Fonts.sans,
    fontVariant: ['tabular-nums'],
  },
  filterTextActive: {
    color: Palette.paper,
  },
  emptyBox: {
    paddingVertical: 18,
    paddingHorizontal: 10,
    alignItems: 'center',
  },
  emptyText: {
    color: Palette.textSecondary,
    fontSize: 13,
    textAlign: 'center',
    lineHeight: 19,
  },
  listWrap: {
    gap: 0,
  },
  itemRow: {
    flexDirection: 'row',
    alignItems: 'flex-start',
    gap: 12,
    paddingVertical: 12,
  },
  itemDivider: {
    borderBottomWidth: 1,
    borderBottomColor: Palette.borderSubtle,
  },
  iconBox: {
    width: 36,
    height: 36,
    borderRadius: 10,
    borderWidth: 1,
    alignItems: 'center',
    justifyContent: 'center',
    marginTop: 2,
  },
  iconBoxUnlocked: {
    backgroundColor: Palette.goldTint,
    borderColor: Palette.goldBorderTint,
  },
  iconBoxLocked: {
    backgroundColor: Palette.surfaceElevated,
    borderColor: Palette.borderSubtle,
  },
  itemContent: {
    flex: 1,
    gap: 5,
  },
  itemTopLine: {
    flexDirection: 'row',
    alignItems: 'center',
    justifyContent: 'space-between',
    gap: 8,
  },
  itemTitle: {
    flex: 1,
    color: Palette.paper,
    fontSize: 14,
    fontWeight: '700',
    fontFamily: Fonts.sans,
  },
  itemTitleLocked: {
    color: Palette.textPrimary,
  },
  unlockedLabelWrap: {
    flexDirection: 'row',
    alignItems: 'center',
    gap: 4,
  },
  unlockedLabel: {
    color: Palette.champagne,
    fontSize: 12,
    fontWeight: '700',
    fontFamily: Fonts.sans,
  },
  progressCounter: {
    color: Palette.textSecondary,
    fontSize: 12,
    fontWeight: '600',
    fontFamily: Fonts.sans,
    fontVariant: ['tabular-nums'],
  },
  itemDesc: {
    color: Palette.textSecondary,
    fontSize: 12,
    lineHeight: 17,
    fontFamily: Fonts.sans,
  },
  itemBarTrack: {
    height: 4,
    borderRadius: 999,
    backgroundColor: Palette.borderSubtle,
    overflow: 'hidden',
    marginTop: 2,
  },
  itemBarFill: {
    height: '100%',
    borderRadius: 999,
  },
  itemBarFillUnlocked: {
    backgroundColor: Palette.gold,
  },
  itemBarFillActive: {
    backgroundColor: Palette.red,
  },
  nextCueRow: {
    paddingTop: 10,
    borderTopWidth: 1,
    borderTopColor: Palette.borderSubtle,
  },
  nextCueText: {
    color: Palette.textSecondary,
    fontSize: 12,
    lineHeight: 17,
    fontVariant: ['tabular-nums'],
  },
  nextCueHighlight: {
    color: Palette.champagne,
    fontWeight: '600',
  },
});
