import 'package:cloud_firestore/cloud_firestore.dart';
import '../utils/constants.dart';

/// One selected item inside an appointment - either a single service or a deal.
class BookedItem {
  final String itemId;
  final String type; // 'service' or 'deal'
  final String name;
  final double price;

  BookedItem({
    required this.itemId,
    required this.type,
    required this.name,
    required this.price,
  });

  Map<String, dynamic> toMap() => {
        'itemId': itemId,
        'type': type,
        'name': name,
        'price': price,
      };

  factory BookedItem.fromMap(Map<String, dynamic> map) => BookedItem(
        itemId: map['itemId'] ?? '',
        type: map['type'] ?? 'service',
        name: map['name'] ?? '',
        price: (map['price'] ?? 0).toDouble(),
      );
}

class AppointmentModel {
  final String id;
  final String customerId;
  final String customerName;
  final String customerPhone; // number the confirmation SMS is sent to
  final List<BookedItem> items;
  final double totalPrice;
  final DateTime appointmentDate;
  final String appointmentTime; // e.g. "2:30 PM"
  final String status;
  final String notes;
  final DateTime createdAt;
  final DateTime? confirmedAt;

  AppointmentModel({
    required this.id,
    required this.customerId,
    required this.customerName,
    required this.customerPhone,
    required this.items,
    required this.totalPrice,
    required this.appointmentDate,
    required this.appointmentTime,
    this.status = AppConstants.statusPending,
    this.notes = '',
    DateTime? createdAt,
    this.confirmedAt,
  }) : createdAt = createdAt ?? DateTime.now();

  Map<String, dynamic> toMap() {
    return {
      'customerId': customerId,
      'customerName': customerName,
      'customerPhone': customerPhone,
      'items': items.map((e) => e.toMap()).toList(),
      'totalPrice': totalPrice,
      'appointmentDate': Timestamp.fromDate(appointmentDate),
      'appointmentTime': appointmentTime,
      'status': status,
      'notes': notes,
      'createdAt': FieldValue.serverTimestamp(),
      'confirmedAt': confirmedAt == null ? null : Timestamp.fromDate(confirmedAt!),
    };
  }

  factory AppointmentModel.fromSnapshot(DocumentSnapshot snap) {
    final map = snap.data() as Map<String, dynamic>;
    return AppointmentModel(
      id: snap.id,
      customerId: map['customerId'] ?? '',
      customerName: map['customerName'] ?? '',
      customerPhone: map['customerPhone'] ?? '',
      items: (map['items'] as List<dynamic>? ?? [])
          .map((e) => BookedItem.fromMap(e as Map<String, dynamic>))
          .toList(),
      totalPrice: (map['totalPrice'] ?? 0).toDouble(),
      appointmentDate: (map['appointmentDate'] as Timestamp).toDate(),
      appointmentTime: map['appointmentTime'] ?? '',
      status: map['status'] ?? AppConstants.statusPending,
      notes: map['notes'] ?? '',
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      confirmedAt: (map['confirmedAt'] as Timestamp?)?.toDate(),
    );
  }
}
