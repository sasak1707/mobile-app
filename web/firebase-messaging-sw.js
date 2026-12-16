importScripts('https://www.gstatic.com/firebasejs/10.7.0/firebase-app-compat.js');
importScripts('https://www.gstatic.com/firebasejs/10.7.0/firebase-messaging-compat.js');

firebase.initializeApp({
      apiKey: "AIzaSyAmfkwhQIm8sh1Xf1g664Ts11CKxq9KyGc",
      authDomain: "sasak-mobile-v2.firebaseapp.com",
      projectId: "sasak-mobile-v2",
      storageBucket: "sasak-mobile-v2.firebasestorage.app",
      messagingSenderId: "531938329565",
      appId: "1:531938329565:web:2a44a66202b956ab332c34",
});

firebase.messaging().onBackgroundMessage((message) => {
  console.log('FCM background message', message.messageId);
});
