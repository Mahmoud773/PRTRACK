import 'package:web/web.dart' as web;

void showWebNotification(String title, String body) {
  if (web.Notification.permission != 'granted') return;
  web.Notification(title, web.NotificationOptions(body: body));
}
