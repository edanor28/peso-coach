import React, { useEffect, useRef, useState } from 'react';
import {
  View,
  Text,
  TextInput,
  Pressable,
  ScrollView,
  StyleSheet,
  ActivityIndicator,
  Switch,
  Animated,
  Easing,
} from 'react-native';
import {
  ArrowLeft,
  ArrowRight,
  Check,
  Flame,
  AlertTriangle,
  RefreshCw,
  Mail,
  Lock,
  User as UserIcon,
  ShieldCheck,
} from 'lucide-react';
import { Palette, Radii, Fonts } from '../theme/palette';
import {
  ExperienceLevel,
  FitnessGoal,
  TrainingEnvironment,
  UserProfile,
} from '../types/models';
import {
  EditorialTitle,
  GlassCard,
  Kicker,
  MatteCard,
  OptionChip,
  PrimaryButton,
  ProgressSegments,
  SecondaryButton,
} from '../components/RNDesignSystem';

// ============================================================================
// 1. AuthScreen (Google Sign-In + Email/Password + Local Preview)
// ============================================================================

interface AuthScreenProps {
  initialSignUp?: boolean;
  onGoogleAuth: () => Promise<void>;
  onEmailSignIn: (email: string, password: string) => Promise<void>;
  onEmailSignUp: (name: string, email: string, password: string) => Promise<void>;
  onDemoEnter: () => void;
}

export const AuthScreen: React.FC<AuthScreenProps> = ({
  initialSignUp = false,
  onGoogleAuth,
  onEmailSignIn,
  onEmailSignUp,
  onDemoEnter,
}) => {
  const [isSignUp, setIsSignUp] = useState(initialSignUp);
  const [showEmailForm, setShowEmailForm] = useState(false);
  const [name, setName] = useState('');
  const [email, setEmail] = useState('');
  const [password, setPassword] = useState('');
  const [loading, setLoading] = useState(false);
  const [errorMsg, setErrorMsg] = useState<string | null>(null);

  const handleGoogle = async () => {
    setErrorMsg(null);
    setLoading(true);
    try {
      await onGoogleAuth();
    } catch (err) {
      const msg = err instanceof Error ? err.message : 'No se pudo iniciar sesión con Google.';
      if (msg.includes('popup-closed-by-user')) {
        setErrorMsg('Se cerró la ventana de acceso antes de completar el inicio de sesión.');
      } else {
        setErrorMsg(msg);
      }
    } finally {
      setLoading(false);
    }
  };

  const handleEmailSubmit = async () => {
    setErrorMsg(null);
    if (!email.trim() || !password.trim()) {
      setErrorMsg('Introduce tu correo y contraseña.');
      return;
    }
    if (isSignUp && !name.trim()) {
      setErrorMsg('Introduce tu nombre para personalizar tu plan.');
      return;
    }
    if (password.length < 6) {
      setErrorMsg('La contraseña debe tener al menos 6 caracteres.');
      return;
    }

    setLoading(true);
    try {
      if (isSignUp) {
        await onEmailSignUp(name, email, password);
      } else {
        await onEmailSignIn(email, password);
      }
    } catch (err) {
      const msg = err instanceof Error ? err.message : 'Error de autenticación.';
      if (msg.includes('operation-not-allowed')) {
        setErrorMsg(
          'El inicio con correo/contraseña no está activado en Firebase Console. Usa «Continuar con Google» o actívalo en Authentication > Sign-in method.'
        );
      } else if (msg.includes('invalid-credential') || msg.includes('wrong-password')) {
        setErrorMsg('Correo o contraseña incorrectos.');
      } else if (msg.includes('email-already-in-use')) {
        setErrorMsg('Este correo ya está registrado. Prueba a iniciar sesión.');
      } else {
        setErrorMsg(msg);
      }
    } finally {
      setLoading(false);
    }
  };

  return (
    <ScrollView
      contentContainerStyle={styles.centeredScroll}
      keyboardShouldPersistTaps="handled"
    >
      <View style={styles.authContainer}>
        <View style={styles.brandHeader}>
          <View style={styles.brandIconWrap}>
            <Flame size={22} color={Palette.paper} strokeWidth={2.2} />
          </View>
          <Kicker>PESOCOACH · PROYECTO PESO-COACH</Kicker>
          <EditorialTitle
            text="Entrena con precisión, progresa cada semana"
            accentWord="semana"
            size={42}
          />
          <Text style={styles.leadCopy}>
            Planes adaptativos, progresión inteligente de cargas y seguimiento de peso corporal sincronizados en tiempo real con Firestore.
          </Text>
        </View>

        <GlassCard style={styles.authCard}>
          <View style={styles.authCardHeader}>
            <Text style={styles.cardHeading}>
              {isSignUp ? 'Crea tu cuenta' : 'Accede a tu espacio'}
            </Text>
            <Text style={styles.cardSub}>
              Tus planes, pesos y sesiones se guardan de forma privada en tu cuenta de Firebase.
            </Text>
          </View>

          {errorMsg ? (
            <View style={styles.errorBanner}>
              <AlertTriangle size={16} color={Palette.redText} />
              <Text style={styles.errorBannerText}>{errorMsg}</Text>
            </View>
          ) : null}

          <PrimaryButton
            label={loading ? 'Conectando...' : 'Continuar con Google'}
            onPress={handleGoogle}
            disabled={loading}
            icon={<ShieldCheck size={18} color={Palette.paper} />}
          />

          <Pressable
            onPress={() => {
              setShowEmailForm((v) => !v);
              setErrorMsg(null);
            }}
            style={styles.toggleEmailTrigger}
          >
            <Mail size={15} color={Palette.textSecondary} />
            <Text style={styles.toggleEmailText}>
              {showEmailForm ? 'Ocultar acceso con correo' : 'Acceder con correo y contraseña'}
            </Text>
          </Pressable>

          {showEmailForm ? (
            <View style={styles.formStack}>
              {isSignUp ? (
                <View style={styles.inputGroup}>
                  <Text style={styles.inputLabel}>Nombre</Text>
                  <View style={styles.inputRow}>
                    <UserIcon size={16} color={Palette.textTertiary} />
                    <TextInput
                      value={name}
                      onChangeText={setName}
                      placeholder="Eduardo"
                      placeholderTextColor={Palette.textTertiary}
                      style={styles.textInput}
                      autoCapitalize="words"
                    />
                  </View>
                </View>
              ) : null}

              <View style={styles.inputGroup}>
                <Text style={styles.inputLabel}>Correo electrónico</Text>
                <View style={styles.inputRow}>
                  <Mail size={16} color={Palette.textTertiary} />
                  <TextInput
                    value={email}
                    onChangeText={setEmail}
                    placeholder="tu@correo.com"
                    placeholderTextColor={Palette.textTertiary}
                    style={styles.textInput}
                    keyboardType="email-address"
                    autoCapitalize="none"
                  />
                </View>
              </View>

              <View style={styles.inputGroup}>
                <Text style={styles.inputLabel}>Contraseña</Text>
                <View style={styles.inputRow}>
                  <Lock size={16} color={Palette.textTertiary} />
                  <TextInput
                    value={password}
                    onChangeText={setPassword}
                    placeholder="Mínimo 6 caracteres"
                    placeholderTextColor={Palette.textTertiary}
                    style={styles.textInput}
                    secureTextEntry
                  />
                </View>
              </View>

              <SecondaryButton
                label={isSignUp ? 'Crear cuenta con correo' : 'Iniciar sesión con correo'}
                onPress={handleEmailSubmit}
                disabled={loading}
              />

              <Pressable
                onPress={() => {
                  setIsSignUp((s) => !s);
                  setErrorMsg(null);
                }}
                style={styles.switchModeBtn}
              >
                <Text style={styles.switchModeText}>
                  {isSignUp
                    ? '¿Ya tienes cuenta? Inicia sesión'
                    : '¿Nuevo en PesoCoach? Crear cuenta'}
                </Text>
              </Pressable>
            </View>
          ) : null}

          <View style={styles.dividerRow}>
            <View style={styles.dividerLine} />
            <Text style={styles.dividerText}>o explora sin cuenta</Text>
            <View style={styles.dividerLine} />
          </View>

          <SecondaryButton
            label="Entrar en modo vista previa local"
            onPress={onDemoEnter}
            disabled={loading}
          />
        </GlassCard>
      </View>
    </ScrollView>
  );
};

// ============================================================================
// 2. OnboardingScreen (3-Step Guided Setup)
// ============================================================================

interface OnboardingScreenProps {
  initialProfile: UserProfile;
  onComplete: (profile: UserProfile) => void;
}

const GOALS: { value: FitnessGoal; subtitle: string }[] = [
  {
    value: 'Perder grasa',
    subtitle: 'Déficit sostenible manteniendo fuerza y masa muscular.',
  },
  {
    value: 'Ganar fuerza',
    subtitle: 'Sobrecarga progresiva y técnica sólida en básicos.',
  },
  {
    value: 'Sentirme mejor',
    subtitle: 'Constancia, energía diaria y condición física general.',
  },
];

const ENVIRONMENTS: { value: TrainingEnvironment; title: string; subtitle: string; defaultEq: string[] }[] = [
  {
    value: 'bodyweightHome',
    title: 'En casa sin material',
    subtitle: 'Calistenia controlada y autocarga.',
    defaultEq: ['Solo peso corporal'],
  },
  {
    value: 'equipmentHome',
    title: 'En casa con mancuernas',
    subtitle: 'Mancuernas regulables, banco o bandas.',
    defaultEq: ['Mancuernas', 'Banco regulable'],
  },
  {
    value: 'gym',
    title: 'Gimnasio completo',
    subtitle: 'Barras, mancuernas, poleas y máquinas.',
    defaultEq: ['Mancuernas', 'Barra', 'Poleas', 'Máquinas'],
  },
];

const LEVELS: ExperienceLevel[] = ['Principiante', 'Intermedio', 'Avanzado'];

export const OnboardingScreen: React.FC<OnboardingScreenProps> = ({
  initialProfile,
  onComplete,
}) => {
  const [step, setStep] = useState<1 | 2 | 3>(1);
  const [name, setName] = useState(initialProfile.name || 'Atleta');
  const [goal, setGoal] = useState<FitnessGoal>(initialProfile.primaryGoal);
  const [currentWeightStr, setCurrentWeightStr] = useState(
    String(initialProfile.currentWeight).replace('.', ',')
  );
  const [targetWeightStr, setTargetWeightStr] = useState(
    String(initialProfile.targetWeight).replace('.', ',')
  );
  const [heightStr, setHeightStr] = useState(String(initialProfile.heightCm));
  const [ageStr, setAgeStr] = useState(String(initialProfile.age));
  const [daysPerWeek, setDaysPerWeek] = useState(initialProfile.daysPerWeek);
  const [experienceLevel, setExperienceLevel] = useState<ExperienceLevel>(
    initialProfile.experienceLevel
  );
  const [environment, setEnvironment] = useState<TrainingEnvironment>(
    initialProfile.trainingEnvironment
  );
  const [isSilentMode, setIsSilentMode] = useState(initialProfile.isSilentMode);

  const parseNum = (str: string, fallback: number) => {
    const val = parseFloat(str.replace(',', '.'));
    return Number.isFinite(val) ? val : fallback;
  };

  const handleFinish = () => {
    const envMeta = ENVIRONMENTS.find((e) => e.value === environment) ?? ENVIRONMENTS[1];
    onComplete({
      ...initialProfile,
      name: name.trim() || 'Atleta',
      primaryGoal: goal,
      currentWeight: Math.min(400, Math.max(20, parseNum(currentWeightStr, 78))),
      targetWeight: Math.min(400, Math.max(20, parseNum(targetWeightStr, 73))),
      heightCm: Math.min(300, Math.max(50, Math.round(parseNum(heightStr, 175)))),
      age: Math.min(120, Math.max(13, Math.round(parseNum(ageStr, 30)))),
      daysPerWeek,
      experienceLevel,
      trainingEnvironment: environment,
      availableEquipment: envMeta.defaultEq,
      isSilentMode,
      hasCompletedOnboarding: true,
    });
  };

  return (
    <ScrollView contentContainerStyle={styles.centeredScroll} keyboardShouldPersistTaps="handled">
      <View style={styles.onboardingWrap}>
        <View style={styles.onboardingHeader}>
          <View style={styles.stepTopRow}>
            {step > 1 ? (
              <Pressable
                onPress={() => setStep((s) => (s > 1 ? ((s - 1) as 1 | 2 | 3) : 1))}
                style={styles.backIconBtn}
              >
                <ArrowLeft size={18} color={Palette.paper} />
              </Pressable>
            ) : (
              <View style={{ width: 44 }} />
            )}
            <Kicker tone="muted">PASO {step} DE 3</Kicker>
            <View style={{ width: 44 }} />
          </View>
          <ProgressSegments total={3} current={step} />
        </View>

        {step === 1 ? (
          <View style={styles.stepContent}>
            <EditorialTitle text="¿Cuál es tu foco principal?" accentWord="principal?" size={36} />
            <Text style={styles.stepSub}>
              Ajustaremos volumen, descansos y progresión de cargas alrededor de este objetivo.
            </Text>

            <View style={styles.inputGroup}>
              <Text style={styles.inputLabel}>¿Cómo te llamamos?</Text>
              <View style={styles.inputRow}>
                <TextInput
                  value={name}
                  onChangeText={setName}
                  placeholder="Tu nombre"
                  placeholderTextColor={Palette.textTertiary}
                  style={styles.textInput}
                />
              </View>
            </View>

            <View style={styles.optionsList}>
              {GOALS.map((g) => (
                <OptionChip
                  key={g.value}
                  title={g.value}
                  subtitle={g.subtitle}
                  selected={goal === g.value}
                  onPress={() => setGoal(g.value)}
                />
              ))}
            </View>

            <PrimaryButton
              label="Continuar"
              onPress={() => setStep(2)}
              icon={<ArrowRight size={17} color={Palette.paper} />}
            />
          </View>
        ) : null}

        {step === 2 ? (
          <View style={styles.stepContent}>
            <EditorialTitle text="Tus medidas de partida" accentWord="partida" size={36} />
            <Text style={styles.stepSub}>
              Usamos estos datos para calibrar cargas iniciales y trazar tu curva de progreso.
            </Text>

            <View style={styles.twoColInputs}>
              <View style={[styles.inputGroup, { flex: 1 }]}>
                <Text style={styles.inputLabel}>Peso actual (kg)</Text>
                <View style={styles.inputRow}>
                  <TextInput
                    value={currentWeightStr}
                    onChangeText={setCurrentWeightStr}
                    keyboardType="decimal-pad"
                    style={[styles.textInput, styles.tabularInput]}
                  />
                </View>
              </View>
              <View style={[styles.inputGroup, { flex: 1 }]}>
                <Text style={styles.inputLabel}>Peso objetivo (kg)</Text>
                <View style={styles.inputRow}>
                  <TextInput
                    value={targetWeightStr}
                    onChangeText={setTargetWeightStr}
                    keyboardType="decimal-pad"
                    style={[styles.textInput, styles.tabularInput]}
                  />
                </View>
              </View>
            </View>

            <View style={styles.twoColInputs}>
              <View style={[styles.inputGroup, { flex: 1 }]}>
                <Text style={styles.inputLabel}>Estatura (cm)</Text>
                <View style={styles.inputRow}>
                  <TextInput
                    value={heightStr}
                    onChangeText={setHeightStr}
                    keyboardType="number-pad"
                    style={[styles.textInput, styles.tabularInput]}
                  />
                </View>
              </View>
              <View style={[styles.inputGroup, { flex: 1 }]}>
                <Text style={styles.inputLabel}>Edad (años)</Text>
                <View style={styles.inputRow}>
                  <TextInput
                    value={ageStr}
                    onChangeText={setAgeStr}
                    keyboardType="number-pad"
                    style={[styles.textInput, styles.tabularInput]}
                  />
                </View>
              </View>
            </View>

            <PrimaryButton
              label="Continuar"
              onPress={() => setStep(3)}
              icon={<ArrowRight size={17} color={Palette.paper} />}
            />
          </View>
        ) : null}

        {step === 3 ? (
          <View style={styles.stepContent}>
            <EditorialTitle text="Tu semana y entorno" accentWord="entorno" size={36} />
            <Text style={styles.stepSub}>
              Define cuántos días quieres entrenar y qué equipamiento tienes disponible.
            </Text>

            <View style={styles.inputGroup}>
              <Text style={styles.inputLabel}>Días por semana ({daysPerWeek} días)</Text>
              <View style={styles.daysRow}>
                {[2, 3, 4, 5, 6].map((d) => (
                  <Pressable
                    key={d}
                    onPress={() => setDaysPerWeek(d)}
                    style={[styles.dayCountBtn, daysPerWeek === d && styles.dayCountBtnActive]}
                  >
                    <Text
                      style={[
                        styles.dayCountText,
                        daysPerWeek === d && { color: Palette.paper },
                      ]}
                    >
                      {d}
                    </Text>
                  </Pressable>
                ))}
              </View>
            </View>

            <View style={styles.inputGroup}>
              <Text style={styles.inputLabel}>Nivel de experiencia</Text>
              <View style={styles.levelRow}>
                {LEVELS.map((lvl) => (
                  <Pressable
                    key={lvl}
                    onPress={() => setExperienceLevel(lvl)}
                    style={[
                      styles.levelBtn,
                      experienceLevel === lvl && styles.levelBtnActive,
                    ]}
                  >
                    <Text
                      style={[
                        styles.levelText,
                        experienceLevel === lvl && { color: Palette.paper },
                      ]}
                    >
                      {lvl}
                    </Text>
                  </Pressable>
                ))}
              </View>
            </View>

            <View style={styles.optionsList}>
              {ENVIRONMENTS.map((env) => (
                <OptionChip
                  key={env.value}
                  title={env.title}
                  subtitle={env.subtitle}
                  selected={environment === env.value}
                  onPress={() => setEnvironment(env.value)}
                />
              ))}
            </View>

            <MatteCard style={styles.silentRow}>
              <View style={{ flex: 1, gap: 2 }}>
                <Text style={styles.silentTitle}>Modo silencioso (sin saltos)</Text>
                <Text style={styles.silentSub}>
                  Evita impactos fuertes y silencia el metrónomo de tempo.
                </Text>
              </View>
              <Switch
                value={isSilentMode}
                onValueChange={setIsSilentMode}
                trackColor={{ false: Palette.borderStrong, true: Palette.red }}
                thumbColor={Palette.paper}
              />
            </MatteCard>

            <PrimaryButton label="Crear mi plan semanal" onPress={handleFinish} />
          </View>
        ) : null}
      </View>
    </ScrollView>
  );
};

// ============================================================================
// 3. GeneratingPlanScreen & PlanErrorScreen
// ============================================================================

const GENERATION_STAGES = [
  {
    title: 'Perfil biométrico y equipamiento',
    detail: 'Analizando objetivos, nivel y material disponible',
  },
  {
    title: 'Catálogo biomecánico',
    detail: 'Seleccionando ejercicios y progresiones óptimas',
  },
  {
    title: 'Estructura adaptativa con IA',
    detail: 'Calculando series, descansos y bloques intercalados',
  },
  {
    title: 'Sincronización en Firestore',
    detail: 'Guardando tu semana y fase del mesociclo',
  },
];

export const GeneratingPlanScreen: React.FC<{ stageIndex?: number }> = ({
  stageIndex = 0,
}) => {
  const clampedStage = Math.min(GENERATION_STAGES.length - 1, Math.max(0, stageIndex));
  const targetProgress = ((clampedStage + 1) / GENERATION_STAGES.length) * 100;

  const overallAnim = useRef(new Animated.Value(8)).current;
  const shimmerAnim = useRef(new Animated.Value(0)).current;
  const activeTextFade = useRef(new Animated.Value(1)).current;

  const stageBarAnims = useRef(
    GENERATION_STAGES.map(() => new Animated.Value(0))
  ).current;
  const stageOpacityAnims = useRef(
    GENERATION_STAGES.map((_, idx) => new Animated.Value(idx === 0 ? 1 : 0.48))
  ).current;

  const [displayPct, setDisplayPct] = useState(8);

  // Smoothly track numeric percentage from animated value
  useEffect(() => {
    const id = overallAnim.addListener(({ value }) => {
      setDisplayPct(Math.round(value));
    });
    return () => {
      overallAnim.removeListener(id);
    };
  }, [overallAnim]);

  // Continuous subtle highlight glide along progress bar
  useEffect(() => {
    const loop = Animated.loop(
      Animated.timing(shimmerAnim, {
        toValue: 1,
        duration: 1500,
        easing: Easing.inOut(Easing.ease),
        useNativeDriver: false,
      })
    );
    loop.start();
    return () => loop.stop();
  }, [shimmerAnim]);

  // Animate overall bar, per-stage micro progress bars, and stage cross-fade on stage change
  useEffect(() => {
    const easeOutCubic = Easing.bezier(0.22, 1, 0.36, 1);

    // Subtle cross-fade for active stage subtitle
    activeTextFade.setValue(0.35);
    Animated.timing(activeTextFade, {
      toValue: 1,
      duration: 320,
      easing: easeOutCubic,
      useNativeDriver: false,
    }).start();

    const animations: Animated.CompositeAnimation[] = [
      Animated.timing(overallAnim, {
        toValue: targetProgress,
        duration: 540,
        easing: easeOutCubic,
        useNativeDriver: false,
      }),
    ];

    GENERATION_STAGES.forEach((_, idx) => {
      const targetBar =
        idx < clampedStage
          ? 100
          : idx === clampedStage
            ? idx === GENERATION_STAGES.length - 1
              ? 100
              : 86
            : 0;

      const targetOpacity = idx <= clampedStage ? 1 : 0.46;

      animations.push(
        Animated.timing(stageBarAnims[idx], {
          toValue: targetBar,
          duration: idx === clampedStage ? 620 : 380,
          easing: easeOutCubic,
          useNativeDriver: false,
        }),
        Animated.timing(stageOpacityAnims[idx], {
          toValue: targetOpacity,
          duration: 360,
          easing: easeOutCubic,
          useNativeDriver: false,
        })
      );
    });

    const composite = Animated.parallel(animations);
    composite.start();

    return () => {
      composite.stop();
    };
  }, [clampedStage, targetProgress, overallAnim, activeTextFade, stageBarAnims, stageOpacityAnims]);

  const overallWidth = overallAnim.interpolate({
    inputRange: [0, 100],
    outputRange: ['0%', '100%'],
  });

  const shimmerLeft = shimmerAnim.interpolate({
    inputRange: [0, 1],
    outputRange: ['-30%', '115%'],
  });

  const activeStage = GENERATION_STAGES[clampedStage];

  return (
    <View style={styles.centeredFull}>
      <GlassCard style={styles.statusCard}>
        <View style={styles.genSpinnerRing}>
          <ActivityIndicator size="large" color={Palette.redHi} />
        </View>
        <Kicker>
          ETAPA {clampedStage + 1} DE {GENERATION_STAGES.length} · GEMINI IA
        </Kicker>
        <EditorialTitle text="Creando tu plan semanal" accentWord="semanal" size={34} />
        <Animated.Text style={[styles.statusBody, { opacity: activeTextFade }]}>
          {activeStage.detail}.
        </Animated.Text>

        {/* Master Animated Progress Bar */}
        <View style={styles.genProgressSection}>
          <View style={styles.genProgressHeader}>
            <Text style={styles.genProgressLabel}>Progreso general</Text>
            <Text style={styles.genProgressPct}>{displayPct}%</Text>
          </View>
          <View style={styles.genProgressTrack}>
            <Animated.View style={[styles.genProgressFill, { width: overallWidth }]}>
              <Animated.View style={[styles.genProgressSheen, { left: shimmerLeft }]} />
            </Animated.View>
          </View>
        </View>

        {/* Individual Stage Cards with Animated Transition Bars */}
        <View style={styles.stagesList}>
          {GENERATION_STAGES.map((stage, idx) => {
            const done = idx < clampedStage;
            const active = idx === clampedStage;
            const stageBarWidth = stageBarAnims[idx].interpolate({
              inputRange: [0, 100],
              outputRange: ['0%', '100%'],
            });

            return (
              <Animated.View
                key={stage.title}
                style={[
                  styles.stageItemCard,
                  active && styles.stageItemCardActive,
                  done && styles.stageItemCardDone,
                  { opacity: stageOpacityAnims[idx] },
                ]}
              >
                <View style={styles.stageTopLine}>
                  <View
                    style={[
                      styles.stageBadgeIcon,
                      done && styles.stageBadgeIconDone,
                      active && styles.stageBadgeIconActive,
                    ]}
                  >
                    {done ? (
                      <Check size={11} color={Palette.ink} strokeWidth={3} />
                    ) : (
                      <Text
                        style={[
                          styles.stageStepNum,
                          active && { color: Palette.paper },
                        ]}
                      >
                        {idx + 1}
                      </Text>
                    )}
                  </View>
                  <View style={{ flex: 1, gap: 2 }}>
                    <Text
                      style={[
                        styles.stageTitle,
                        done && { color: Palette.champagne },
                        active && { color: Palette.paper },
                      ]}
                    >
                      {stage.title}
                    </Text>
                    <Text style={styles.stageDetail} numberOfLines={1}>
                      {stage.detail}
                    </Text>
                  </View>
                  <Text
                    style={[
                      styles.stageStatusTag,
                      done && { color: Palette.gold },
                      active && { color: Palette.redText },
                    ]}
                  >
                    {done ? 'Listo' : active ? 'En curso' : 'Pendiente'}
                  </Text>
                </View>

                <View style={styles.stageMiniTrack}>
                  <Animated.View
                    style={[
                      styles.stageMiniFill,
                      done && styles.stageMiniFillDone,
                      { width: stageBarWidth },
                    ]}
                  />
                </View>
              </Animated.View>
            );
          })}
        </View>
      </GlassCard>
    </View>
  );
};

export const PlanErrorScreen: React.FC<{
  message: string;
  onRetry: () => void;
  onFallbackLocal: () => void;
}> = ({ message, onRetry, onFallbackLocal }) => (
  <View style={styles.centeredFull}>
    <GlassCard style={styles.statusCard}>
      <View style={styles.errorIconCircle}>
        <AlertTriangle size={24} color={Palette.redText} />
      </View>
      <Kicker>ERROR AL CREAR EL PLAN</Kicker>
      <EditorialTitle text="No pudimos conectar" accentWord="conectar" size={32} />
      <Text style={styles.statusBody}>{message}</Text>
      <View style={{ width: '100%', gap: 10, marginTop: 8 }}>
        <PrimaryButton
          label="Reintentar generación"
          onPress={onRetry}
          icon={<RefreshCw size={16} color={Palette.paper} />}
        />
        <SecondaryButton label="Generar con motor local ahora" onPress={onFallbackLocal} />
      </View>
    </GlassCard>
  </View>
);

const styles = StyleSheet.create({
  centeredScroll: {
    flexGrow: 1,
    justifyContent: 'center',
    paddingHorizontal: 20,
    paddingVertical: 32,
  },
  centeredFull: {
    flex: 1,
    alignItems: 'center',
    justifyContent: 'center',
    padding: 24,
  },
  authContainer: {
    width: '100%',
    maxWidth: 480,
    alignSelf: 'center',
    gap: 24,
  },
  brandHeader: {
    gap: 10,
  },
  brandIconWrap: {
    width: 44,
    height: 44,
    borderRadius: 14,
    backgroundColor: Palette.burgundy,
    borderWidth: 1,
    borderColor: Palette.redBorderTint,
    alignItems: 'center',
    justifyContent: 'center',
    marginBottom: 4,
  },
  leadCopy: {
    color: Palette.textSecondary,
    fontSize: 15,
    lineHeight: 22,
    fontFamily: Fonts.sans,
  },
  authCard: {
    gap: 16,
  },
  authCardHeader: {
    gap: 4,
  },
  cardHeading: {
    color: Palette.paper,
    fontSize: 20,
    fontWeight: '700',
    fontFamily: Fonts.sans,
  },
  cardSub: {
    color: Palette.textSecondary,
    fontSize: 13,
    lineHeight: 19,
  },
  errorBanner: {
    flexDirection: 'row',
    alignItems: 'center',
    gap: 10,
    backgroundColor: Palette.redTint,
    borderWidth: 1,
    borderColor: Palette.redBorderTint,
    borderRadius: Radii.md,
    padding: 12,
  },
  errorBannerText: {
    flex: 1,
    color: Palette.redText,
    fontSize: 13,
    lineHeight: 18,
  },
  toggleEmailTrigger: {
    minHeight: 44,
    flexDirection: 'row',
    alignItems: 'center',
    justifyContent: 'center',
    gap: 8,
  },
  toggleEmailText: {
    color: Palette.textSecondary,
    fontSize: 14,
    fontWeight: '600',
  },
  formStack: {
    gap: 12,
  },
  inputGroup: {
    gap: 6,
  },
  inputLabel: {
    color: Palette.textSecondary,
    fontSize: 12,
    fontWeight: '600',
  },
  inputRow: {
    minHeight: 48,
    flexDirection: 'row',
    alignItems: 'center',
    gap: 10,
    backgroundColor: Palette.matte,
    borderRadius: Radii.md,
    borderWidth: 1,
    borderColor: Palette.borderStrong,
    paddingHorizontal: 14,
  },
  textInput: {
    flex: 1,
    color: Palette.paper,
    fontSize: 15,
    paddingVertical: 10,
    fontFamily: Fonts.sans,
  },
  tabularInput: {
    fontVariant: ['tabular-nums'],
    fontWeight: '600',
  },
  switchModeBtn: {
    minHeight: 40,
    alignItems: 'center',
    justifyContent: 'center',
  },
  switchModeText: {
    color: Palette.blush,
    fontSize: 13,
    fontWeight: '600',
  },
  dividerRow: {
    flexDirection: 'row',
    alignItems: 'center',
    gap: 10,
  },
  dividerLine: {
    flex: 1,
    height: 1,
    backgroundColor: Palette.borderSubtle,
  },
  dividerText: {
    color: Palette.textTertiary,
    fontSize: 12,
  },
  onboardingWrap: {
    width: '100%',
    maxWidth: 520,
    alignSelf: 'center',
    gap: 24,
  },
  onboardingHeader: {
    gap: 14,
  },
  stepTopRow: {
    flexDirection: 'row',
    alignItems: 'center',
    justifyContent: 'space-between',
  },
  backIconBtn: {
    width: 44,
    height: 44,
    borderRadius: Radii.md,
    backgroundColor: Palette.matte,
    borderWidth: 1,
    borderColor: Palette.borderSubtle,
    alignItems: 'center',
    justifyContent: 'center',
  },
  stepContent: {
    gap: 18,
  },
  stepSub: {
    color: Palette.textSecondary,
    fontSize: 14,
    lineHeight: 20,
  },
  optionsList: {
    gap: 10,
  },
  twoColInputs: {
    flexDirection: 'row',
    gap: 12,
  },
  daysRow: {
    flexDirection: 'row',
    gap: 8,
  },
  dayCountBtn: {
    flex: 1,
    minHeight: 48,
    borderRadius: Radii.md,
    backgroundColor: Palette.matte,
    borderWidth: 1,
    borderColor: Palette.borderSubtle,
    alignItems: 'center',
    justifyContent: 'center',
  },
  dayCountBtnActive: {
    backgroundColor: Palette.burgundy,
    borderColor: Palette.red,
  },
  dayCountText: {
    color: Palette.textSecondary,
    fontSize: 16,
    fontWeight: '700',
    fontVariant: ['tabular-nums'],
  },
  levelRow: {
    flexDirection: 'row',
    gap: 8,
  },
  levelBtn: {
    flex: 1,
    minHeight: 44,
    borderRadius: Radii.md,
    backgroundColor: Palette.matte,
    borderWidth: 1,
    borderColor: Palette.borderSubtle,
    alignItems: 'center',
    justifyContent: 'center',
    paddingHorizontal: 8,
  },
  levelBtnActive: {
    backgroundColor: Palette.burgundy,
    borderColor: Palette.red,
  },
  levelText: {
    color: Palette.textSecondary,
    fontSize: 13,
    fontWeight: '600',
  },
  silentRow: {
    flexDirection: 'row',
    alignItems: 'center',
    gap: 12,
  },
  silentTitle: {
    color: Palette.paper,
    fontSize: 14,
    fontWeight: '600',
  },
  silentSub: {
    color: Palette.textSecondary,
    fontSize: 12,
    lineHeight: 17,
  },
  statusCard: {
    width: '100%',
    maxWidth: 480,
    alignItems: 'center',
    gap: 16,
    padding: 26,
  },
  genSpinnerRing: {
    width: 60,
    height: 60,
    borderRadius: 30,
    backgroundColor: Palette.redTint,
    borderWidth: 1,
    borderColor: Palette.redBorderTint,
    alignItems: 'center',
    justifyContent: 'center',
  },
  genProgressSection: {
    width: '100%',
    gap: 7,
  },
  genProgressHeader: {
    flexDirection: 'row',
    alignItems: 'center',
    justifyContent: 'space-between',
  },
  genProgressLabel: {
    color: Palette.textSecondary,
    fontSize: 12,
    fontWeight: '600',
  },
  genProgressTrack: {
    width: '100%',
    height: 8,
    borderRadius: 4,
    backgroundColor: Palette.surfaceElevated,
    borderWidth: 1,
    borderColor: Palette.borderSubtle,
    overflow: 'hidden',
  },
  genProgressFill: {
    height: '100%',
    backgroundColor: Palette.red,
    borderRadius: 4,
    overflow: 'hidden',
    position: 'relative',
  },
  genProgressSheen: {
    position: 'absolute',
    top: 0,
    bottom: 0,
    width: 48,
    backgroundColor: 'rgba(255, 240, 224, 0.28)',
  },
  genProgressPct: {
    color: Palette.champagne,
    fontSize: 13,
    fontWeight: '700',
    fontVariant: ['tabular-nums'],
    minWidth: 38,
    textAlign: 'right',
  },
  stagesList: {
    width: '100%',
    gap: 8,
    paddingTop: 2,
  },
  stageItemCard: {
    width: '100%',
    backgroundColor: Palette.matte,
    borderRadius: Radii.md,
    borderWidth: 1,
    borderColor: Palette.borderSubtle,
    paddingHorizontal: 12,
    paddingVertical: 10,
    gap: 8,
  },
  stageItemCardActive: {
    backgroundColor: Palette.surfaceElevated,
    borderColor: Palette.redBorderTint,
  },
  stageItemCardDone: {
    borderColor: Palette.goldBorderTint,
  },
  stageTopLine: {
    flexDirection: 'row',
    alignItems: 'center',
    gap: 10,
  },
  stageBadgeIcon: {
    width: 22,
    height: 22,
    borderRadius: 11,
    backgroundColor: Palette.surfaceElevated,
    borderWidth: 1,
    borderColor: Palette.borderStrong,
    alignItems: 'center',
    justifyContent: 'center',
  },
  stageBadgeIconDone: {
    backgroundColor: Palette.gold,
    borderColor: Palette.champagne,
  },
  stageBadgeIconActive: {
    backgroundColor: Palette.red,
    borderColor: Palette.redHi,
  },
  stageStepNum: {
    color: Palette.textTertiary,
    fontSize: 11,
    fontWeight: '700',
    fontVariant: ['tabular-nums'],
  },
  stageTitle: {
    color: Palette.textSecondary,
    fontSize: 13,
    fontWeight: '700',
    fontFamily: Fonts.sans,
  },
  stageDetail: {
    color: Palette.textTertiary,
    fontSize: 11,
    lineHeight: 15,
  },
  stageStatusTag: {
    color: Palette.textTertiary,
    fontSize: 11,
    fontWeight: '700',
  },
  stageMiniTrack: {
    width: '100%',
    height: 4,
    borderRadius: 2,
    backgroundColor: Palette.ink,
    overflow: 'hidden',
  },
  stageMiniFill: {
    height: '100%',
    backgroundColor: Palette.redHi,
    borderRadius: 2,
  },
  stageMiniFillDone: {
    backgroundColor: Palette.gold,
  },
  statusBody: {
    color: Palette.textSecondary,
    fontSize: 14,
    lineHeight: 20,
    textAlign: 'center',
  },
  errorIconCircle: {
    width: 52,
    height: 52,
    borderRadius: 26,
    backgroundColor: Palette.redTint,
    borderWidth: 1,
    borderColor: Palette.redBorderTint,
    alignItems: 'center',
    justifyContent: 'center',
  },
});
