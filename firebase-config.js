// AK ELECTRICAL WORKS Firebase Web App configuration.
// This is the public client config for the website; never add service-account keys here.
window.AK_FIREBASE_CONFIG = {
  apiKey: "AIzaSyBII2dQi5A4zBr813SXCaEbEEj3l5WMRNs",
  authDomain: "ak-electrical-works.firebaseapp.com",
  projectId: "ak-electrical-works",
  storageBucket: "ak-electrical-works.firebasestorage.app",
  messagingSenderId: "43526682078",
  appId: "1:43526682078:web:20474c501cb87262e7994f",
  measurementId: "G-DM6DNCEKSB"
};

// The site uses Firebase's compat SDK scripts (loaded before this file).
if (window.firebase && !firebase.apps.length) {
  firebase.initializeApp(window.AK_FIREBASE_CONFIG);
}
