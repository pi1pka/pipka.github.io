importScripts(
  'https://www.gstatic.com/firebasejs/13.1.0/firebase-app-compat.js'
);

importScripts(
  'https://www.gstatic.com/firebasejs/13.1.0/firebase-messaging-compat.js'
);

firebase.initializeApp({
  apiKey: 'AIzaSyCj2TRvbdB2v5ny-SMgv7xjKLbJpwpbsis',
  authDomain: 'p1pka-11.firebaseapp.com',
  projectId: 'p1pka-11',
  storageBucket: 'p1pka-11.firebasestorage.app',
  messagingSenderId: '879240289141',
  appId: '1:879240289141:web:2d0d55173aac5909d5913c',
  measurementId: 'G-9EN7QHF6C1'
});

const messaging = firebase.messaging();

messaging.onBackgroundMessage((payload) => {
  console.log('Получено фоновое уведомление:', payload);
});