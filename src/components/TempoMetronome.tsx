import React, { useEffect, useRef, useState } from 'react';
import { View, Text, Pressable, StyleSheet, Platform } from 'react-native';
import { Play, Square, Volume2, VolumeX } from 'lucide-react';
import { Palette, Radii, Fonts } from '../theme/palette';

interface TempoMetronomeProps {
  eccentricSeconds: number;
  isometricSeconds: number;
  concentricSeconds: number;
  isSilentMode: boolean;
}

type PhaseName = 'Baja controlado' | 'Pausa isométrica' | 'Sube con control';

export const TempoMetronome: React.FC<TempoMetronomeProps> = ({
  eccentricSeconds,
  isometricSeconds,
  concentricSeconds,
  isSilentMode,
}) => {
  const [running, setRunning] = useState(false);
  const [tickInCycle, setTickInCycle] = useState(0);
  const audioCtxRef = useRef<AudioContext | null>(null);

  const totalCycle = Math.max(1, eccentricSeconds + isometricSeconds + concentricSeconds);

  const playClick = (highPitch: boolean) => {
    if (isSilentMode || Platform.OS !== 'web') return;
    try {
      const AudioCtx = window.AudioContext || (window as unknown as { webkitAudioContext?: typeof AudioContext }).webkitAudioContext;
      if (!AudioCtx) return;
      if (!audioCtxRef.current) {
        audioCtxRef.current = new AudioCtx();
      }
      const ctx = audioCtxRef.current;
      const osc = ctx.createOscillator();
      const gain = ctx.createGain();
      osc.type = 'sine';
      osc.frequency.value = highPitch ? 660 : 420;
      gain.gain.setValueAtTime(0.08, ctx.currentTime);
      gain.gain.exponentialRampToValueAtTime(0.001, ctx.currentTime + 0.08);
      osc.connect(gain);
      gain.connect(ctx.destination);
      osc.start();
      osc.stop(ctx.currentTime + 0.09);
    } catch {
      // AudioContext blocked or unsupported
    }
  };

  useEffect(() => {
    if (!running) {
      setTickInCycle(0);
      return;
    }
    playClick(true);
    const interval = setInterval(() => {
      setTickInCycle((prev) => {
        const next = (prev + 1) % totalCycle;
        const isPhaseBoundary =
          next === 0 ||
          next === eccentricSeconds ||
          next === eccentricSeconds + isometricSeconds;
        playClick(isPhaseBoundary);
        return next;
      });
    }, 1000);
    return () => clearInterval(interval);
  }, [running, totalCycle, eccentricSeconds, isometricSeconds, isSilentMode]);

  let phaseLabel: PhaseName = 'Baja controlado';
  let phaseSecond = tickInCycle + 1;

  if (tickInCycle >= eccentricSeconds && tickInCycle < eccentricSeconds + isometricSeconds) {
    phaseLabel = 'Pausa isométrica';
    phaseSecond = tickInCycle - eccentricSeconds + 1;
  } else if (tickInCycle >= eccentricSeconds + isometricSeconds) {
    phaseLabel = 'Sube con control';
    phaseSecond = tickInCycle - eccentricSeconds - isometricSeconds + 1;
  }

  return (
    <View style={styles.container}>
      <View style={styles.header}>
        <View>
          <Text style={styles.kicker}>METRÓNOMO DE TEMPO</Text>
          <Text style={styles.tempoRatio}>
            {eccentricSeconds}-{isometricSeconds}-{concentricSeconds} s
          </Text>
        </View>
        <View style={styles.soundBadge}>
          {isSilentMode ? (
            <VolumeX size={14} color={Palette.textSecondary} />
          ) : (
            <Volume2 size={14} color={Palette.gold} />
          )}
          <Text style={styles.soundBadgeText}>
            {isSilentMode ? 'Silencioso' : 'Con pulso'}
          </Text>
        </View>
      </View>

      <View style={styles.phaseRow}>
        <Text style={styles.phaseText}>
          {running ? `${phaseLabel} · ${phaseSecond} s` : 'Pulsa iniciar para guiar la cadencia'}
        </Text>
        <Pressable
          onPress={() => setRunning((r) => !r)}
          accessibilityRole="button"
          style={({ pressed }) => [
            styles.toggleBtn,
            running && styles.toggleBtnActive,
            pressed && { opacity: 0.85 },
          ]}
        >
          {running ? (
            <Square size={14} color={Palette.paper} fill={Palette.paper} />
          ) : (
            <Play size={14} color={Palette.paper} fill={Palette.paper} />
          )}
          <Text style={styles.toggleBtnText}>{running ? 'Detener' : 'Iniciar'}</Text>
        </Pressable>
      </View>
    </View>
  );
};

const styles = StyleSheet.create({
  container: {
    backgroundColor: Palette.surfaceElevated,
    borderRadius: Radii.md,
    borderWidth: 1,
    borderColor: Palette.borderStrong,
    padding: 14,
    gap: 12,
  },
  header: {
    flexDirection: 'row',
    alignItems: 'center',
    justifyContent: 'space-between',
  },
  kicker: {
    color: Palette.redText,
    fontSize: 10,
    fontWeight: '700',
    letterSpacing: 1.3,
  },
  tempoRatio: {
    color: Palette.paper,
    fontSize: 17,
    fontWeight: '700',
    fontVariant: ['tabular-nums'],
    fontFamily: Fonts.sans,
  },
  soundBadge: {
    flexDirection: 'row',
    alignItems: 'center',
    gap: 6,
    paddingHorizontal: 10,
    paddingVertical: 5,
    borderRadius: Radii.sm,
    backgroundColor: Palette.matte,
    borderWidth: 1,
    borderColor: Palette.borderSubtle,
  },
  soundBadgeText: {
    color: Palette.textSecondary,
    fontSize: 12,
    fontWeight: '500',
  },
  phaseRow: {
    flexDirection: 'row',
    alignItems: 'center',
    justifyContent: 'space-between',
    gap: 10,
  },
  phaseText: {
    flex: 1,
    color: Palette.champagne,
    fontSize: 13,
    fontWeight: '500',
    fontVariant: ['tabular-nums'],
  },
  toggleBtn: {
    minHeight: 44,
    paddingHorizontal: 16,
    borderRadius: Radii.sm,
    backgroundColor: Palette.burgundy,
    flexDirection: 'row',
    alignItems: 'center',
    gap: 6,
  },
  toggleBtnActive: {
    backgroundColor: Palette.red,
  },
  toggleBtnText: {
    color: Palette.paper,
    fontSize: 13,
    fontWeight: '600',
  },
});
