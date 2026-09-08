import 'package:cloud_firestore/cloud_firestore.dart';
import '../utils/constants.dart';

class AppUser {
  final String uid;
  final String name;
  final String phone; // e.g. 03001234567 - used for SMS confirmation
  final String email;
  final String role; // 'customer' or 'admin'
  final DateTime createdAt;

  AppUser({
    required this.uid,
    required this.name,
    required this.phone,
    required this.email,
    this.role = AppConstants.roleCustomer,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'name': name,
      'phone': phone,
      'email': email,
      'role': role,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  factory AppUser.fromMap(Map<String, dynamic> map) {
    return AppUser(
      uid: map['uid'] ?? '',
      name: map['name'] ?? '',
      phone: map['phone'] ?? '',
      email: map['email'] ?? '',
      role: map['role'] ?? AppConstants.roleCustomer,
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  factory AppUser.fromSnapshot(DocumentSnapshot snap) {
    return AppUser.fromMap(snap.data() as Map<String, dynamic>);
  }

  bool get isAdmin => role == AppConstants.roleAdmin;
}
