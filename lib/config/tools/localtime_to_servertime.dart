import 'package:flutter/material.dart';

class LocaltimeToServertime {
  static String localToUTC(DateTime selectedDate, TimeOfDay selectedTime) {
    final localDateTime = DateTime(
      selectedDate.year,
      selectedDate.month,
      selectedDate.day,
      selectedTime.hour,
      selectedTime.minute,
    );
    return localDateTime.toUtc().toIso8601String();
  }
}
