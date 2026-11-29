import React, { useMemo, useState } from 'react';
import {
  View,
  Text,
  ScrollView,
  TextInput,
  Modal,
  Pressable,
  StyleSheet,
  useWindowDimensions,
} from 'react-native';
import { Plus, X, Scale, Activity } from 'lucide-react';
import {
  ResponsiveContainer,
  LineChart,
  Line,
  XAxis,
  YAxis,
  CartesianGrid,
  Tooltip,
  ReferenceLine,
} from 'recharts';
import { Palette, Radii, Fonts } from '../theme/palette';
import { WeightEntry, WeightRange } from '../types/models';
import {
  EditorialTitle,
  GlassCard,
  Kicker,
  MatteCard,
  NumberCard,
  PrimaryButton,
  RangeSegmented,
  SecondaryButton,
} from '../components/RNDesignSystem';
import { formatSpanishDecimal } from '../engines/progressionEngine';

interface ProgressScreenProps {
  entries: WeightEntry[];
  targetWeight: number;
  onAddWeight: (weightKg: number, note?: string) => Promise<void>;
}

interface WeightChartPoint {
  id: string;
  dateLabel: string;
  fullDate: string;
  weightKg: number;
  trendKg: number;
  deltaKg: number | null;
  note?: string;
}

interface CustomTooltipProps {
  active?: boolean;
  payload?: Array<{
    payload?: WeightChartPoint;
  }>;
  showTrend: boolean;
}

const WeightChartTooltip: React.FC<CustomTooltipProps> = ({ active, payload, showTrend }) => {
  if (!active || !payload || payload.length === 0 || !payload[0]?.payload) {
    return null;
  }
  const point = payload[0].payload;

  return (
    <div
      style={{
        backgroundColor: Palette.surfaceGlassStrong,
        border: `1px solid ${Palette.borderStrong}`,
        borderRadius: Radii.md,
        padding: '10px 12px',
        minWidth: 164,
        boxShadow: '0 10px 28px rgba(0, 0, 0, 0.45)',
        backdropFilter: 'blur(14px)',
        fontFamily: Fonts.sans,
      }}
    >
      <div
        style={{
          color: Palette.textSecondary,
          fontSize: 11,
          fontWeight: 600,
          textTransform: 'capitalize',
          marginBottom: 4,
        }}
      >
        {point.fullDate}
      </div>

      <div
        style={{
          display: 'flex',
          alignItems: 'baseline',
          justifyContent: 'space-between',
          gap: 12,
        }}
      >
        <span
          style={{
            color: Palette.paper,
            fontSize: 18,
            fontWeight: 700,
            fontVariantNumeric: 'tabular-nums',
          }}
        >
          {formatSpanishDecimal(point.weightKg)} kg
        </span>

        {point.deltaKg !== null ? (
          <span
            style={{
              color: point.deltaKg <= 0 ? Palette.champagne : Palette.redText,
              fontSize: 12,
              fontWeight: 600,
              fontVariantNumeric: 'tabular-nums',
            }}
          >
            {point.deltaKg > 0 ? '+' : ''}
            {formatSpanishDecimal(point.deltaKg)} kg
          </span>
        ) : null}
      </div>

      {showTrend ? (
        <div
          style={{
            marginTop: 4,
            color: Palette.blush,
            fontSize: 11,
            fontWeight: 500,
            fontVariantNumeric: 'tabular-nums',
          }}
        >
          Tendencia: {formatSpanishDecimal(point.trendKg)} kg
        </div>
      ) : null}

      {point.note ? (
        <div
          style={{
            marginTop: 6,
            paddingTop: 6,
            borderTop: `1px solid ${Palette.borderSubtle}`,
            color: Palette.textSecondary,
            fontSize: 11,
            lineHeight: 1.35,
            maxWidth: 210,
          }}
        >
          {point.note}
        </div>
      ) : null}
    </div>
  );
};

const RANGES: WeightRange[] = ['1S', '1M', '3M', '6M', 'Todo'];

export const ProgressScreen: React.FC<ProgressScreenProps> = ({
  entries,
  targetWeight,
  onAddWeight,
}) => {
  const { width } = useWindowDimensions();
  const isDesktop = width >= 900;

  const [range, setRange] = useState<WeightRange>('1M');
  const [showTrend, setShowTrend] = useState(true);
  const [modalVisible, setModalVisible] = useState(false);
  const [weightInput, setWeightInput] = useState('');
  const [noteInput, setNoteInput] = useState('');
  const [saving, setSaving] = useState(false);
  const [errorMsg, setErrorMsg] = useState<string | null>(null);

  const sortedEntries = useMemo(
    () => [...entries].sort((a, b) => new Date(a.date).getTime() - new Date(b.date).getTime()),
    [entries]
  );

  const filteredEntries = useMemo(() => {
    if (range === 'Todo') return sortedEntries;
    const daysMap: Record<Exclude<WeightRange, 'Todo'>, number> = {
      '1S': 7,
      '1M': 30,
      '3M': 90,
      '6M': 180,
    };
    const cutoff = Date.now() - daysMap[range] * 24 * 60 * 60 * 1000;
    const filtered = sortedEntries.filter((e) => new Date(e.date).getTime() >= cutoff);
    return filtered.length > 0 ? filtered : sortedEntries.slice(-2);
  }, [sortedEntries, range]);

  const chartData = useMemo<WeightChartPoint[]>(() => {
    return filteredEntries.map((entry, idx, arr) => {
      const dateObj = new Date(entry.date);
      const dateLabel = dateObj.toLocaleDateString('es-ES', {
        day: 'numeric',
        month: 'short',
      });
      const fullDate = dateObj.toLocaleDateString('es-ES', {
        weekday: 'short',
        day: 'numeric',
        month: 'short',
      });

      // 3-point trailing moving average to reveal true weight trend
      const windowStart = Math.max(0, idx - 2);
      const windowSlice = arr.slice(windowStart, idx + 1);
      const avg =
        windowSlice.reduce((acc, item) => acc + item.weightKg, 0) / windowSlice.length;

      const prev = idx > 0 ? arr[idx - 1] : null;
      const deltaKg = prev ? Number((entry.weightKg - prev.weightKg).toFixed(1)) : null;

      return {
        id: entry.id,
        dateLabel,
        fullDate,
        weightKg: Number(entry.weightKg.toFixed(1)),
        trendKg: Number(avg.toFixed(1)),
        deltaKg,
        note: entry.note,
      };
    });
  }, [filteredEntries]);

  const yDomain = useMemo<[number, number]>(() => {
    if (chartData.length === 0) {
      return [Math.max(20, targetWeight - 3), targetWeight + 3];
    }
    const allValues = [...chartData.map((d) => d.weightKg), targetWeight];
    const minVal = Math.min(...allValues);
    const maxVal = Math.max(...allValues);
    const paddedMin = Math.floor((minVal - 0.8) * 2) / 2;
    const paddedMax = Math.ceil((maxVal + 0.8) * 2) / 2;
    if (paddedMax - paddedMin < 2) {
      return [paddedMin - 1, paddedMax + 1];
    }
    return [paddedMin, paddedMax];
  }, [chartData, targetWeight]);

  const weeklyRate = useMemo<number | null>(() => {
    if (filteredEntries.length < 2) return null;
    const first = filteredEntries[0];
    const last = filteredEntries[filteredEntries.length - 1];
    const elapsedDays =
      (new Date(last.date).getTime() - new Date(first.date).getTime()) / (24 * 60 * 60 * 1000);
    if (elapsedDays < 2) return null;
    return Number((((last.weightKg - first.weightKg) / elapsedDays) * 7).toFixed(2));
  }, [filteredEntries]);

  const latestWeight = sortedEntries[sortedEntries.length - 1]?.weightKg ?? targetWeight;
  const firstInPeriod = filteredEntries[0]?.weightKg ?? latestWeight;
  const periodDelta = latestWeight - firstInPeriod;
  const distanceToTarget = latestWeight - targetWeight;
  const canShowTrend = chartData.length >= 3;

  const openModal = () => {
    setWeightInput(formatSpanishDecimal(latestWeight, 1));
    setNoteInput('');
    setErrorMsg(null);
    setModalVisible(true);
  };

  const handleSaveWeight = async () => {
    const parsed = parseFloat(weightInput.replace(',', '.'));
    if (!Number.isFinite(parsed) || parsed < 20 || parsed > 400) {
      setErrorMsg('Introduce un peso válido entre 20 y 400 kg.');
      return;
    }
    setSaving(true);
    setErrorMsg(null);
    try {
      await onAddWeight(Number(parsed.toFixed(1)), noteInput.trim() || undefined);
      setModalVisible(false);
    } catch (err) {
      setErrorMsg(err instanceof Error ? err.message : 'No se pudo guardar el peso.');
    } finally {
      setSaving(false);
    }
  };

  return (
    <>
      <ScrollView contentContainerStyle={[styles.scrollContent, isDesktop && styles.scrollDesktop]}>
        <View style={styles.pageInner}>
          <View style={styles.headerRow}>
            <View style={{ gap: 6, flex: 1 }}>
              <Kicker>EVOLUCIÓN CORPORAL</Kicker>
              <EditorialTitle text="Tu progreso" accentWord="progreso" size={isDesktop ? 42 : 36} />
            </View>
            <PrimaryButton
              label="Registrar peso"
              onPress={openModal}
              icon={<Plus size={17} color={Palette.paper} />}
              style={{ minHeight: 46 }}
            />
          </View>

          {/* Main Grid */}
          <View style={[styles.gridWrap, isDesktop && styles.gridDesktop]}>
            <View style={[styles.leftCol, isDesktop && { flex: 1.3 }]}>
              {/* Hero Recharts Line Chart Card */}
              <GlassCard style={styles.chartCard}>
                <View style={styles.chartToolbar}>
                  <View style={{ flex: 1, minWidth: 200 }}>
                    <RangeSegmented ranges={RANGES} selected={range} onSelect={setRange} />
                  </View>
                  {canShowTrend ? (
                    <Pressable
                      onPress={() => setShowTrend((prev) => !prev)}
                      accessibilityRole="button"
                      style={[
                        styles.trendToggleBtn,
                        showTrend && styles.trendToggleBtnActive,
                      ]}
                    >
                      <Activity
                        size={14}
                        color={showTrend ? Palette.champagne : Palette.textSecondary}
                      />
                      <Text
                        style={[
                          styles.trendToggleText,
                          showTrend && styles.trendToggleTextActive,
                        ]}
                      >
                        Tendencia
                      </Text>
                    </Pressable>
                  ) : null}
                </View>

                {/* Clean unboxed chart legend & weekly trend velocity */}
                <View style={styles.legendRow}>
                  <View style={styles.legendItems}>
                    <View style={styles.legendItem}>
                      <View style={[styles.legendLine, { backgroundColor: Palette.red }]} />
                      <Text style={styles.legendLabel}>Peso (kg)</Text>
                    </View>
                    {canShowTrend && showTrend ? (
                      <View style={styles.legendItem}>
                        <View style={styles.legendLineDashed} />
                        <Text style={styles.legendLabel}>Tendencia</Text>
                      </View>
                    ) : null}
                    <View style={styles.legendItem}>
                      <View style={styles.legendLineTarget} />
                      <Text style={styles.legendLabel}>
                        Objetivo {formatSpanishDecimal(targetWeight)} kg
                      </Text>
                    </View>
                  </View>

                  {weeklyRate !== null ? (
                    <Text
                      style={[
                        styles.rateLabel,
                        weeklyRate <= 0 && { color: Palette.champagne },
                      ]}
                    >
                      {weeklyRate > 0 ? '+' : ''}
                      {formatSpanishDecimal(weeklyRate, 1)} kg/sem
                    </Text>
                  ) : null}
                </View>

                {chartData.length === 0 ? (
                  <View style={styles.chartEmpty}>
                    <Text style={styles.chartEmptyText}>
                      Registra tu primer peso para visualizar tu tendencia.
                    </Text>
                  </View>
                ) : (
                  <View style={styles.rechartsContainer}>
                    <ResponsiveContainer width="100%" height={256}>
                      <LineChart
                        data={chartData}
                        margin={{ top: 14, right: 12, left: -6, bottom: 4 }}
                      >
                        <CartesianGrid
                          stroke={Palette.borderStrong}
                          strokeDasharray="3 4"
                          vertical={false}
                          strokeOpacity={0.55}
                        />
                        <XAxis
                          dataKey="dateLabel"
                          stroke={Palette.textTertiary}
                          tick={{ fill: Palette.textSecondary, fontSize: 11 }}
                          tickLine={false}
                          axisLine={{ stroke: Palette.borderStrong }}
                          minTickGap={24}
                          dy={6}
                        />
                        <YAxis
                          domain={yDomain}
                          width={52}
                          stroke={Palette.textTertiary}
                          tick={{ fill: Palette.textSecondary, fontSize: 11 }}
                          tickLine={false}
                          axisLine={false}
                          tickFormatter={(val: number) => `${formatSpanishDecimal(val, 1)}`}
                        />
                        <Tooltip
                          content={<WeightChartTooltip showTrend={canShowTrend && showTrend} />}
                          cursor={{
                            stroke: Palette.borderStrong,
                            strokeWidth: 1,
                            strokeDasharray: '3 3',
                          }}
                        />
                        <ReferenceLine
                          y={targetWeight}
                          stroke={Palette.gold}
                          strokeDasharray="4 4"
                          strokeWidth={1.5}
                        />
                        {canShowTrend && showTrend ? (
                          <Line
                            type="monotone"
                            dataKey="trendKg"
                            name="Tendencia"
                            stroke={Palette.blush}
                            strokeWidth={1.75}
                            strokeDasharray="5 4"
                            dot={false}
                            activeDot={{
                              r: 4,
                              fill: Palette.blush,
                              stroke: Palette.ink,
                              strokeWidth: 1.5,
                            }}
                            isAnimationActive
                            animationDuration={450}
                          />
                        ) : null}
                        <Line
                          type="monotone"
                          dataKey="weightKg"
                          name="Peso (kg)"
                          stroke={Palette.red}
                          strokeWidth={2.75}
                          dot={{
                            r: 4,
                            fill: Palette.matte,
                            stroke: Palette.red,
                            strokeWidth: 2,
                          }}
                          activeDot={{
                            r: 6,
                            fill: Palette.redHi,
                            stroke: Palette.paper,
                            strokeWidth: 2,
                          }}
                          isAnimationActive
                          animationDuration={400}
                        />
                      </LineChart>
                    </ResponsiveContainer>
                  </View>
                )}
              </GlassCard>

              {/* KPI Strip */}
              <View style={styles.kpiRow}>
                <NumberCard
                  label="Peso actual"
                  value={formatSpanishDecimal(latestWeight)}
                  unit="kg"
                  footnote="Última medición"
                />
                <NumberCard
                  label={`Variación (${range})`}
                  value={`${periodDelta > 0 ? '+' : ''}${formatSpanishDecimal(periodDelta)}`}
                  unit="kg"
                  accent={periodDelta <= 0}
                  footnote={periodDelta <= 0 ? 'Tendencia descendente' : 'Incremento registrado'}
                />
                <NumberCard
                  label="Objetivo"
                  value={formatSpanishDecimal(targetWeight)}
                  unit="kg"
                  footnote={
                    distanceToTarget > 0
                      ? `Faltan ${formatSpanishDecimal(distanceToTarget)} kg`
                      : 'Objetivo cumplido'
                  }
                />
              </View>
            </View>

            {/* Right Column: Recent History */}
            <View style={[styles.rightCol, isDesktop && { flex: 0.9 }]}>
              <View style={styles.historyHeader}>
                <Text style={styles.sectionTitle}>Historial reciente</Text>
                <Text style={styles.sectionSub}>{sortedEntries.length} registros</Text>
              </View>

              <View style={styles.historyList}>
                {[...sortedEntries].reverse().map((entry, idx, arr) => {
                  const prev = arr[idx + 1];
                  const delta = prev ? entry.weightKg - prev.weightKg : 0;
                  const formattedDate = new Date(entry.date).toLocaleDateString('es-ES', {
                    weekday: 'short',
                    day: 'numeric',
                    month: 'short',
                  });

                  return (
                    <MatteCard key={entry.id} style={styles.historyRow}>
                      <View style={styles.historyIconBox}>
                        <Scale size={16} color={Palette.redText} />
                      </View>
                      <View style={{ flex: 1, gap: 2 }}>
                        <Text style={styles.historyDate}>{formattedDate}</Text>
                        {entry.note ? (
                          <Text style={styles.historyNote}>{entry.note}</Text>
                        ) : (
                          <Text style={styles.historyNoteMuted}>Medición diaria</Text>
                        )}
                      </View>
                      <View style={styles.historyRight}>
                        <Text style={styles.historyWeight}>
                          {formatSpanishDecimal(entry.weightKg)} kg
                        </Text>
                        {prev ? (
                          <Text
                            style={[
                              styles.historyDelta,
                              delta <= 0 && { color: Palette.champagne },
                            ]}
                          >
                            {delta > 0 ? '+' : ''}
                            {formatSpanishDecimal(delta)} kg
                          </Text>
                        ) : null}
                      </View>
                    </MatteCard>
                  );
                })}
              </View>
            </View>
          </View>
        </View>
      </ScrollView>

      {/* Register Weight Modal Sheet */}
      <Modal
        visible={modalVisible}
        transparent
        animationType="fade"
        onRequestClose={() => setModalVisible(false)}
      >
        <View style={styles.modalOverlay}>
          <View style={styles.modalSheet}>
            <View style={styles.sheetHandle} />
            <View style={styles.modalHeader}>
              <View style={{ gap: 2 }}>
                <Kicker>NUEVA MEDICIÓN</Kicker>
                <EditorialTitle text="Registrar peso" accentWord="peso" size={30} />
              </View>
              <Pressable
                onPress={() => setModalVisible(false)}
                style={styles.closeIconBtn}
              >
                <X size={18} color={Palette.textSecondary} />
              </Pressable>
            </View>

            {errorMsg ? <Text style={styles.modalError}>{errorMsg}</Text> : null}

            <View style={styles.inputGroup}>
              <Text style={styles.inputLabel}>Peso corporal (kg)</Text>
              <View style={styles.bigInputWrap}>
                <TextInput
                  value={weightInput}
                  onChangeText={setWeightInput}
                  keyboardType="decimal-pad"
                  placeholder="78,4"
                  placeholderTextColor={Palette.textTertiary}
                  style={styles.bigWeightInput}
                  autoFocus
                />
                <Text style={styles.bigInputUnit}>kg</Text>
              </View>
            </View>

            <View style={styles.inputGroup}>
              <Text style={styles.inputLabel}>Nota opcional</Text>
              <TextInput
                value={noteInput}
                onChangeText={setNoteInput}
                placeholder="Ej. En ayunas tras entrenamiento"
                placeholderTextColor={Palette.textTertiary}
                style={styles.noteInput}
                maxLength={200}
              />
            </View>

            <View style={styles.modalActions}>
              <SecondaryButton
                label="Cancelar"
                onPress={() => setModalVisible(false)}
                style={{ flex: 1 }}
              />
              <PrimaryButton
                label={saving ? 'Guardando...' : 'Guardar peso'}
                onPress={handleSaveWeight}
                disabled={saving}
                style={{ flex: 1.4 }}
              />
            </View>
          </View>
        </View>
      </Modal>
    </>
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
  headerRow: {
    flexDirection: 'row',
    alignItems: 'flex-end',
    justifyContent: 'space-between',
    flexWrap: 'wrap',
    gap: 12,
  },
  gridWrap: {
    gap: 20,
  },
  gridDesktop: {
    flexDirection: 'row',
    alignItems: 'flex-start',
    gap: 22,
  },
  leftCol: {
    gap: 16,
  },
  rightCol: {
    gap: 12,
  },
  chartCard: {
    gap: 14,
  },
  chartToolbar: {
    flexDirection: 'row',
    alignItems: 'center',
    justifyContent: 'space-between',
    flexWrap: 'wrap',
    gap: 10,
  },
  trendToggleBtn: {
    flexDirection: 'row',
    alignItems: 'center',
    gap: 6,
    minHeight: 40,
    paddingHorizontal: 12,
    borderRadius: Radii.md,
    backgroundColor: Palette.surfaceElevated,
    borderWidth: 1,
    borderColor: Palette.borderSubtle,
  },
  trendToggleBtnActive: {
    backgroundColor: Palette.goldTint,
    borderColor: Palette.goldBorderTint,
  },
  trendToggleText: {
    color: Palette.textSecondary,
    fontSize: 12,
    fontWeight: '600',
    fontFamily: Fonts.sans,
  },
  trendToggleTextActive: {
    color: Palette.champagne,
  },
  legendRow: {
    flexDirection: 'row',
    alignItems: 'center',
    justifyContent: 'space-between',
    flexWrap: 'wrap',
    gap: 10,
  },
  legendItems: {
    flexDirection: 'row',
    alignItems: 'center',
    flexWrap: 'wrap',
    gap: 14,
  },
  legendItem: {
    flexDirection: 'row',
    alignItems: 'center',
    gap: 6,
  },
  legendLine: {
    width: 14,
    height: 2.5,
    borderRadius: 2,
  },
  legendLineDashed: {
    width: 14,
    height: 0,
    borderTopWidth: 2,
    borderStyle: 'dashed',
    borderColor: Palette.blush,
  },
  legendLineTarget: {
    width: 14,
    height: 0,
    borderTopWidth: 1.5,
    borderStyle: 'dashed',
    borderColor: Palette.gold,
  },
  legendLabel: {
    color: Palette.textSecondary,
    fontSize: 12,
    fontWeight: '500',
    fontFamily: Fonts.sans,
    fontVariant: ['tabular-nums'],
  },
  rateLabel: {
    color: Palette.redText,
    fontSize: 12,
    fontWeight: '600',
    fontFamily: Fonts.sans,
    fontVariant: ['tabular-nums'],
  },
  rechartsContainer: {
    width: '100%',
    height: 256,
    minWidth: 0,
  },
  chartEmpty: {
    minHeight: 200,
    alignItems: 'center',
    justifyContent: 'center',
    paddingHorizontal: 16,
  },
  chartEmptyText: {
    color: Palette.textSecondary,
    fontSize: 13,
    textAlign: 'center',
    fontFamily: Fonts.sans,
  },
  kpiRow: {
    flexDirection: 'row',
    flexWrap: 'wrap',
    gap: 12,
  },
  historyHeader: {
    flexDirection: 'row',
    justifyContent: 'space-between',
    alignItems: 'baseline',
  },
  sectionTitle: {
    color: Palette.paper,
    fontSize: 16,
    fontWeight: '700',
    fontFamily: Fonts.sans,
  },
  sectionSub: {
    color: Palette.textTertiary,
    fontSize: 12,
    fontVariant: ['tabular-nums'],
  },
  historyList: {
    gap: 8,
  },
  historyRow: {
    flexDirection: 'row',
    alignItems: 'center',
    gap: 12,
    paddingVertical: 13,
    paddingHorizontal: 14,
  },
  historyIconBox: {
    width: 34,
    height: 34,
    borderRadius: 10,
    backgroundColor: Palette.redTint,
    borderWidth: 1,
    borderColor: Palette.redBorderTint,
    alignItems: 'center',
    justifyContent: 'center',
  },
  historyDate: {
    color: Palette.paper,
    fontSize: 14,
    fontWeight: '600',
    textTransform: 'capitalize',
  },
  historyNote: {
    color: Palette.textSecondary,
    fontSize: 12,
  },
  historyNoteMuted: {
    color: Palette.textTertiary,
    fontSize: 12,
  },
  historyRight: {
    alignItems: 'flex-end',
    gap: 2,
  },
  historyWeight: {
    color: Palette.paper,
    fontSize: 15,
    fontWeight: '700',
    fontVariant: ['tabular-nums'],
  },
  historyDelta: {
    color: Palette.redText,
    fontSize: 12,
    fontWeight: '600',
    fontVariant: ['tabular-nums'],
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
  },
  closeIconBtn: {
    width: 44,
    height: 44,
    borderRadius: Radii.md,
    backgroundColor: Palette.surfaceElevated,
    alignItems: 'center',
    justifyContent: 'center',
  },
  modalError: {
    color: Palette.redText,
    fontSize: 13,
  },
  inputGroup: {
    gap: 6,
  },
  inputLabel: {
    color: Palette.textSecondary,
    fontSize: 12,
    fontWeight: '600',
  },
  bigInputWrap: {
    flexDirection: 'row',
    alignItems: 'baseline',
    gap: 10,
    backgroundColor: Palette.surfaceElevated,
    borderRadius: Radii.lg,
    borderWidth: 1,
    borderColor: Palette.borderStrong,
    paddingHorizontal: 16,
    paddingVertical: 10,
  },
  bigWeightInput: {
    flex: 1,
    color: Palette.paper,
    fontSize: 34,
    fontWeight: '700',
    fontVariant: ['tabular-nums'],
  },
  bigInputUnit: {
    color: Palette.textSecondary,
    fontSize: 18,
    fontWeight: '600',
  },
  noteInput: {
    minHeight: 46,
    backgroundColor: Palette.surfaceElevated,
    borderRadius: Radii.md,
    borderWidth: 1,
    borderColor: Palette.borderStrong,
    paddingHorizontal: 14,
    color: Palette.paper,
    fontSize: 14,
  },
  modalActions: {
    flexDirection: 'row',
    gap: 10,
    marginTop: 4,
  },
});
