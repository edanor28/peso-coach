import React, { useState } from 'react';
import {
  View,
  Text,
  Pressable,
  StyleSheet,
  Platform,
  StyleProp,
  ViewStyle,
  TextStyle,
  useWindowDimensions,
} from 'react-native';
import {
  Flame,
  Calendar,
  TrendingUp,
  User,
  Check,
  ChevronRight,
  Sparkles,
  BookOpen,
} from 'lucide-react';
import { Palette, Radii, Fonts } from '../theme/palette';
import {
  DailyWorkout,
  Exercise,
  TabItem,
  WeightEntry,
  WeightRange,
  WorkoutSet,
} from '../types/models';
import { formatSpanishDecimal } from '../engines/progressionEngine';

const webGlassBackdrop: ViewStyle =
  Platform.OS === 'web'
    ? ({
        backdropFilter: 'blur(24px) saturate(140%)',
        WebkitBackdropFilter: 'blur(24px) saturate(140%)',
      } as unknown as ViewStyle)
    : {};

const webAmbientStyle: ViewStyle =
  Platform.OS === 'web'
    ? ({
        backgroundImage:
          'radial-gradient(ellipse 68% 42% at 18% 6%, rgba(155, 17, 30, 0.34), transparent 72%), radial-gradient(ellipse 56% 42% at 86% 18%, rgba(230, 57, 70, 0.14), transparent 70%), radial-gradient(ellipse 60% 45% at 50% 96%, rgba(155, 17, 30, 0.16), transparent 75%)',
      } as unknown as ViewStyle)
    : {};

// ============================================================================
// AmbientBackground
// ============================================================================

export const AmbientBackground: React.FC<{ children: React.ReactNode }> = ({ children }) => {
  return (
    <View style={[styles.ambientRoot, webAmbientStyle]}>
      {children}
    </View>
  );
};

// ============================================================================
// GlassCard (Floating Hero / Accent Surface — max 1 hero per screen)
// ============================================================================

export const GlassCard: React.FC<{
  children: React.ReactNode;
  style?: StyleProp<ViewStyle>;
  highlighted?: boolean;
}> = ({ children, style, highlighted }) => (
  <View
    style={[
      styles.glassCard,
      webGlassBackdrop,
      highlighted && styles.glassCardHighlighted,
      style,
    ]}
  >
    {children}
  </View>
);

// ============================================================================
// MatteCard (Lists, Rows, Secondary Blocks)
// ============================================================================

export const MatteCard: React.FC<{
  children: React.ReactNode;
  style?: StyleProp<ViewStyle>;
}> = ({ children, style }) => <View style={[styles.matteCard, style]}>{children}</View>;

// ============================================================================
// EditorialTitle (Instrument Serif + Blush Italic Accent Word)
// ============================================================================

export const EditorialTitle: React.FC<{
  text: string;
  accentWord?: string;
  size?: number;
  style?: TextStyle;
}> = ({ text, accentWord, size = 38, style }) => {
  if (!accentWord || !text.includes(accentWord)) {
    return (
      <Text style={[styles.editorialTitle, { fontSize: size, lineHeight: size * 1.08 }, style]}>
        {text}
      </Text>
    );
  }

  const idx = text.lastIndexOf(accentWord);
  const before = text.slice(0, idx);
  const after = text.slice(idx + accentWord.length);

  return (
    <Text style={[styles.editorialTitle, { fontSize: size, lineHeight: size * 1.08 }, style]}>
      {before}
      <Text style={styles.editorialAccent}>{accentWord}</Text>
      {after}
    </Text>
  );
};

// ============================================================================
// Kicker / Section Label
// ============================================================================

export const Kicker: React.FC<{ children: React.ReactNode; tone?: 'red' | 'muted' | 'gold' }> = ({
  children,
  tone = 'red',
}) => (
  <Text
    style={[
      styles.kicker,
      tone === 'muted' && { color: Palette.textSecondary },
      tone === 'gold' && { color: Palette.gold },
    ]}
  >
    {children}
  </Text>
);

// ============================================================================
// Buttons (Touch-First 48px+ Min Height)
// ============================================================================

export const PrimaryButton: React.FC<{
  label: string;
  onPress: () => void;
  disabled?: boolean;
  icon?: React.ReactNode;
  style?: ViewStyle;
}> = ({ label, onPress, disabled, icon, style }) => (
  <Pressable
    onPress={onPress}
    disabled={disabled}
    accessibilityRole="button"
    style={({ pressed }) => [
      styles.primaryBtn,
      pressed && !disabled && styles.btnPressed,
      disabled && styles.btnDisabled,
      style,
    ]}
  >
    {icon}
    <Text style={styles.primaryBtnText}>{label}</Text>
  </Pressable>
);

export const SecondaryButton: React.FC<{
  label: string;
  onPress: () => void;
  disabled?: boolean;
  icon?: React.ReactNode;
  style?: ViewStyle;
}> = ({ label, onPress, disabled, icon, style }) => (
  <Pressable
    onPress={onPress}
    disabled={disabled}
    accessibilityRole="button"
    style={({ pressed }) => [
      styles.secondaryBtn,
      pressed && !disabled && styles.btnPressed,
      disabled && styles.btnDisabled,
      style,
    ]}
  >
    {icon}
    <Text style={styles.secondaryBtnText}>{label}</Text>
  </Pressable>
);

export const DestructiveButton: React.FC<{
  label: string;
  onPress: () => void;
  disabled?: boolean;
  icon?: React.ReactNode;
  style?: ViewStyle;
}> = ({ label, onPress, disabled, icon, style }) => (
  <Pressable
    onPress={onPress}
    disabled={disabled}
    accessibilityRole="button"
    style={({ pressed }) => [
      styles.destructiveBtn,
      pressed && !disabled && styles.btnPressed,
      disabled && styles.btnDisabled,
      style,
    ]}
  >
    {icon}
    <Text style={styles.destructiveBtnText}>{label}</Text>
  </Pressable>
);

// ============================================================================
// Chips & OptionChip
// ============================================================================

export const Chip: React.FC<{
  label: string;
  variant?: 'default' | 'accent' | 'gold' | 'subtle';
}> = ({ label, variant = 'default' }) => (
  <View
    style={[
      styles.chip,
      variant === 'accent' && styles.chipAccent,
      variant === 'gold' && styles.chipGold,
      variant === 'subtle' && styles.chipSubtle,
    ]}
  >
    <Text
      style={[
        styles.chipText,
        variant === 'accent' && { color: Palette.redText },
        variant === 'gold' && { color: Palette.champagne },
        variant === 'subtle' && { color: Palette.textSecondary },
      ]}
    >
      {label}
    </Text>
  </View>
);

export const OptionChip: React.FC<{
  title: string;
  subtitle?: string;
  selected: boolean;
  onPress: () => void;
  compact?: boolean;
}> = ({ title, subtitle, selected, onPress, compact }) => (
  <Pressable
    onPress={onPress}
    accessibilityRole="button"
    style={({ pressed }) => [
      styles.optionChip,
      compact && styles.optionChipCompact,
      selected && styles.optionChipSelected,
      selected && webGlassBackdrop,
      pressed && styles.btnPressed,
    ]}
  >
    <View style={{ flex: 1, gap: 2 }}>
      <Text style={[styles.optionChipTitle, selected && { color: Palette.paper }]}>{title}</Text>
      {subtitle ? (
        <Text style={[styles.optionChipSubtitle, selected && { color: Palette.blush }]}>
          {subtitle}
        </Text>
      ) : null}
    </View>
    {selected ? (
      <View style={styles.optionCheckCircle}>
        <Check size={14} color={Palette.paper} strokeWidth={2.5} />
      </View>
    ) : null}
  </Pressable>
);

// ============================================================================
// NumberCard (KPI Block with Tabular Numerals)
// ============================================================================

export const NumberCard: React.FC<{
  label: string;
  value: string;
  unit?: string;
  footnote?: string;
  accent?: boolean;
  style?: ViewStyle;
}> = ({ label, value, unit, footnote, accent, style }) => (
  <MatteCard style={[styles.numberCard, style as ViewStyle]}>
    <Text style={styles.numberCardLabel}>{label}</Text>
    <View style={styles.numberCardValueRow}>
      <Text
        style={[
          styles.numberCardValue,
          accent && { color: Palette.redText },
        ]}
      >
        {value}
      </Text>
      {unit ? <Text style={styles.numberCardUnit}>{unit}</Text> : null}
    </View>
    {footnote ? <Text style={styles.numberCardFootnote}>{footnote}</Text> : null}
  </MatteCard>
);

// ============================================================================
// CoachTipCard
// ============================================================================

export const CoachTipCard: React.FC<{
  text: string;
  label?: string;
}> = ({ text, label = 'CONSEJO DEL COACH' }) => (
  <View style={styles.coachTip}>
    <View style={styles.coachTipHeader}>
      <Sparkles size={14} color={Palette.gold} strokeWidth={2} />
      <Text style={styles.coachTipLabel}>{label}</Text>
    </View>
    <Text style={styles.coachTipBody}>{text}</Text>
  </View>
);

// ============================================================================
// ProgressSegments
// ============================================================================

export const ProgressSegments: React.FC<{
  total: number;
  current: number;
}> = ({ total, current }) => (
  <View style={styles.progressSegmentsRow}>
    {Array.from({ length: Math.max(1, total) }).map((_, i) => (
      <View
        key={i}
        style={[
          styles.progressSegment,
          i < current && styles.progressSegmentFilled,
          i === current - 1 && styles.progressSegmentCurrent,
        ]}
      />
    ))}
  </View>
);

// ============================================================================
// DayStrip (7-Day Interactive Selector)
// ============================================================================

export const DayStrip: React.FC<{
  days: DailyWorkout[];
  selectedDayId: string;
  onSelectDay: (dayId: string) => void;
}> = ({ days, selectedDayId, onSelectDay }) => (
  <View style={styles.dayStripRow}>
    {days.map((day) => {
      const isSelected = day.id === selectedDayId;
      const isDone = day.status === 'Hecho';
      const isRest = day.status === 'Descanso';
      const isToday = day.status === 'Hoy';

      return (
        <Pressable
          key={day.id}
          onPress={() => onSelectDay(day.id)}
          accessibilityRole="button"
          style={({ pressed }) => [
            styles.dayPill,
            isSelected && styles.dayPillSelected,
            isSelected && webGlassBackdrop,
            pressed && styles.btnPressed,
          ]}
        >
          <Text
            style={[
              styles.dayPillLetter,
              isSelected && { color: Palette.paper, fontWeight: '700' },
              !isSelected && isRest && { color: Palette.textTertiary },
            ]}
          >
            {day.dayOfWeekLetter}
          </Text>
          <View style={styles.dayDotSlot}>
            {isDone ? (
              <Check size={12} color={Palette.gold} strokeWidth={2.6} />
            ) : isToday ? (
              <View style={[styles.dayDot, { backgroundColor: Palette.red }]} />
            ) : !isRest ? (
              <View style={[styles.dayDot, { backgroundColor: Palette.borderStrong }]} />
            ) : (
              <View style={[styles.dayDot, { backgroundColor: 'transparent' }]} />
            )}
          </View>
        </Pressable>
      );
    })}
  </View>
);

// ============================================================================
// ExerciseRow (Matte Card Row — never glass)
// ============================================================================

export const ExerciseRow: React.FC<{
  exercise: Exercise;
  index: number;
  onPressGuide?: () => void;
}> = ({ exercise, index, onPressGuide }) => (
  <Pressable
    onPress={onPressGuide}
    disabled={!onPressGuide}
    style={({ pressed }) => [styles.exerciseRow, pressed && onPressGuide && styles.btnPressed]}
  >
    <View style={[styles.exerciseIndexBadge, exercise.isCompleted && styles.exerciseIndexBadgeDone]}>
      {exercise.isCompleted ? (
        <Check size={14} color={Palette.champagne} strokeWidth={2.5} />
      ) : (
        <Text style={styles.exerciseIndexText}>{index + 1}</Text>
      )}
    </View>
    <View style={{ flex: 1, gap: 3 }}>
      <Text style={styles.exerciseName}>{exercise.name}</Text>
      <Text style={styles.exerciseSummary}>{exercise.summary}</Text>
    </View>
    <View style={styles.exerciseRight}>
      <Text style={styles.exerciseTarget}>{exercise.targetValueText}</Text>
      {onPressGuide ? (
        <BookOpen size={15} color={Palette.textSecondary} strokeWidth={1.8} />
      ) : null}
    </View>
  </Pressable>
);

// ============================================================================
// SetRow (Interactive Set Row inside Active Session)
// ============================================================================

export const SetRow: React.FC<{
  set: WorkoutSet;
  isCurrent: boolean;
  isTimed: boolean;
  isBodyweight: boolean;
  onEdit: () => void;
}> = ({ set, isCurrent, isTimed, isBodyweight, onEdit }) => (
  <Pressable
    onPress={onEdit}
    accessibilityRole="button"
    style={({ pressed }) => [
      styles.setRow,
      isCurrent && styles.setRowCurrent,
      set.isCompleted && styles.setRowCompleted,
      pressed && styles.btnPressed,
    ]}
  >
    <View style={[styles.setBadge, set.isCompleted && styles.setBadgeDone, isCurrent && styles.setBadgeCurrent]}>
      {set.isCompleted ? (
        <Check size={13} color={Palette.champagne} strokeWidth={2.5} />
      ) : (
        <Text style={[styles.setBadgeText, isCurrent && { color: Palette.paper }]}>
          {set.setNumber}
        </Text>
      )}
    </View>

    <View style={styles.setMetrics}>
      <Text style={[styles.setMetricPrimary, set.isCompleted && { color: Palette.textSecondary }]}>
        {isBodyweight
          ? 'Peso corporal'
          : `${formatSpanishDecimal(set.actualKilos, set.actualKilos % 1 === 0 ? 0 : 1)} kg`}
      </Text>
      <Text style={styles.setMetricDot}>·</Text>
      <Text style={[styles.setMetricPrimary, set.isCompleted && { color: Palette.textSecondary }]}>
        {isTimed ? `${set.actualReps} s` : `${set.actualReps} reps`}
      </Text>
    </View>

    <View style={styles.setEditHint}>
      <Text style={styles.setEditHintText}>{isCurrent ? 'Editar' : set.isCompleted ? 'Hecha' : 'Pendiente'}</Text>
      <ChevronRight size={15} color={Palette.textTertiary} />
    </View>
  </Pressable>
);

// ============================================================================
// RangeSegmented (Weight Chart Time Range Selector)
// ============================================================================

export const RangeSegmented: React.FC<{
  ranges: WeightRange[];
  selected: WeightRange;
  onSelect: (r: WeightRange) => void;
}> = ({ ranges, selected, onSelect }) => (
  <View style={styles.rangeSegmentedWrap}>
    {ranges.map((r) => {
      const active = r === selected;
      return (
        <Pressable
          key={r}
          onPress={() => onSelect(r)}
          accessibilityRole="button"
          style={[styles.rangeSegmentBtn, active && styles.rangeSegmentBtnActive]}
        >
          <Text style={[styles.rangeSegmentText, active && styles.rangeSegmentTextActive]}>
            {r}
          </Text>
        </Pressable>
      );
    })}
  </View>
);

// ============================================================================
// RestTimerDisc (Floating Frosted Circular Timer)
// ============================================================================

export const RestTimerDisc: React.FC<{
  remainingSeconds: number;
  totalSeconds: number;
}> = ({ remainingSeconds, totalSeconds }) => {
  const safeTotal = Math.max(1, totalSeconds);
  const progress = Math.min(1, Math.max(0, remainingSeconds / safeTotal));
  const size = 236;
  const strokeWidth = 10;
  const radius = (size - strokeWidth) / 2;
  const circumference = 2 * Math.PI * radius;
  const strokeDashoffset = circumference * (1 - progress);

  const mins = Math.floor(remainingSeconds / 60);
  const secs = remainingSeconds % 60;
  const formatted = `${String(mins).padStart(2, '0')}:${String(secs).padStart(2, '0')}`;

  return (
    <View style={[styles.restDisc, webGlassBackdrop]}>
      {Platform.OS === 'web' ? (
        <svg width={size} height={size} style={{ transform: 'rotate(-90deg)' }}>
          <circle
            cx={size / 2}
            cy={size / 2}
            r={radius}
            stroke={Palette.borderStrong}
            strokeWidth={strokeWidth}
            fill="none"
          />
          <circle
            cx={size / 2}
            cy={size / 2}
            r={radius}
            stroke={Palette.red}
            strokeWidth={strokeWidth}
            strokeLinecap="round"
            fill="none"
            strokeDasharray={circumference}
            strokeDashoffset={strokeDashoffset}
            style={{ transition: 'stroke-dashoffset 0.35s ease' }}
          />
        </svg>
      ) : (
        <View style={styles.restDiscNativeRing} />
      )}
      <View style={styles.restDiscCenter}>
        <Text style={styles.restDiscKicker}>DESCANSO</Text>
        <Text style={styles.restDiscTime}>{formatted}</Text>
        <Text style={styles.restDiscSub}>Respira y recupera el pulso</Text>
      </View>
    </View>
  );
};

// ============================================================================
// WeightChart (Interactive Obsidian Carmine SVG Chart)
// ============================================================================

export const WeightChart: React.FC<{
  entries: WeightEntry[];
  targetWeight: number;
}> = ({ entries, targetWeight }) => {
  const [selectedIdx, setSelectedIdx] = useState<number | null>(null);

  if (entries.length === 0) {
    return (
      <View style={styles.chartEmpty}>
        <Text style={styles.chartEmptyText}>
          Registra tu primer peso para visualizar tu tendencia.
        </Text>
      </View>
    );
  }

  const width = 620;
  const height = 210;
  const padLeft = 44;
  const padRight = 18;
  const padTop = 20;
  const padBottom = 30;
  const plotW = width - padLeft - padRight;
  const plotH = height - padTop - padBottom;

  const weights = entries.map((e) => e.weightKg);
  const allValues = [...weights, targetWeight];
  const rawMin = Math.min(...allValues);
  const rawMax = Math.max(...allValues);
  const minVal = Math.floor((rawMin - 1.0) * 2) / 2;
  const maxVal = Math.ceil((rawMax + 1.0) * 2) / 2;
  const span = Math.max(1, maxVal - minVal);

  const getX = (idx: number) => {
    if (entries.length === 1) return padLeft + plotW / 2;
    return padLeft + (idx / (entries.length - 1)) * plotW;
  };
  const getY = (val: number) => padTop + plotH - ((val - minVal) / span) * plotH;

  const points = entries.map((e, i) => ({
    x: getX(i),
    y: getY(e.weightKg),
    entry: e,
  }));

  const linePath = points
    .map((p, i) => `${i === 0 ? 'M' : 'L'} ${p.x.toFixed(1)} ${p.y.toFixed(1)}`)
    .join(' ');

  const areaPath =
    points.length > 1
      ? `${linePath} L ${points[points.length - 1].x.toFixed(1)} ${(padTop + plotH).toFixed(1)} L ${points[0].x.toFixed(1)} ${(padTop + plotH).toFixed(1)} Z`
      : '';

  const goalY = getY(targetWeight);
  const activePoint =
    selectedIdx !== null && points[selectedIdx]
      ? points[selectedIdx]
      : points[points.length - 1];

  const formatShortDate = (iso: string) => {
    const d = new Date(iso);
    return d.toLocaleDateString('es-ES', { day: 'numeric', month: 'short' });
  };

  return (
    <View style={styles.chartContainer}>
      <View style={styles.chartHeaderInfo}>
        <Text style={styles.chartSelectedWeight}>
          {formatSpanishDecimal(activePoint.entry.weightKg)} kg
        </Text>
        <Text style={styles.chartSelectedDate}>
          {formatShortDate(activePoint.entry.date)}
          {activePoint.entry.note ? ` · ${activePoint.entry.note}` : ''}
        </Text>
      </View>

      {Platform.OS === 'web' ? (
        <svg
          viewBox={`0 0 ${width} ${height}`}
          style={{ width: '100%', height: 210, overflow: 'visible' }}
        >
          <defs>
            <linearGradient id="pesoAreaGrad" x1="0" y1="0" x2="0" y2="1">
              <stop offset="0%" stopColor={Palette.red} stopOpacity={0.32} />
              <stop offset="100%" stopColor={Palette.red} stopOpacity={0.0} />
            </linearGradient>
          </defs>

          {/* Horizontal Grid Lines */}
          {[0, 0.5, 1].map((t, i) => {
            const val = minVal + span * (1 - t);
            const y = padTop + plotH * t;
            return (
              <g key={i}>
                <line
                  x1={padLeft}
                  y1={y}
                  x2={width - padRight}
                  y2={y}
                  stroke={Palette.borderSubtle}
                  strokeWidth={1}
                />
                <text
                  x={padLeft - 8}
                  y={y + 4}
                  textAnchor="end"
                  fill={Palette.textTertiary}
                  fontSize="11"
                  fontFamily="sans-serif"
                >
                  {formatSpanishDecimal(val, 1)}
                </text>
              </g>
            );
          })}

          {/* Target Weight Line */}
          <line
            x1={padLeft}
            y1={goalY}
            x2={width - padRight}
            y2={goalY}
            stroke={Palette.gold}
            strokeDasharray="5 5"
            strokeWidth={1.3}
            opacity={0.75}
          />
          <text
            x={width - padRight}
            y={goalY - 6}
            textAnchor="end"
            fill={Palette.gold}
            fontSize="11"
            fontFamily="sans-serif"
          >
            Meta {formatSpanishDecimal(targetWeight)} kg
          </text>

          {/* Area & Line */}
          {areaPath ? <path d={areaPath} fill="url(#pesoAreaGrad)" /> : null}
          {points.length > 1 ? (
            <path
              d={linePath}
              fill="none"
              stroke={Palette.red}
              strokeWidth={2.6}
              strokeLinejoin="round"
              strokeLinecap="round"
            />
          ) : null}

          {/* Interactive Data Nodes */}
          {points.map((p, idx) => {
            const isSelected = activePoint.entry.id === p.entry.id;
            return (
              <g
                key={p.entry.id}
                onClick={() => setSelectedIdx(idx)}
                style={{ cursor: 'pointer' }}
              >
                <circle cx={p.x} cy={p.y} r={14} fill="transparent" />
                {isSelected ? (
                  <circle cx={p.x} cy={p.y} r={8} fill={Palette.red} opacity={0.25} />
                ) : null}
                <circle
                  cx={p.x}
                  cy={p.y}
                  r={isSelected ? 4.8 : 3.5}
                  fill={isSelected ? Palette.paper : Palette.red}
                  stroke={Palette.ink}
                  strokeWidth={1.8}
                />
                {(idx === 0 || idx === points.length - 1 || idx === Math.floor(points.length / 2)) && (
                  <text
                    x={p.x}
                    y={height - 6}
                    textAnchor="middle"
                    fill={Palette.textTertiary}
                    fontSize="11"
                    fontFamily="sans-serif"
                  >
                    {formatShortDate(p.entry.date)}
                  </text>
                )}
              </g>
            );
          })}
        </svg>
      ) : (
        <View style={styles.chartNativeFallback}>
          {entries.slice(-5).map((e) => (
            <View key={e.id} style={styles.chartNativeRow}>
              <Text style={styles.chartSelectedDate}>{formatShortDate(e.date)}</Text>
              <Text style={styles.chartSelectedWeight}>{formatSpanishDecimal(e.weightKg)} kg</Text>
            </View>
          ))}
        </View>
      )}
    </View>
  );
};

// ============================================================================
// Responsive Navigation Shell (Floating Glass Tab Bar on Mobile, Top Nav on Desktop)
// ============================================================================

const TAB_CONFIG: { id: TabItem; label: string; Icon: React.ComponentType<{ size?: number; color?: string; strokeWidth?: number }> }[] = [
  { id: 'hoy', label: 'Hoy', Icon: Flame },
  { id: 'plan', label: 'Plan', Icon: Calendar },
  { id: 'progreso', label: 'Progreso', Icon: TrendingUp },
  { id: 'perfil', label: 'Perfil', Icon: User },
];

export const DesktopTopNav: React.FC<{
  activeTab: TabItem;
  onSelectTab: (tab: TabItem) => void;
  userName: string;
}> = ({ activeTab, onSelectTab, userName }) => (
  <View style={[styles.desktopTopNav, webGlassBackdrop]}>
    <View style={styles.desktopTopNavInner}>
      <View style={styles.brandRow}>
        <View style={styles.brandMark}>
          <Flame size={16} color={Palette.paper} strokeWidth={2.2} />
        </View>
        <Text style={styles.brandTitle}>PesoCoach</Text>
      </View>

      <View style={styles.desktopTabGroup}>
        {TAB_CONFIG.map(({ id, label, Icon }) => {
          const active = activeTab === id;
          return (
            <Pressable
              key={id}
              onPress={() => onSelectTab(id)}
              accessibilityRole="tab"
              style={({ pressed }) => [
                styles.desktopTabBtn,
                active && styles.desktopTabBtnActive,
                pressed && styles.btnPressed,
              ]}
            >
              <Icon
                size={16}
                color={active ? Palette.paper : Palette.textSecondary}
                strokeWidth={active ? 2.2 : 1.8}
              />
              <Text style={[styles.desktopTabLabel, active && { color: Palette.paper }]}>
                {label}
              </Text>
            </Pressable>
          );
        })}
      </View>

      <View style={styles.desktopUserBadge}>
        <Text style={styles.desktopUserText}>{userName}</Text>
      </View>
    </View>
  </View>
);

export const FloatingTabBar: React.FC<{
  activeTab: TabItem;
  onSelectTab: (tab: TabItem) => void;
}> = ({ activeTab, onSelectTab }) => {
  const { width } = useWindowDimensions();
  if (width >= 900) return null;

  return (
    <View style={styles.floatingTabOuter} pointerEvents="box-none">
      <View style={[styles.floatingTabDock, webGlassBackdrop]}>
        {TAB_CONFIG.map(({ id, label, Icon }) => {
          const active = activeTab === id;
          return (
            <Pressable
              key={id}
              onPress={() => onSelectTab(id)}
              accessibilityRole="tab"
              style={({ pressed }) => [
                styles.floatingTabItem,
                active && styles.floatingTabItemActive,
                pressed && styles.btnPressed,
              ]}
            >
              <Icon
                size={20}
                color={active ? Palette.redHi : Palette.textSecondary}
                strokeWidth={active ? 2.2 : 1.75}
              />
              <Text style={[styles.floatingTabLabel, active && styles.floatingTabLabelActive]}>
                {label}
              </Text>
            </Pressable>
          );
        })}
      </View>
    </View>
  );
};

// ============================================================================
// Styles
// ============================================================================

const styles = StyleSheet.create({
  ambientRoot: {
    flex: 1,
    minHeight: Platform.OS === 'web' ? ('100vh' as unknown as number) : undefined,
    backgroundColor: Palette.ink,
  },
  glassCard: {
    backgroundColor: Palette.surfaceGlass,
    borderRadius: Radii.xl,
    borderWidth: 1,
    borderColor: Palette.glassBorder,
    padding: 22,
  },
  glassCardHighlighted: {
    borderColor: Palette.redBorderTint,
  },
  matteCard: {
    backgroundColor: Palette.matte,
    borderRadius: Radii.lg,
    borderWidth: 1,
    borderColor: Palette.borderSubtle,
    padding: 16,
  },
  editorialTitle: {
    color: Palette.paper,
    fontFamily: Fonts.serifRegular,
    letterSpacing: -0.3,
  },
  editorialAccent: {
    color: Palette.blush,
    fontFamily: Fonts.serifItalic,
    fontStyle: 'italic',
  },
  kicker: {
    color: Palette.redText,
    fontSize: 11,
    fontWeight: '700',
    letterSpacing: 1.4,
    textTransform: 'uppercase',
    fontFamily: Fonts.sans,
  },
  primaryBtn: {
    minHeight: 50,
    borderRadius: Radii.md,
    backgroundColor: Palette.red,
    paddingHorizontal: 20,
    paddingVertical: 13,
    flexDirection: 'row',
    alignItems: 'center',
    justifyContent: 'center',
    gap: 8,
  },
  primaryBtnText: {
    color: Palette.paper,
    fontSize: 15,
    fontWeight: '600',
    fontFamily: Fonts.sans,
  },
  secondaryBtn: {
    minHeight: 48,
    borderRadius: Radii.md,
    backgroundColor: Palette.surfaceElevated,
    borderWidth: 1,
    borderColor: Palette.borderStrong,
    paddingHorizontal: 18,
    paddingVertical: 12,
    flexDirection: 'row',
    alignItems: 'center',
    justifyContent: 'center',
    gap: 8,
  },
  secondaryBtnText: {
    color: Palette.paper,
    fontSize: 14,
    fontWeight: '600',
    fontFamily: Fonts.sans,
  },
  destructiveBtn: {
    minHeight: 48,
    borderRadius: Radii.md,
    backgroundColor: 'transparent',
    borderWidth: 1.2,
    borderColor: Palette.redBorderTint,
    paddingHorizontal: 18,
    paddingVertical: 12,
    flexDirection: 'row',
    alignItems: 'center',
    justifyContent: 'center',
    gap: 8,
  },
  destructiveBtnText: {
    color: Palette.redText,
    fontSize: 14,
    fontWeight: '600',
    fontFamily: Fonts.sans,
  },
  btnPressed: {
    opacity: 0.82,
    transform: [{ scale: 0.985 }],
  },
  btnDisabled: {
    opacity: 0.45,
  },
  chip: {
    paddingHorizontal: 10,
    paddingVertical: 5,
    borderRadius: Radii.sm,
    backgroundColor: Palette.surfaceElevated,
    borderWidth: 1,
    borderColor: Palette.borderSubtle,
    alignSelf: 'flex-start',
  },
  chipAccent: {
    backgroundColor: Palette.redTint,
    borderColor: Palette.redBorderTint,
  },
  chipGold: {
    backgroundColor: Palette.goldTint,
    borderColor: Palette.goldBorderTint,
  },
  chipSubtle: {
    backgroundColor: 'transparent',
    borderColor: Palette.borderSubtle,
  },
  chipText: {
    color: Palette.paper,
    fontSize: 12,
    fontWeight: '600',
    fontFamily: Fonts.sans,
  },
  optionChip: {
    minHeight: 58,
    borderRadius: Radii.lg,
    backgroundColor: Palette.matte,
    borderWidth: 1,
    borderColor: Palette.borderSubtle,
    paddingHorizontal: 16,
    paddingVertical: 14,
    flexDirection: 'row',
    alignItems: 'center',
    gap: 12,
  },
  optionChipCompact: {
    minHeight: 46,
    paddingVertical: 10,
    paddingHorizontal: 14,
  },
  optionChipSelected: {
    backgroundColor: Palette.surfaceGlass,
    borderColor: Palette.red,
  },
  optionChipTitle: {
    color: Palette.paper,
    fontSize: 15,
    fontWeight: '600',
    fontFamily: Fonts.sans,
  },
  optionChipSubtitle: {
    color: Palette.textSecondary,
    fontSize: 13,
    lineHeight: 18,
    fontFamily: Fonts.sans,
  },
  optionCheckCircle: {
    width: 24,
    height: 24,
    borderRadius: 12,
    backgroundColor: Palette.red,
    alignItems: 'center',
    justifyContent: 'center',
  },
  numberCard: {
    flex: 1,
    gap: 6,
  },
  numberCardLabel: {
    color: Palette.textSecondary,
    fontSize: 12,
    fontWeight: '500',
    fontFamily: Fonts.sans,
  },
  numberCardValueRow: {
    flexDirection: 'row',
    alignItems: 'baseline',
    gap: 4,
  },
  numberCardValue: {
    color: Palette.paper,
    fontSize: 26,
    fontWeight: '700',
    fontVariant: ['tabular-nums'],
    fontFamily: Fonts.sans,
  },
  numberCardUnit: {
    color: Palette.textSecondary,
    fontSize: 13,
    fontWeight: '500',
    fontFamily: Fonts.sans,
  },
  numberCardFootnote: {
    color: Palette.textTertiary,
    fontSize: 12,
    fontFamily: Fonts.sans,
  },
  coachTip: {
    backgroundColor: Palette.matte,
    borderRadius: Radii.md,
    borderWidth: 1,
    borderColor: Palette.goldBorderTint,
    padding: 14,
    gap: 6,
  },
  coachTipHeader: {
    flexDirection: 'row',
    alignItems: 'center',
    gap: 6,
  },
  coachTipLabel: {
    color: Palette.gold,
    fontSize: 11,
    fontWeight: '700',
    letterSpacing: 1.1,
    fontFamily: Fonts.sans,
  },
  coachTipBody: {
    color: Palette.paper,
    fontSize: 14,
    lineHeight: 20,
    fontFamily: Fonts.sans,
  },
  progressSegmentsRow: {
    flexDirection: 'row',
    gap: 6,
    width: '100%',
  },
  progressSegment: {
    flex: 1,
    height: 4,
    borderRadius: 2,
    backgroundColor: Palette.borderStrong,
  },
  progressSegmentFilled: {
    backgroundColor: Palette.red,
  },
  progressSegmentCurrent: {
    backgroundColor: Palette.redHi,
  },
  dayStripRow: {
    flexDirection: 'row',
    justifyContent: 'space-between',
    gap: 6,
  },
  dayPill: {
    flex: 1,
    minHeight: 54,
    borderRadius: Radii.md,
    backgroundColor: Palette.matte,
    borderWidth: 1,
    borderColor: Palette.borderSubtle,
    alignItems: 'center',
    justifyContent: 'center',
    gap: 6,
    paddingVertical: 8,
  },
  dayPillSelected: {
    backgroundColor: Palette.surfaceGlass,
    borderColor: Palette.red,
  },
  dayPillLetter: {
    color: Palette.textSecondary,
    fontSize: 13,
    fontWeight: '600',
    fontFamily: Fonts.sans,
  },
  dayDotSlot: {
    height: 12,
    alignItems: 'center',
    justifyContent: 'center',
  },
  dayDot: {
    width: 6,
    height: 6,
    borderRadius: 3,
  },
  exerciseRow: {
    minHeight: 62,
    backgroundColor: Palette.matte,
    borderRadius: Radii.md,
    borderWidth: 1,
    borderColor: Palette.borderSubtle,
    paddingHorizontal: 14,
    paddingVertical: 12,
    flexDirection: 'row',
    alignItems: 'center',
    gap: 12,
  },
  exerciseIndexBadge: {
    width: 30,
    height: 30,
    borderRadius: 10,
    backgroundColor: Palette.surfaceElevated,
    borderWidth: 1,
    borderColor: Palette.borderStrong,
    alignItems: 'center',
    justifyContent: 'center',
  },
  exerciseIndexBadgeDone: {
    backgroundColor: Palette.goldTint,
    borderColor: Palette.goldBorderTint,
  },
  exerciseIndexText: {
    color: Palette.textSecondary,
    fontSize: 13,
    fontWeight: '700',
    fontVariant: ['tabular-nums'],
  },
  exerciseName: {
    color: Palette.paper,
    fontSize: 15,
    fontWeight: '600',
    fontFamily: Fonts.sans,
  },
  exerciseSummary: {
    color: Palette.textSecondary,
    fontSize: 13,
    fontFamily: Fonts.sans,
  },
  exerciseRight: {
    flexDirection: 'row',
    alignItems: 'center',
    gap: 10,
  },
  exerciseTarget: {
    color: Palette.champagne,
    fontSize: 13,
    fontWeight: '600',
    fontVariant: ['tabular-nums'],
    fontFamily: Fonts.sans,
  },
  setRow: {
    minHeight: 56,
    borderRadius: Radii.md,
    backgroundColor: Palette.matte,
    borderWidth: 1,
    borderColor: Palette.borderSubtle,
    paddingHorizontal: 14,
    paddingVertical: 10,
    flexDirection: 'row',
    alignItems: 'center',
    gap: 12,
  },
  setRowCurrent: {
    borderColor: Palette.red,
    backgroundColor: Palette.surfaceElevated,
  },
  setRowCompleted: {
    opacity: 0.78,
  },
  setBadge: {
    width: 28,
    height: 28,
    borderRadius: 9,
    backgroundColor: Palette.surfaceElevated,
    alignItems: 'center',
    justifyContent: 'center',
  },
  setBadgeCurrent: {
    backgroundColor: Palette.red,
  },
  setBadgeDone: {
    backgroundColor: Palette.goldTint,
    borderWidth: 1,
    borderColor: Palette.goldBorderTint,
  },
  setBadgeText: {
    color: Palette.textSecondary,
    fontSize: 13,
    fontWeight: '700',
    fontVariant: ['tabular-nums'],
  },
  setMetrics: {
    flex: 1,
    flexDirection: 'row',
    alignItems: 'center',
    gap: 8,
  },
  setMetricPrimary: {
    color: Palette.paper,
    fontSize: 15,
    fontWeight: '600',
    fontVariant: ['tabular-nums'],
    fontFamily: Fonts.sans,
  },
  setMetricDot: {
    color: Palette.textTertiary,
    fontSize: 15,
  },
  setEditHint: {
    flexDirection: 'row',
    alignItems: 'center',
    gap: 4,
  },
  setEditHintText: {
    color: Palette.textTertiary,
    fontSize: 12,
    fontWeight: '500',
    fontFamily: Fonts.sans,
  },
  rangeSegmentedWrap: {
    flexDirection: 'row',
    backgroundColor: Palette.matte,
    borderRadius: Radii.md,
    borderWidth: 1,
    borderColor: Palette.borderSubtle,
    padding: 4,
    gap: 4,
  },
  rangeSegmentBtn: {
    flex: 1,
    minHeight: 38,
    borderRadius: Radii.sm,
    alignItems: 'center',
    justifyContent: 'center',
  },
  rangeSegmentBtnActive: {
    backgroundColor: Palette.surfaceElevated,
    borderWidth: 1,
    borderColor: Palette.borderStrong,
  },
  rangeSegmentText: {
    color: Palette.textSecondary,
    fontSize: 13,
    fontWeight: '600',
    fontFamily: Fonts.sans,
  },
  rangeSegmentTextActive: {
    color: Palette.paper,
  },
  restDisc: {
    width: 248,
    height: 248,
    borderRadius: 124,
    backgroundColor: Palette.surfaceGlass,
    borderWidth: 1,
    borderColor: Palette.glassBorder,
    alignItems: 'center',
    justifyContent: 'center',
    position: 'relative',
  },
  restDiscNativeRing: {
    width: 224,
    height: 224,
    borderRadius: 112,
    borderWidth: 8,
    borderColor: Palette.red,
  },
  restDiscCenter: {
    position: 'absolute',
    alignItems: 'center',
    justifyContent: 'center',
    gap: 4,
  },
  restDiscKicker: {
    color: Palette.redText,
    fontSize: 11,
    fontWeight: '700',
    letterSpacing: 1.5,
  },
  restDiscTime: {
    color: Palette.paper,
    fontSize: 52,
    fontWeight: '700',
    fontVariant: ['tabular-nums'],
    fontFamily: Fonts.sans,
  },
  restDiscSub: {
    color: Palette.textSecondary,
    fontSize: 12,
  },
  chartContainer: {
    gap: 10,
  },
  chartHeaderInfo: {
    flexDirection: 'row',
    alignItems: 'baseline',
    justifyContent: 'space-between',
    flexWrap: 'wrap',
    gap: 8,
  },
  chartSelectedWeight: {
    color: Palette.paper,
    fontSize: 22,
    fontWeight: '700',
    fontVariant: ['tabular-nums'],
    fontFamily: Fonts.sans,
  },
  chartSelectedDate: {
    color: Palette.textSecondary,
    fontSize: 13,
    fontFamily: Fonts.sans,
  },
  chartEmpty: {
    paddingVertical: 36,
    alignItems: 'center',
    justifyContent: 'center',
  },
  chartEmptyText: {
    color: Palette.textSecondary,
    fontSize: 14,
    textAlign: 'center',
  },
  chartNativeFallback: {
    gap: 8,
  },
  chartNativeRow: {
    flexDirection: 'row',
    justifyContent: 'space-between',
    paddingVertical: 6,
    borderBottomWidth: 1,
    borderBottomColor: Palette.borderSubtle,
  },
  desktopTopNav: {
    borderBottomWidth: 1,
    borderBottomColor: Palette.borderSubtle,
    backgroundColor: Palette.surfaceGlassStrong,
    paddingHorizontal: 28,
    paddingVertical: 12,
  },
  desktopTopNavInner: {
    width: '100%',
    maxWidth: 1160,
    alignSelf: 'center',
    flexDirection: 'row',
    alignItems: 'center',
    justifyContent: 'space-between',
    gap: 16,
  },
  brandRow: {
    flexDirection: 'row',
    alignItems: 'center',
    gap: 10,
  },
  brandMark: {
    width: 32,
    height: 32,
    borderRadius: 10,
    backgroundColor: Palette.burgundy,
    borderWidth: 1,
    borderColor: Palette.redBorderTint,
    alignItems: 'center',
    justifyContent: 'center',
  },
  brandTitle: {
    color: Palette.paper,
    fontSize: 22,
    fontFamily: Fonts.serifRegular,
  },
  desktopTabGroup: {
    flexDirection: 'row',
    alignItems: 'center',
    gap: 6,
    backgroundColor: Palette.matte,
    borderRadius: Radii.md,
    borderWidth: 1,
    borderColor: Palette.borderSubtle,
    padding: 4,
  },
  desktopTabBtn: {
    minHeight: 40,
    paddingHorizontal: 16,
    borderRadius: Radii.sm,
    flexDirection: 'row',
    alignItems: 'center',
    gap: 8,
  },
  desktopTabBtnActive: {
    backgroundColor: Palette.burgundy,
  },
  desktopTabLabel: {
    color: Palette.textSecondary,
    fontSize: 14,
    fontWeight: '600',
    fontFamily: Fonts.sans,
  },
  desktopUserBadge: {
    paddingHorizontal: 12,
    paddingVertical: 7,
    borderRadius: Radii.sm,
    backgroundColor: Palette.matte,
    borderWidth: 1,
    borderColor: Palette.borderSubtle,
  },
  desktopUserText: {
    color: Palette.champagne,
    fontSize: 13,
    fontWeight: '600',
  },
  floatingTabOuter: {
    position: Platform.OS === 'web' ? ('fixed' as unknown as 'absolute') : 'absolute',
    left: 16,
    right: 16,
    bottom: 16,
    alignItems: 'center',
    zIndex: 50,
  },
  floatingTabDock: {
    width: '100%',
    maxWidth: 440,
    flexDirection: 'row',
    alignItems: 'center',
    justifyContent: 'space-around',
    backgroundColor: Palette.surfaceGlassStrong,
    borderRadius: Radii.xxl,
    borderWidth: 1,
    borderColor: Palette.glassBorder,
    paddingVertical: 6,
    paddingHorizontal: 8,
  },
  floatingTabItem: {
    flex: 1,
    minHeight: 50,
    borderRadius: Radii.lg,
    alignItems: 'center',
    justifyContent: 'center',
    gap: 3,
  },
  floatingTabItemActive: {
    backgroundColor: Palette.redTint,
  },
  floatingTabLabel: {
    color: Palette.textSecondary,
    fontSize: 11,
    fontWeight: '600',
    fontFamily: Fonts.sans,
  },
  floatingTabLabelActive: {
    color: Palette.paper,
  },
});
