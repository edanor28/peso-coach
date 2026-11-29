import {
  doc,
  onSnapshot,
  setDoc,
  Unsubscribe,
} from 'firebase/firestore';
import {
  getMessaging,
  getToken,
  isSupported,
  onMessage,
  Messaging,
} from 'firebase/messaging';
import {
  DailyWorkout,
  ForegroundPushMessage,
  NotificationPermissionStatus,
  NotificationSettings,
  WorkoutPlan,
} from '../types/models';
import { getCurrentDayId } from '../data/mockData';
import { app, db, handleFirestoreError, OperationType } from './firebase';

const NOTIFICATION_STORAGE_KEY = 'pesocoach_fcm_notification_settings_v1';
const NOTIFICATION_DOC_ID = 'dailyReminder';
const TIME_REGEX = /^([01][0-9]|2[0-3]):[0-5][0-9]$/;
const DATE_KEY_REGEX = /^[0-9]{4}-[0-9]{2}-[0-9]{2}$/;

let messagingPromise: Promise<Messaging | null> | null = null;

async function getMessagingInstance(): Promise<Messaging | null> {
  if (typeof window === 'undefined') return null;
  if (!messagingPromise) {
    messagingPromise = isSupported()
      .then((supported) => (supported ? getMessaging(app) : null))
      .catch(() => null);
  }
  return messagingPromise;
}

export function detectLocalTimezone(): string {
  try {
    return Intl.DateTimeFormat().resolvedOptions().timeZone || 'Europe/Madrid';
  } catch {
    return 'Europe/Madrid';
  }
}

export function getBrowserNotificationPermission(): NotificationPermissionStatus {
  if (typeof window === 'undefined' || !('Notification' in window)) {
    return 'unsupported';
  }
  const perm = Notification.permission;
  if (perm === 'granted' || perm === 'denied' || perm === 'default') {
    return perm;
  }
  return 'default';
}

export function createDefaultNotificationSettings(): NotificationSettings {
  return {
    enabled: false,
    reminderTime: '18:30',
    timezone: detectLocalTimezone(),
    trainingDaysOnly: true,
    permissionStatus: getBrowserNotificationPermission(),
    updatedAt: new Date().toISOString(),
  };
}

export function sanitizeReminderTime(timeStr: string): string {
  const trimmed = (timeStr || '').trim();
  if (TIME_REGEX.test(trimmed)) return trimmed;
  return '18:30';
}

export function buildFirestoreNotificationPayload(
  settings: NotificationSettings
): Record<string, unknown> {
  const payload: Record<string, unknown> = {
    enabled: Boolean(settings.enabled),
    reminderTime: sanitizeReminderTime(settings.reminderTime),
    timezone: (settings.timezone || detectLocalTimezone()).slice(0, 80),
    trainingDaysOnly: Boolean(settings.trainingDaysOnly),
    permissionStatus:
      settings.permissionStatus === 'granted' ||
      settings.permissionStatus === 'denied' ||
      settings.permissionStatus === 'unsupported'
        ? settings.permissionStatus
        : 'default',
    updatedAt: new Date().toISOString(),
  };

  if (settings.fcmToken && settings.fcmToken.trim().length > 0) {
    payload.fcmToken = settings.fcmToken.trim().slice(0, 512);
  }
  if (settings.lastNotifiedDate && DATE_KEY_REGEX.test(settings.lastNotifiedDate)) {
    payload.lastNotifiedDate = settings.lastNotifiedDate;
  }

  return payload;
}

export function loadLocalNotificationSettings(): NotificationSettings {
  try {
    if (typeof window === 'undefined') return createDefaultNotificationSettings();
    const raw = window.localStorage.getItem(NOTIFICATION_STORAGE_KEY);
    if (!raw) return createDefaultNotificationSettings();
    const parsed = JSON.parse(raw) as Partial<NotificationSettings>;
    return {
      ...createDefaultNotificationSettings(),
      ...parsed,
      reminderTime: sanitizeReminderTime(parsed.reminderTime || '18:30'),
      permissionStatus: getBrowserNotificationPermission(),
    };
  } catch {
    return createDefaultNotificationSettings();
  }
}

export function saveLocalNotificationSettings(settings: NotificationSettings): void {
  try {
    if (typeof window !== 'undefined') {
      window.localStorage.setItem(NOTIFICATION_STORAGE_KEY, JSON.stringify(settings));
    }
  } catch {
    // ignore storage quota failures
  }
}

export async function saveNotificationSettingsToFirestore(
  uid: string,
  settings: NotificationSettings
): Promise<void> {
  saveLocalNotificationSettings(settings);
  const path = `users/${uid}/notificationSettings/${NOTIFICATION_DOC_ID}`;
  try {
    await setDoc(
      doc(db, 'users', uid, 'notificationSettings', NOTIFICATION_DOC_ID),
      buildFirestoreNotificationPayload(settings)
    );
  } catch (err) {
    handleFirestoreError(err, OperationType.WRITE, path);
  }
}

export function subscribeToNotificationSettings(
  uid: string,
  onData: (settings: NotificationSettings | null) => void,
  onError: (error: Error) => void
): Unsubscribe {
  const path = `users/${uid}/notificationSettings/${NOTIFICATION_DOC_ID}`;
  return onSnapshot(
    doc(db, 'users', uid, 'notificationSettings', NOTIFICATION_DOC_ID),
    (snap) => {
      if (!snap.exists()) {
        onData(null);
        return;
      }
      const data = snap.data() as Partial<NotificationSettings>;
      const merged: NotificationSettings = {
        ...createDefaultNotificationSettings(),
        ...data,
        reminderTime: sanitizeReminderTime(data.reminderTime || '18:30'),
        permissionStatus: getBrowserNotificationPermission(),
      };
      saveLocalNotificationSettings(merged);
      onData(merged);
    },
    (err) => {
      try {
        handleFirestoreError(err, OperationType.GET, path);
      } catch (wrapped) {
        onError(wrapped instanceof Error ? wrapped : new Error(String(wrapped)));
      }
    }
  );
}

export interface FcmRegistrationResult {
  permission: NotificationPermissionStatus;
  token: string | null;
  statusMessage: string;
}

export async function registerFcmPushNotifications(): Promise<FcmRegistrationResult> {
  if (typeof window === 'undefined' || !('Notification' in window)) {
    return {
      permission: 'unsupported',
      token: null,
      statusMessage: 'Este navegador no soporta notificaciones push nativas. Usaremos avisos dentro de la app.',
    };
  }

  let permission: NotificationPermission = Notification.permission;
  if (permission === 'default') {
    try {
      permission = await Notification.requestPermission();
    } catch {
      permission = Notification.permission;
    }
  }

  if (permission !== 'granted') {
    return {
      permission: permission === 'denied' ? 'denied' : 'default',
      token: null,
      statusMessage:
        permission === 'denied'
          ? 'Permiso bloqueado en el navegador. Habilita notificaciones para este sitio en la configuración.'
          : 'Permiso pendiente. Acepta las notificaciones para recibir tus avisos diarios.',
    };
  }

  let swRegistration: ServiceWorkerRegistration | undefined;
  if ('serviceWorker' in navigator) {
    try {
      swRegistration = await navigator.serviceWorker.register('/firebase-messaging-sw.js');
    } catch (swErr) {
      console.warn('[PesoCoach FCM] No se pudo registrar firebase-messaging-sw.js:', swErr);
    }
  }

  const messaging = await getMessagingInstance();
  if (!messaging) {
    return {
      permission: 'granted',
      token: null,
      statusMessage: 'Permiso concedido. Recordatorios locales activos (FCM requiere HTTPS/navegador compatible).',
    };
  }

  const metaEnv = (import.meta as ImportMeta & { env?: Record<string, string | undefined> }).env;
  const vapidKey = metaEnv?.VITE_FIREBASE_VAPID_KEY;

  try {
    const token = await getToken(messaging, {
      serviceWorkerRegistration: swRegistration,
      ...(vapidKey ? { vapidKey } : {}),
    });

    if (token) {
      return {
        permission: 'granted',
        token,
        statusMessage: 'Firebase Cloud Messaging conectado y sincronizado con tu cuenta.',
      };
    }

    return {
      permission: 'granted',
      token: null,
      statusMessage: 'Notificaciones activadas en este dispositivo.',
    };
  } catch (err) {
    console.warn('[PesoCoach FCM] Token Web Push no obtenido (configura VITE_FIREBASE_VAPID_KEY para envío en segundo plano):', err);
    return {
      permission: 'granted',
      token: null,
      statusMessage:
        'Notificaciones del navegador activadas. Añade VITE_FIREBASE_VAPID_KEY para recibir push con la app cerrada.',
    };
  }
}

export async function subscribeForegroundFcmMessages(
  onReceive: (msg: ForegroundPushMessage) => void
): Promise<() => void> {
  const messaging = await getMessagingInstance();
  if (!messaging) return () => {};

  return onMessage(messaging, (payload) => {
    const title =
      payload.notification?.title || 'PesoCoach · Hora de entrenar';
    const body =
      payload.notification?.body ||
      'Tienes una sesión programada en tu plan de hoy.';
    onReceive({
      id: `fcm_${Date.now().toString(36)}`,
      title,
      body,
      workoutId: payload.data?.workoutId,
      receivedAt: new Date().toISOString(),
    });
  });
}

export async function showWorkoutBrowserNotification(
  title: string,
  body: string
): Promise<boolean> {
  if (typeof window === 'undefined' || !('Notification' in window)) {
    return false;
  }
  if (Notification.permission !== 'granted') {
    return false;
  }

  try {
    if ('serviceWorker' in navigator) {
      const reg = await navigator.serviceWorker.getRegistration('/firebase-messaging-sw.js');
      if (reg && typeof reg.showNotification === 'function') {
        await reg.showNotification(title, {
          body,
          tag: 'pesocoach-daily-workout',
        });
        return true;
      }
    }
    new Notification(title, { body, tag: 'pesocoach-daily-workout' });
    return true;
  } catch {
    return false;
  }
}

export function getTodayPendingWorkout(plan: WorkoutPlan): DailyWorkout | null {
  const todayId = getCurrentDayId();
  const today = plan.days.find((d) => d.id === todayId) ?? plan.days.find((d) => d.status === 'Hoy');
  if (!today) return null;
  if (today.status === 'Descanso' || today.status === 'Hecho' || today.exercises.length === 0) {
    return null;
  }
  return today;
}

export function buildNextReminderPreview(
  plan: WorkoutPlan,
  settings: NotificationSettings
): { headline: string; detail: string; targetWorkout: DailyWorkout | null } {
  const todayId = getCurrentDayId();
  const todayIndex = Math.max(
    0,
    plan.days.findIndex((d) => d.id === todayId)
  );
  const today = plan.days[todayIndex];

  const isTodayTraining =
    today && today.status !== 'Descanso' && today.exercises.length > 0;

  if (isTodayTraining && today.status !== 'Hecho') {
    return {
      headline: `Hoy · ${settings.reminderTime}`,
      detail: `${today.title} (${today.targetMinutes} min · ${today.exercises.length} ejercicios)`,
      targetWorkout: today,
    };
  }

  if (!settings.trainingDaysOnly) {
    return {
      headline: `Hoy · ${settings.reminderTime}`,
      detail:
        today?.status === 'Hecho'
          ? 'Sesión de hoy completada · Recordatorio de seguimiento diario'
          : 'Día de descanso activo · Recordatorio de recuperación',
      targetWorkout: null,
    };
  }

  // Find next upcoming training day in the weekly plan
  for (let offset = 1; offset <= plan.days.length; offset++) {
    const candidate = plan.days[(todayIndex + offset) % plan.days.length];
    if (candidate && candidate.status !== 'Descanso' && candidate.exercises.length > 0) {
      return {
        headline: `${candidate.dayOfWeekName} · ${settings.reminderTime}`,
        detail: `${candidate.title} (${candidate.targetMinutes} min)`,
        targetWorkout: candidate,
      };
    }
  }

  return {
    headline: `Diario · ${settings.reminderTime}`,
    detail: 'Sin sesiones pendientes en el plan actual',
    targetWorkout: null,
  };
}
