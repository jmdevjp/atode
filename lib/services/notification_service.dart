import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  Future<void> initialize() async {
    const linuxSettings =
        LinuxInitializationSettings(defaultActionName: 'Open');
    const initSettings = InitializationSettings(linux: linuxSettings);
    await _plugin.initialize(initSettings);
  }

  Future<void> showNotification(String todoTitle) async {
    const linuxDetails = LinuxNotificationDetails();
    const details = NotificationDetails(linux: linuxDetails);
    await _plugin.show(
      0,
      '期日が過ぎています',
      todoTitle,
      details,
    );
  }
}
