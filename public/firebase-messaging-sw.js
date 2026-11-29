/* eslint-disable no-undef */
importScripts('https://www.gstatic.com/firebasejs/11.0.2/firebase-app-compat.js');
importScripts('https://www.gstatic.com/firebasejs/11.0.2/firebase-messaging-compat.js');

firebase.initializeApp({
  apiKey: 'AIzaSyDjmcBHhKkW88o_BNRMWqYWS_0qv_mXTyE',
  authDomain: 'peso-coach.firebaseapp.com',
  projectId: 'peso-coach',
  storageBucket: 'peso-coach.firebasestorage.app',
  messagingSenderId: '705063756119',
  appId: '1:705063756119:web:7be1e360be07e7efab9e12',
});

const messaging = firebase.messaging();

messaging.onBackgroundMessage((payload) => {
  const title = payload?.notification?.title || 'PesoCoach · Tu entrenamiento de hoy';
  const body =
    payload?.notification?.body ||
    'Es hora de entrenar según tu plan semanal. Entra para iniciar tu sesión.';

  self.registration.showNotification(title, {
    body,
    tag: 'pesocoach-daily-workout',
    renotify: true,
    data: payload?.data || { route: 'hoy' },
  });
});

self.addEventListener('notificationclick', (event) => {
  event.notification.close();
  event.waitUntil(
    self.clients.matchAll({ type: 'window', includeUncontrolled: true }).then((clientList) => {
      for (const client of clientList) {
        if ('focus' in client) {
          return client.focus();
        }
      }
      if (self.clients.openWindow) {
        return self.clients.openWindow('/');
      }
      return undefined;
    })
  );
});
