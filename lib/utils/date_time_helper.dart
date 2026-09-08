import 'package:intl/intl.dart';
import 'constants.dart';

class DateTimeHelper {
  /// Returns a list of bookable time slots (e.g. "10:00 AM") for a given day,
  /// based on the parlor's opening/closing hours and slot interval.
  static List<String> generateTimeSlots() {
    final slots = <String>[];
    final now = DateTime.now();
    DateTime cursor = DateTime(
      now.year,
      now.month,
      now.day,
      AppConstants.openingHour,
    );
    final end = DateTime(
      now.year,
      now.month,
      now.day,
      AppConstants.closingHour,
    );

    while (cursor.isBefore(end)) {
      slots.add(DateFormat('h:mm a').format(cursor));
      cursor = cursor.add(
        const Duration(minutes: AppConstants.slotIntervalMinutes),
      );
    }
    return slots;
  }

  static String formatDate(DateTime date) {
    return DateFormat('EEE, d MMM yyyy').format(date);
  }

  static String formatDateShort(DateTime date) {
    return DateFormat('dd/MM/yyyy').format(date);
  }

  static String formatDateTimeForSms(DateTime date, String time) {
    return '${formatDate(date)} at $time';
  }
}
