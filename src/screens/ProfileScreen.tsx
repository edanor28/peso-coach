import React, { useState } from 'react';
import {
  View,
  Text,
  ScrollView,
  TextInput,
  Modal,
  Pressable,
  StyleSheet,
  Platform,
  useWindowDimensions,
} from 'react-native';
import {
  Download,
  LogOut,
  Trash2,
  AlertTriangle,
  Sliders,
  Shield,
  VolumeX,
  Check,
  X,
  Bell,
  Clock,
  Send,
} from 'lucide-react';
import { Palette, Radii, Fonts } from '../theme/palette';
import {
  ExperienceLevel,
  FitnessGoal,
  NotificationSettings,
  TrainingEnvironment,
  UserProfile,
  WeightEntry,
  WorkoutPlan,
  WorkoutSessionRecord,
} from '../types/models';
import {
  Chip,
  DestructiveButton,
  EditorialTitle,
  GlassCard,
  Kicker,
  MatteCard,
  OptionChip,
  PrimaryButton,
  SecondaryButton,
} from '../components/RNDesignSystem';
import { Achievements } from '../components/Achievements';
import { formatSpanishDecimal } from '../engines/progressionEngine';
import { FIREBASE_PROJECT_ID } from '../services/firebase';
import {
  buildNextReminderPreview,
  sanitizeReminderTime,
} from '../services/messagingService';

interface ProfileScreenProps {
  profile: UserProfile;
  plan: WorkoutPlan;
  sessions: WorkoutSessionRecord[];
  weights: WeightEntry[];
  notificationSettings: NotificationSettings;
  isAuthenticated: boolean;
  onUpdateProfile: (updated: UserProfile) => Promise<void>;
  onToggleNotifications: (enabled: boolean) => Promise<string>;
  onUpdateNotificationSchedule: (
    reminderTime: string,
    trainingDaysOnly: boolean
  ) => Promise<void>;
  onSendTestReminder: () => Promise<string>;
  onExportData: () => string;
  onSignOut: () => Promise<void>;
  onGoToAuth: () => void;
  onDeleteAccount: () => Promise<void>;
}

const ENV_LABELS: Record<TrainingEnvironment, string> = {
  bodyweightHome: 'Casa sin material',
  equipmentHome: 'Casa con mancuernas',
  gym: 'Gimnasio completo',
};

const GOALS: FitnessGoal[] = ['Perder grasa', 'Ganar fuerza', 'Sentirme mejor'];
const LEVELS: ExperienceLevel[] = ['Principiante', 'Intermedio', 'Avanzado'];

const REMINDER_PRESETS = ['07:30', '13:00', '18:30', '20:00'];

const ToggleSwitch: React.FC<{
  value: boolean;
  onValueChange: (next: boolean) => void;
  disabled?: boolean;
  accessibilityLabel: string;
}> = ({ value, onValueChange, disabled = false, accessibilityLabel }) => (
  <Pressable
    onPress={() => !disabled && onValueChange(!value)}
    disabled={disabled}
    accessibilityRole="switch"
    accessibilityState={{ checked: value, disabled }}
    accessibilityLabel={accessibilityLabel}
    style={[
      styles.toggleTrack,
      value && styles.toggleTrackActive,
      disabled && { opacity: 0.5 },
    ]}
  >
    <View style={[styles.toggleThumb, value && styles.toggleThumbActive]} />
  </Pressable>
);

export const ProfileScreen: React.FC<ProfileScreenProps> = ({
  profile,
  plan,
  sessions,
  weights,
  notificationSettings,
  isAuthenticated,
  onUpdateProfile,
  onToggleNotifications,
  onUpdateNotificationSchedule,
  onSendTestReminder,
  onExportData,
  onSignOut,
  onGoToAuth,
  onDeleteAccount,
}) => {
  const { width } = useWindowDimensions();
  const isDesktop = width >= 900;

  const [editing, setEditing] = useState(false);
  const [name, setName] = useState(profile.name);
  const [goal, setGoal] = useState<FitnessGoal>(profile.primaryGoal);
  const [level, setLevel] = useState<ExperienceLevel>(profile.experienceLevel);
  const [targetWeightStr, setTargetWeightStr] = useState(
    formatSpanishDecimal(profile.targetWeight)
  );
  const [daysPerWeek, setDaysPerWeek] = useState(profile.daysPerWeek);
  const [env, setEnv] = useState<TrainingEnvironment>(profile.trainingEnvironment);
  const [saving, setSaving] = useState(false);
  const [toastMsg, setToastMsg] = useState<string | null>(null);

  const [customTime, setCustomTime] = useState(notificationSettings.reminderTime);
  const [notifBusy, setNotifBusy] = useState(false);

  const [showDeleteModal, setShowDeleteModal] = useState(false);
  const [deleteConfirmText, setDeleteConfirmText] = useState('');
  const [deleting, setDeleting] = useState(false);

  React.useEffect(() => {
    setCustomTime(notificationSettings.reminderTime);
  }, [notificationSettings.reminderTime]);

  const nextReminder = buildNextReminderPreview(plan, notificationSettings);

  const triggerToast = (msg: string) => {
    setToastMsg(msg);
    setTimeout(() => setToastMsg(null), 3200);
  };

  const handleSaveProfile = async () => {
    const parsedTarget = parseFloat(targetWeightStr.replace(',', '.'));
    const safeTarget = Number.isFinite(parsedTarget)
      ? Math.min(400, Math.max(20, parsedTarget))
      : profile.targetWeight;

    setSaving(true);
    try {
      await onUpdateProfile({
        ...profile,
        name: name.trim() || profile.name,
        primaryGoal: goal,
        experienceLevel: level,
        targetWeight: Number(safeTarget.toFixed(1)),
        daysPerWeek,
        trainingEnvironment: env,
        availableEquipment:
          env === 'bodyweightHome'
            ? ['Solo peso corporal']
            : env === 'equipmentHome'
              ? ['Mancuernas', 'Banco regulable']
              : ['Mancuernas', 'Barra', 'Poleas', 'Máquinas'],
      });
      setEditing(false);
      triggerToast('Perfil actualizado correctamente.');
    } finally {
      setSaving(false);
    }
  };

  const handleToggleSilent = async (value: boolean) => {
    await onUpdateProfile({ ...profile, isSilentMode: value });
    triggerToast(value ? 'Modo silencioso activado.' : 'Modo silencioso desactivado.');
  };

  const handleTogglePush = async (value: boolean) => {
    setNotifBusy(true);
    try {
      const msg = await onToggleNotifications(value);
      triggerToast(msg);
    } finally {
      setNotifBusy(false);
    }
  };

  const handleSelectTime = async (timeValue: string) => {
    const clean = sanitizeReminderTime(timeValue);
    setCustomTime(clean);
    await onUpdateNotificationSchedule(clean, notificationSettings.trainingDaysOnly);
    triggerToast(`Recordatorio programado a las ${clean}.`);
  };

  const handleApplyCustomTime = async () => {
    const clean = sanitizeReminderTime(customTime);
    setCustomTime(clean);
    await onUpdateNotificationSchedule(clean, notificationSettings.trainingDaysOnly);
    triggerToast(`Hora actualizada a las ${clean}.`);
  };

  const handleToggleTrainingDaysOnly = async (value: boolean) => {
    await onUpdateNotificationSchedule(notificationSettings.reminderTime, value);
    triggerToast(
      value
        ? 'Solo avisaremos en tus días con entrenamiento.'
        : 'Avisos activos también en días de descanso.'
    );
  };

  const handleTestPush = async () => {
    setNotifBusy(true);
    try {
      const msg = await onSendTestReminder();
      triggerToast(msg);
    } finally {
      setNotifBusy(false);
    }
  };

  const handleExport = () => {
    const jsonString = onExportData();
    if (Platform.OS === 'web' && typeof document !== 'undefined') {
      const blob = new Blob([jsonString], { type: 'application/json' });
      const url = URL.createObjectURL(blob);
      const a = document.createElement('a');
      a.href = url;
      a.download = `pesocoach-export-${new Date().toISOString().slice(0, 10)}.json`;
      document.body.appendChild(a);
      a.click();
      document.body.removeChild(a);
      URL.revokeObjectURL(url);
      triggerToast('Archivo JSON de datos descargado.');
    } else {
      triggerToast('Exportación preparada.');
    }
  };

  const handleConfirmDelete = async () => {
    setDeleting(true);
    try {
      await onDeleteAccount();
      setShowDeleteModal(false);
    } finally {
      setDeleting(false);
    }
  };

  const memberYear = new Date(profile.memberSince).toLocaleDateString('es-ES', {
    month: 'long',
    year: 'numeric',
  });

  return (
    <>
      <ScrollView contentContainerStyle={[styles.scrollContent, isDesktop && styles.scrollDesktop]}>
        <View style={styles.pageInner}>
          <View style={styles.headerBlock}>
            <Kicker>CUENTA Y PREFERENCIAS</Kicker>
            <EditorialTitle text="Tu perfil" accentWord="perfil" size={isDesktop ? 42 : 36} />
          </View>

          {toastMsg ? (
            <MatteCard style={styles.toastBanner}>
              <Check size={16} color={Palette.gold} />
              <Text style={styles.toastText}>{toastMsg}</Text>
            </MatteCard>
          ) : null}

          <View style={[styles.grid, isDesktop && styles.gridDesktop]}>
            {/* Left Column: Hero Identity + Preferences */}
            <View style={[styles.col, isDesktop && { flex: 1.1 }]}>
              <GlassCard style={styles.identityHero}>
                <View style={styles.identityTop}>
                  <View style={styles.avatarCircle}>
                    <Text style={styles.avatarLetter}>
                      {(profile.name || 'A').charAt(0).toUpperCase()}
                    </Text>
                  </View>
                  <View style={{ flex: 1, gap: 3 }}>
                    <Text style={styles.identityName}>{profile.name}</Text>
                    <Text style={styles.identityEmail}>{profile.email}</Text>
                    <Text style={styles.identityMeta}>Miembro desde {memberYear}</Text>
                  </View>
                </View>

                <View style={styles.badgesRow}>
                  <Chip label={profile.primaryGoal} variant="accent" />
                  <Chip label={`${profile.daysPerWeek} días/sem`} variant="gold" />
                  <Chip label={profile.experienceLevel} variant="default" />
                </View>

                <View style={styles.statsStrip}>
                  <View style={styles.statCell}>
                    <Text style={styles.statVal}>{formatSpanishDecimal(profile.currentWeight)} kg</Text>
                    <Text style={styles.statKey}>Actual</Text>
                  </View>
                  <View style={styles.statDivider} />
                  <View style={styles.statCell}>
                    <Text style={styles.statVal}>{formatSpanishDecimal(profile.targetWeight)} kg</Text>
                    <Text style={styles.statKey}>Objetivo</Text>
                  </View>
                  <View style={styles.statDivider} />
                  <View style={styles.statCell}>
                    <Text style={styles.statVal}>{profile.completedSessionsCount}</Text>
                    <Text style={styles.statKey}>Sesiones</Text>
                  </View>
                </View>

                <SecondaryButton
                  label="Editar objetivos y entorno"
                  onPress={() => {
                    setName(profile.name);
                    setGoal(profile.primaryGoal);
                    setLevel(profile.experienceLevel);
                    setTargetWeightStr(formatSpanishDecimal(profile.targetWeight));
                    setDaysPerWeek(profile.daysPerWeek);
                    setEnv(profile.trainingEnvironment);
                    setEditing(true);
                  }}
                  icon={<Sliders size={15} color={Palette.paper} />}
                />
              </GlassCard>

              <MatteCard style={styles.prefCard}>
                <View style={styles.prefRow}>
                  <View style={styles.prefIcon}>
                    <VolumeX size={16} color={Palette.redText} />
                  </View>
                  <View style={{ flex: 1, gap: 2 }}>
                    <Text style={styles.prefTitle}>Modo silencioso</Text>
                    <Text style={styles.prefSub}>
                      Sin saltos de alto impacto y metrónomo sin sonido.
                    </Text>
                  </View>
                  <ToggleSwitch
                    value={profile.isSilentMode}
                    onValueChange={(v) => void handleToggleSilent(v)}
                    accessibilityLabel="Modo silencioso"
                  />
                </View>
              </MatteCard>

              {/* Firebase Cloud Messaging Daily Workout Reminders */}
              <MatteCard style={styles.pushCard}>
                <View style={styles.prefRow}>
                  <View style={[styles.prefIcon, styles.pushIcon]}>
                    <Bell size={16} color={Palette.champagne} />
                  </View>
                  <View style={{ flex: 1, gap: 2 }}>
                    <View style={styles.pushTitleRow}>
                      <Text style={styles.prefTitle}>Recordatorio diario (FCM)</Text>
                      <Chip
                        label={
                          notificationSettings.fcmToken
                            ? 'FCM activo'
                            : notificationSettings.permissionStatus === 'granted'
                              ? 'Permiso activo'
                              : notificationSettings.permissionStatus === 'denied'
                                ? 'Bloqueado'
                                : 'Inactivo'
                        }
                        variant={
                          notificationSettings.fcmToken ||
                          notificationSettings.permissionStatus === 'granted'
                            ? 'gold'
                            : notificationSettings.permissionStatus === 'denied'
                              ? 'accent'
                              : 'subtle'
                        }
                      />
                    </View>
                    <Text style={styles.prefSub}>
                      Notificación push según los días de entrenamiento de tu plan semanal.
                    </Text>
                  </View>
                  <ToggleSwitch
                    value={notificationSettings.enabled}
                    onValueChange={(v) => void handleTogglePush(v)}
                    disabled={notifBusy}
                    accessibilityLabel="Activar recordatorio diario"
                  />
                </View>

                <View style={styles.nextReminderBox}>
                  <Clock size={14} color={Palette.gold} />
                  <View style={{ flex: 1, gap: 2 }}>
                    <Text style={styles.nextReminderHeadline}>
                      Próximo aviso · {nextReminder.headline}
                    </Text>
                    <Text style={styles.nextReminderDetail}>{nextReminder.detail}</Text>
                  </View>
                </View>

                <View style={styles.timeSection}>
                  <Text style={styles.inputLabel}>Hora del entrenamiento ({notificationSettings.timezone})</Text>
                  <View style={styles.presetRow}>
                    {REMINDER_PRESETS.map((preset) => {
                      const active = notificationSettings.reminderTime === preset;
                      return (
                        <Pressable
                          key={preset}
                          onPress={() => void handleSelectTime(preset)}
                          style={[styles.presetBtn, active && styles.presetBtnActive]}
                        >
                          <Text
                            style={[styles.presetText, active && { color: Palette.paper }]}
                          >
                            {preset}
                          </Text>
                        </Pressable>
                      );
                    })}
                  </View>

                  <View style={styles.customTimeRow}>
                    <View style={styles.customTimeInputWrap}>
                      <TextInput
                        value={customTime}
                        onChangeText={setCustomTime}
                        placeholder="18:30"
                        placeholderTextColor={Palette.textTertiary}
                        maxLength={5}
                        style={styles.customTimeInput}
                      />
                    </View>
                    <SecondaryButton
                      label="Aplicar hora"
                      onPress={() => void handleApplyCustomTime()}
                      style={styles.applyTimeBtn}
                    />
                  </View>
                </View>

                <View style={styles.trainingOnlyRow}>
                  <View style={{ flex: 1, gap: 2 }}>
                    <Text style={styles.trainingOnlyTitle}>Solo días con entrenamiento</Text>
                    <Text style={styles.nextReminderDetail}>
                      Omite automáticamente tus días marcados como Descanso.
                    </Text>
                  </View>
                  <ToggleSwitch
                    value={notificationSettings.trainingDaysOnly}
                    onValueChange={(v) => void handleToggleTrainingDaysOnly(v)}
                    accessibilityLabel="Solo días con entrenamiento"
                  />
                </View>

                <SecondaryButton
                  label={notifBusy ? 'Enviando aviso...' : 'Enviar recordatorio de prueba'}
                  onPress={() => void handleTestPush()}
                  disabled={notifBusy}
                  icon={<Send size={14} color={Palette.paper} />}
                />
              </MatteCard>
            </View>

            {/* Right Column: Achievements, Account, Cloud Sync, RGPD */}
            <View style={[styles.col, isDesktop && { flex: 1 }]}>
              <Achievements
                profile={profile}
                sessions={sessions}
                weights={weights}
                plan={plan}
              />

              <MatteCard style={styles.sectionCard}>
                <Text style={styles.sectionTitle}>Entorno actual</Text>
                <View style={styles.infoList}>
                  <View style={styles.infoRow}>
                    <Text style={styles.infoKey}>Lugar de entreno</Text>
                    <Text style={styles.infoVal}>{ENV_LABELS[profile.trainingEnvironment]}</Text>
                  </View>
                  <View style={styles.infoRow}>
                    <Text style={styles.infoKey}>Estatura / Edad</Text>
                    <Text style={styles.infoVal}>
                      {profile.heightCm} cm · {profile.age} años
                    </Text>
                  </View>
                  <View style={styles.infoRow}>
                    <Text style={styles.infoKey}>Proyecto Firebase</Text>
                    <Text style={styles.infoVal}>
                      {isAuthenticated ? FIREBASE_PROJECT_ID : 'Modo local sin cuenta'}
                    </Text>
                  </View>
                </View>
              </MatteCard>

              <MatteCard style={styles.sectionCard}>
                <View style={styles.privacyHeader}>
                  <Shield size={16} color={Palette.gold} />
                  <Text style={styles.sectionTitle}>Privacidad y datos (RGPD)</Text>
                </View>
                <Text style={styles.prefSub}>
                  Exporta una copia completa de tu perfil, registros de peso, planes semanales e historial de sesiones en JSON.
                </Text>

                <View style={{ gap: 10, marginTop: 4 }}>
                  <SecondaryButton
                    label="Exportar mis datos (JSON)"
                    onPress={handleExport}
                    icon={<Download size={15} color={Palette.paper} />}
                  />

                  {isAuthenticated ? (
                    <SecondaryButton
                      label="Cerrar sesión"
                      onPress={onSignOut}
                      icon={<LogOut size={15} color={Palette.paper} />}
                    />
                  ) : (
                    <PrimaryButton
                      label="Iniciar sesión para sincronizar"
                      onPress={onGoToAuth}
                    />
                  )}

                  <DestructiveButton
                    label="Eliminar cuenta y datos"
                    onPress={() => {
                      setDeleteConfirmText('');
                      setShowDeleteModal(true);
                    }}
                    icon={<Trash2 size={15} color={Palette.redText} />}
                  />
                </View>
              </MatteCard>
            </View>
          </View>
        </View>
      </ScrollView>

      {/* Edit Profile Modal */}
      <Modal visible={editing} transparent animationType="fade" onRequestClose={() => setEditing(false)}>
        <View style={styles.modalOverlay}>
          <View style={styles.editSheet}>
            <View style={styles.sheetHandle} />
            <View style={styles.modalHeader}>
              <View>
                <Kicker>EDITAR PERFIL</Kicker>
                <EditorialTitle text="Tus parámetros" accentWord="parámetros" size={28} />
              </View>
              <Pressable onPress={() => setEditing(false)} style={styles.closeBtn}>
                <X size={18} color={Palette.textSecondary} />
              </Pressable>
            </View>

            <ScrollView contentContainerStyle={{ gap: 14, paddingBottom: 8 }}>
              <View style={styles.inputGroup}>
                <Text style={styles.inputLabel}>Nombre</Text>
                <TextInput
                  value={name}
                  onChangeText={setName}
                  style={styles.textInput}
                  placeholderTextColor={Palette.textTertiary}
                />
              </View>

              <View style={styles.inputGroup}>
                <Text style={styles.inputLabel}>Peso objetivo (kg)</Text>
                <TextInput
                  value={targetWeightStr}
                  onChangeText={setTargetWeightStr}
                  keyboardType="decimal-pad"
                  style={[styles.textInput, { fontVariant: ['tabular-nums'] }]}
                />
              </View>

              <View style={styles.inputGroup}>
                <Text style={styles.inputLabel}>Objetivo principal</Text>
                <View style={{ gap: 8 }}>
                  {GOALS.map((g) => (
                    <OptionChip
                      key={g}
                      title={g}
                      selected={goal === g}
                      onPress={() => setGoal(g)}
                      compact
                    />
                  ))}
                </View>
              </View>

              <View style={styles.inputGroup}>
                <Text style={styles.inputLabel}>Días por semana ({daysPerWeek})</Text>
                <View style={styles.daysRow}>
                  {[2, 3, 4, 5, 6].map((d) => (
                    <Pressable
                      key={d}
                      onPress={() => setDaysPerWeek(d)}
                      style={[styles.dayBtn, daysPerWeek === d && styles.dayBtnActive]}
                    >
                      <Text style={[styles.dayBtnText, daysPerWeek === d && { color: Palette.paper }]}>
                        {d}
                      </Text>
                    </Pressable>
                  ))}
                </View>
              </View>

              <View style={styles.inputGroup}>
                <Text style={styles.inputLabel}>Nivel</Text>
                <View style={styles.daysRow}>
                  {LEVELS.map((l) => (
                    <Pressable
                      key={l}
                      onPress={() => setLevel(l)}
                      style={[styles.dayBtn, level === l && styles.dayBtnActive]}
                    >
                      <Text style={[styles.levelBtnText, level === l && { color: Palette.paper }]}>
                        {l}
                      </Text>
                    </Pressable>
                  ))}
                </View>
              </View>

              <View style={styles.inputGroup}>
                <Text style={styles.inputLabel}>Entorno de entrenamiento</Text>
                <View style={{ gap: 8 }}>
                  {(Object.keys(ENV_LABELS) as TrainingEnvironment[]).map((k) => (
                    <OptionChip
                      key={k}
                      title={ENV_LABELS[k]}
                      selected={env === k}
                      onPress={() => setEnv(k)}
                      compact
                    />
                  ))}
                </View>
              </View>
            </ScrollView>

            <View style={styles.modalActions}>
              <SecondaryButton label="Cancelar" onPress={() => setEditing(false)} style={{ flex: 1 }} />
              <PrimaryButton
                label={saving ? 'Guardando...' : 'Guardar cambios'}
                onPress={handleSaveProfile}
                disabled={saving}
                style={{ flex: 1.4 }}
              />
            </View>
          </View>
        </View>
      </Modal>

      {/* Confirm Delete Account Modal (DestructiveButton outline only) */}
      <Modal
        visible={showDeleteModal}
        transparent
        animationType="fade"
        onRequestClose={() => setShowDeleteModal(false)}
      >
        <View style={styles.modalOverlay}>
          <View style={styles.deleteSheet}>
            <View style={styles.sheetHandle} />
            <View style={styles.warningIcon}>
              <AlertTriangle size={22} color={Palette.redText} />
            </View>
            <EditorialTitle text="Eliminar tu cuenta" accentWord="cuenta" size={28} />
            <Text style={styles.prefSub}>
              Esta acción borrará permanentemente tu perfil, historial de peso, planes semanales y sesiones en Firestore. Escribe ELIMINAR para confirmar.
            </Text>
            <TextInput
              value={deleteConfirmText}
              onChangeText={setDeleteConfirmText}
              placeholder="Escribe ELIMINAR"
              placeholderTextColor={Palette.textTertiary}
              autoCapitalize="characters"
              style={styles.textInput}
            />
            <View style={{ gap: 10 }}>
              <SecondaryButton label="Cancelar" onPress={() => setShowDeleteModal(false)} />
              <DestructiveButton
                label={deleting ? 'Eliminando...' : 'Confirmar eliminación'}
                onPress={handleConfirmDelete}
                disabled={deleting || deleteConfirmText.trim().toUpperCase() !== 'ELIMINAR'}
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
  headerBlock: {
    gap: 6,
  },
  toastBanner: {
    flexDirection: 'row',
    alignItems: 'center',
    gap: 10,
    borderColor: Palette.goldBorderTint,
    paddingVertical: 12,
  },
  toastText: {
    color: Palette.champagne,
    fontSize: 13,
    fontWeight: '600',
  },
  grid: {
    gap: 18,
  },
  gridDesktop: {
    flexDirection: 'row',
    alignItems: 'flex-start',
    gap: 22,
  },
  col: {
    gap: 16,
  },
  identityHero: {
    gap: 16,
  },
  identityTop: {
    flexDirection: 'row',
    alignItems: 'center',
    gap: 14,
  },
  avatarCircle: {
    width: 58,
    height: 58,
    borderRadius: 29,
    backgroundColor: Palette.burgundy,
    borderWidth: 1,
    borderColor: Palette.redBorderTint,
    alignItems: 'center',
    justifyContent: 'center',
  },
  avatarLetter: {
    color: Palette.paper,
    fontSize: 26,
    fontFamily: Fonts.serifRegular,
  },
  identityName: {
    color: Palette.paper,
    fontSize: 20,
    fontWeight: '700',
    fontFamily: Fonts.sans,
  },
  identityEmail: {
    color: Palette.textSecondary,
    fontSize: 13,
  },
  identityMeta: {
    color: Palette.textTertiary,
    fontSize: 12,
    textTransform: 'capitalize',
  },
  badgesRow: {
    flexDirection: 'row',
    flexWrap: 'wrap',
    gap: 8,
  },
  statsStrip: {
    flexDirection: 'row',
    alignItems: 'center',
    backgroundColor: Palette.matte,
    borderRadius: Radii.md,
    borderWidth: 1,
    borderColor: Palette.borderSubtle,
    paddingVertical: 12,
  },
  statCell: {
    flex: 1,
    alignItems: 'center',
    gap: 2,
  },
  statVal: {
    color: Palette.paper,
    fontSize: 17,
    fontWeight: '700',
    fontVariant: ['tabular-nums'],
  },
  statKey: {
    color: Palette.textTertiary,
    fontSize: 11,
  },
  statDivider: {
    width: 1,
    height: 28,
    backgroundColor: Palette.borderSubtle,
  },
  prefCard: {
    paddingVertical: 14,
  },
  pushCard: {
    gap: 14,
    borderColor: Palette.goldBorderTint,
  },
  pushIcon: {
    backgroundColor: Palette.goldTint,
    borderColor: Palette.goldBorderTint,
  },
  pushTitleRow: {
    flexDirection: 'row',
    alignItems: 'center',
    justifyContent: 'space-between',
    flexWrap: 'wrap',
    gap: 8,
  },
  nextReminderBox: {
    flexDirection: 'row',
    alignItems: 'center',
    gap: 10,
    backgroundColor: Palette.surfaceElevated,
    borderRadius: Radii.md,
    borderWidth: 1,
    borderColor: Palette.borderSubtle,
    paddingHorizontal: 12,
    paddingVertical: 10,
  },
  nextReminderHeadline: {
    color: Palette.champagne,
    fontSize: 13,
    fontWeight: '700',
    fontVariant: ['tabular-nums'],
  },
  nextReminderDetail: {
    color: Palette.textSecondary,
    fontSize: 12,
    lineHeight: 17,
  },
  timeSection: {
    gap: 8,
  },
  presetRow: {
    flexDirection: 'row',
    gap: 8,
  },
  presetBtn: {
    flex: 1,
    minHeight: 38,
    borderRadius: Radii.sm,
    backgroundColor: Palette.surfaceElevated,
    borderWidth: 1,
    borderColor: Palette.borderSubtle,
    alignItems: 'center',
    justifyContent: 'center',
  },
  presetBtnActive: {
    backgroundColor: Palette.burgundy,
    borderColor: Palette.red,
  },
  presetText: {
    color: Palette.textSecondary,
    fontSize: 13,
    fontWeight: '700',
    fontVariant: ['tabular-nums'],
  },
  customTimeRow: {
    flexDirection: 'row',
    alignItems: 'center',
    gap: 10,
    width: '100%',
  },
  customTimeInputWrap: {
    flex: 1,
    minWidth: 0,
  },
  customTimeInput: {
    width: '100%',
    minWidth: 0,
    height: 46,
    borderRadius: Radii.md,
    backgroundColor: Palette.surfaceElevated,
    borderWidth: 1,
    borderColor: Palette.borderStrong,
    paddingHorizontal: 12,
    paddingVertical: 0,
    color: Palette.paper,
    fontSize: 15,
    fontVariant: ['tabular-nums'],
    fontWeight: '700',
    textAlign: 'center',
  },
  applyTimeBtn: {
    minHeight: 46,
    height: 46,
    paddingHorizontal: 16,
    flexShrink: 0,
  },
  toggleTrack: {
    width: 48,
    height: 28,
    borderRadius: 999,
    backgroundColor: Palette.borderStrong,
    padding: 3,
    justifyContent: 'center',
    flexShrink: 0,
  },
  toggleTrackActive: {
    backgroundColor: Palette.red,
  },
  toggleThumb: {
    width: 22,
    height: 22,
    borderRadius: 11,
    backgroundColor: Palette.paper,
    alignSelf: 'flex-start',
  },
  toggleThumbActive: {
    alignSelf: 'flex-end',
  },
  trainingOnlyRow: {
    flexDirection: 'row',
    alignItems: 'center',
    gap: 12,
    paddingTop: 4,
    borderTopWidth: 1,
    borderTopColor: Palette.borderSubtle,
  },
  trainingOnlyTitle: {
    color: Palette.paper,
    fontSize: 13,
    fontWeight: '600',
  },
  prefRow: {
    flexDirection: 'row',
    alignItems: 'center',
    gap: 12,
  },
  prefIcon: {
    width: 36,
    height: 36,
    borderRadius: 10,
    backgroundColor: Palette.redTint,
    borderWidth: 1,
    borderColor: Palette.redBorderTint,
    alignItems: 'center',
    justifyContent: 'center',
  },
  prefTitle: {
    color: Palette.paper,
    fontSize: 14,
    fontWeight: '700',
  },
  prefSub: {
    color: Palette.textSecondary,
    fontSize: 13,
    lineHeight: 19,
  },
  sectionCard: {
    gap: 12,
  },
  sectionTitle: {
    color: Palette.paper,
    fontSize: 16,
    fontWeight: '700',
  },
  privacyHeader: {
    flexDirection: 'row',
    alignItems: 'center',
    gap: 8,
  },
  infoList: {
    gap: 10,
  },
  infoRow: {
    flexDirection: 'row',
    justifyContent: 'space-between',
    alignItems: 'center',
    paddingVertical: 6,
    borderBottomWidth: 1,
    borderBottomColor: Palette.borderSubtle,
  },
  infoKey: {
    color: Palette.textSecondary,
    fontSize: 13,
  },
  infoVal: {
    color: Palette.paper,
    fontSize: 13,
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
  editSheet: {
    width: '100%',
    maxWidth: 500,
    maxHeight: '88%' as unknown as number,
    backgroundColor: Palette.matte,
    borderRadius: Radii.xxl,
    borderWidth: 1,
    borderColor: Palette.borderStrong,
    padding: 22,
    gap: 14,
  },
  deleteSheet: {
    width: '100%',
    maxWidth: 440,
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
    justifyContent: 'space-between',
    alignItems: 'flex-start',
  },
  closeBtn: {
    width: 44,
    height: 44,
    borderRadius: Radii.md,
    backgroundColor: Palette.surfaceElevated,
    alignItems: 'center',
    justifyContent: 'center',
  },
  inputGroup: {
    gap: 6,
  },
  inputLabel: {
    color: Palette.textSecondary,
    fontSize: 12,
    fontWeight: '600',
  },
  textInput: {
    minHeight: 48,
    borderRadius: Radii.md,
    backgroundColor: Palette.surfaceElevated,
    borderWidth: 1,
    borderColor: Palette.borderStrong,
    paddingHorizontal: 14,
    color: Palette.paper,
    fontSize: 15,
  },
  daysRow: {
    flexDirection: 'row',
    gap: 8,
  },
  dayBtn: {
    flex: 1,
    minHeight: 44,
    borderRadius: Radii.md,
    backgroundColor: Palette.surfaceElevated,
    borderWidth: 1,
    borderColor: Palette.borderSubtle,
    alignItems: 'center',
    justifyContent: 'center',
  },
  dayBtnActive: {
    backgroundColor: Palette.burgundy,
    borderColor: Palette.red,
  },
  dayBtnText: {
    color: Palette.textSecondary,
    fontSize: 15,
    fontWeight: '700',
    fontVariant: ['tabular-nums'],
  },
  levelBtnText: {
    color: Palette.textSecondary,
    fontSize: 12,
    fontWeight: '600',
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
});
