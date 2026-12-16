async function showLocalNotification() {
  if (!('Notification' in window)) {
    return 'Браузер не поддерживает уведомления';
  }

  if (Notification.permission === 'default') {
    await Notification.requestPermission();
  }

  if (Notification.permission !== 'granted') {
    throw new Error('Разрешение на уведомления не получено');
  }

  const registration = await navigator.serviceWorker.register(
    new URL('firebase-messaging-sw.js', document.baseURI)
  );

  await registration.showNotification('Локальное уведомление', {
    body: 'Привет! это тестик, мордашка =^_^=.'
  });

  return 'Локальное уведомление отправлено';
}

async function getPushToken() {
  if (!('Notification' in window)) {
    throw new Error('Уведомления не поддерживаются');
  }

  if (Notification.permission === 'default') {
    await Notification.requestPermission();
  }

  if (Notification.permission !== 'granted') {
    throw new Error('Разрешение на уведомления не получено');
  }

  const registration = await navigator.serviceWorker.register(
    new URL('firebase-messaging-sw.js', document.baseURI)
  );

  const token = await firebase.messaging().getToken({
    vapidKey: vapidKey,
    serviceWorkerRegistration: registration
  });

  if (!token) {
    throw new Error('Не удалось получить FCM-токен');
  }

  return token;
}

window.showLocalNotification = showLocalNotification;
window.getPushToken = getPushToken;