importScripts('https://www.gstatic.com/firebasejs/10.13.2/firebase-app-compat.js');
importScripts('https://www.gstatic.com/firebasejs/10.13.2/firebase-messaging-compat.js');

firebase.initializeApp({
  apiKey: 'AIzaSyCmyW509b36l2uxu2DPprlk1lKFbJpieJs',
  authDomain: 'prtrack-benefit.firebaseapp.com',
  projectId: 'prtrack-benefit',
  storageBucket: 'prtrack-benefit.firebasestorage.app',
  messagingSenderId: '643836943331',
  appId: '1:643836943331:web:9ebf04cc824c53850f5ed6',
});

firebase.messaging();
