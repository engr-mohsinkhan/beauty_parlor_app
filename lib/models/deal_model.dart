import 'package:cloud_firestore/cloud_firestore.dart';

class DealModel {
  final String id;
  final String name;
  final List<String> serviceIds;
  final List<String> serviceNames; // denormalized for easy display
  final double originalPrice;
  final double dealPrice;
  final String description;
  final String imageUrl;
  final bool isActive;

  DealModel({
    required this.id,
    required this.name,
    required this.serviceIds,
    required this.serviceNames,
    required this.originalPrice,
    required this.dealPrice,
    this.description = '',
    this.imageUrl = '',
    this.isActive = true,
  });

  double get discountPercent =>
      originalPrice == 0 ? 0 : ((originalPrice - dealPrice) / originalPrice) * 100;

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'serviceIds': serviceIds,
      'serviceNames': serviceNames,
      'originalPrice': originalPrice,
      'dealPrice': dealPrice,
      'description': description,
      'imageUrl': imageUrl,
      'isActive': isActive,
      'createdAt': FieldValue.serverTimestamp(),
    };
  }

  factory DealModel.fromSnapshot(DocumentSnapshot snap) {
    final map = snap.data() as Map<String, dynamic>;
    return DealModel(
      id: snap.id,
      name: map['name'] ?? '',
      serviceIds: List<String>.from(map['serviceIds'] ?? []),
      serviceNames: List<String>.from(map['serviceNames'] ?? []),
      originalPrice: (map['originalPrice'] ?? 0).toDouble(),
      dealPrice: (map['dealPrice'] ?? 0).toDouble(),
      description: map['description'] ?? '',
      imageUrl: map['imageUrl'] ?? '',
      isActive: map['isActive'] ?? true,
    );
  }
}
