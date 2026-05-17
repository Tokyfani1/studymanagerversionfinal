import 'package:flutter/services.dart';

class AlarmService {
  static const _channel = MethodChannel('com.study_manager.app/alarm');

  static Future<void> scheduleAlarm({
    required int taskId,
    required String title,
    required String subject,
    required int hour,
    required int minute,
    required int day,
    required int month,
    required int year,
  }) async {
    try {
      await _channel.invokeMethod('scheduleAlarm', {
        'taskId': taskId,
        'title': title,
        'subject': subject,
        'hour': hour,
        'minute': minute,
        'day': day,
        'month': month,
        'year': year,
      });
    } catch (e) {
      print('Erreur alarme: $e');
    }
  }

  static Future<void> cancelAlarm(int taskId) async {
    try {
      await _channel.invokeMethod('cancelAlarm', {'taskId': taskId});
    } catch (e) {
      print('Erreur annulation: $e');
    }
  }
}