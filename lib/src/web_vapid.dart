/// Web Push (VAPID) key from Firebase Console → Project settings → Cloud Messaging.
/// Native Android/iOS ignore this file.
const kWebPushVapidKey = String.fromEnvironment('WEB_PUSH_VAPID', defaultValue: '');
