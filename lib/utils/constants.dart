import 'package:flutter/material.dart';

/// Central place for colors, text styles and fixed values used across the app.
class AppColors {
  static const Color primary = Color(0xFFD81B60); // deep pink
  static const Color primaryDark = Color(0xFFA00037);
  static const Color secondary = Color(0xFFFFC107); // gold accent
  static const Color background = Color(0xFFFFF8FA);
  static const Color cardBackground = Colors.white;
  static const Color textDark = Color(0xFF2E2E2E);
  static const Color textLight = Color(0xFF8A8A8A);
  static const Color success = Color(0xFF2E7D32);
  static const Color pending = Color(0xFFF57C00);
  static const Color cancelled = Color(0xFFC62828);
}

class AppConstants {
  static const String usersCollection = 'users';
  static const String servicesCollection = 'services';
  static const String dealsCollection = 'deals';
  static const String appointmentsCollection = 'appointments';

  static const String roleCustomer = 'customer';
  static const String roleAdmin = 'admin';

  static const String statusPending = 'pending';
  static const String statusConfirmed = 'confirmed';
  static const String statusCancelled = 'cancelled';
  static const String statusCompleted = 'completed';

  // Business working hours used to generate bookable time slots.
  static const int openingHour = 10; // 10 AM
  static const int closingHour = 20; // 8 PM
  static const int slotIntervalMinutes = 30;

  static const List<String> serviceCategories = [
    'Hair',
    'Nails',
    'Skin & Facial',
    'Makeup',
    'Bridal',
    'Massage & Spa',
    'Other',
  ];
}
