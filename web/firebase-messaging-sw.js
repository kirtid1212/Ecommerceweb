/* =========================================================
   Firebase Messaging Service Worker
   File location: web/firebase-messaging-sw.js
   ========================================================= */

/* Import Firebase scripts (compat version required for SW) */
importScripts("https://www.gstatic.com/firebasejs/10.7.0/firebase-app-compat.js");
importScripts("https://www.gstatic.com/firebasejs/10.7.0/firebase-messaging-compat.js");

/* Firebase configuration
   (Same config as Firebase Web App) */
firebase.initializeApp({
  apiKey: "AIzaSyCkLy-1i2J-x7LYF9Nxe718P0i_qHDhZ7s",
  authDomain: "ecommerce-50fcd.firebaseapp.com",
  projectId: "ecommerce-50fcd",
  storageBucket: "ecommerce-50fcd.firebasestorage.app",
  messagingSenderId: "542999047624",
  appId: "1:542999047624:web:27eaecacc13f1618cae4fd"
});

/* Initialize Firebase Messaging */
const messaging = firebase.messaging();

/* =========================================================
   Handle background notifications
   ========================================================= */
messaging.onBackgroundMessage(function (payload) {
  console.log(
    "[firebase-messaging-sw.js] Background message received:",
    payload
  );

  const notificationTitle =
    payload.notification?.title || "New Notification";

  const notificationOptions = {
    body: payload.notification?.body || "You have a new message",
    icon: "/icons/Icon-192.png",
    badge: "/icons/Icon-192.png",
    data: payload.data || {}
  };

  self.registration.showNotification(
    notificationTitle,
    notificationOptions
  );
});

/* =========================================================
   Handle notification click
   ========================================================= */
self.addEventListener("notificationclick", function (event) {
  event.notification.close();

  const clickAction =
    event.notification.data?.click_action || "/";

  event.waitUntil(
    clients.matchAll({ type: "window", includeUncontrolled: true })
      .then(function (clientList) {
        for (let i = 0; i < clientList.length; i++) {
          const client = clientList[i];
          if (client.url === clickAction && "focus" in client) {
            return client.focus();
          }
        }
        if (clients.openWindow) {
          return clients.openWindow(clickAction);
        }
      })
  );
});