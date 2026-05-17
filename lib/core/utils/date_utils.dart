import 'package:intl/intl.dart';

class DateFormatter {
  static String formatDate(DateTime date) {
    return DateFormat('d MMMM yyyy', 'fr_FR').format(date);
  }

  static String formatTime(DateTime time) {
    return DateFormat('HH:mm').format(time);
  }

  static String formatDateTime(DateTime dateTime) {
    return DateFormat('d MMM yyyy à HH:mm', 'fr_FR').format(dateTime);
  }

  static String formatRelativeDate(DateTime date) {
    final now = DateTime.now();
    final difference = date.difference(now);

    if (difference.inDays == 0) {
      return 'Aujourd\'hui';
    } else if (difference.inDays == 1) {
      return 'Demain';
    } else if (difference.inDays == -1) {
      return 'Hier';
    } else if (difference.inDays > 0 && difference.inDays <= 7) {
      return 'Dans ${difference.inDays} jours';
    } else if (difference.inDays < 0 && difference.inDays >= -7) {
      return 'Il y a ${-difference.inDays} jours';
    } else {
      return formatDate(date);
    }
  }

  static String getDaysUntilExam(DateTime examDate) {
    final daysUntil = examDate.difference(DateTime.now()).inDays;
    if (daysUntil <= 0) {
      return 'Aujourd\'hui !';
    } else if (daysUntil == 1) {
      return 'Demain !';
    } else if (daysUntil <= 7) {
      return 'J-$daysUntil';
    } else {
      return 'J-$daysUntil (${formatDate(examDate)})';
    }
  }

  static String formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final hours = twoDigits(duration.inHours);
    final minutes = twoDigits(duration.inMinutes.remainder(60));
    final seconds = twoDigits(duration.inSeconds.remainder(60));
    return '$hours:$minutes:$seconds';
  }
} 