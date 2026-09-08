import 'package:cloud_firestore/cloud_firestore.dart';

class ServiceModel {
  final String id;
  final String name;
  final String category;
  final double price;
  final int durationMinutes;
  final String description;
  final String imageUrl;
  final bool isActive;

  ServiceModel({
    required this.id,
    required this.name,
    required this.category,
    required this.price,
    required this.durationMinutes,
    this.description = '',
    this.imageUrl = '',
    this.isActive = true,
  });

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'category': category,
      'price': price,
      'durationMinutes': durationMinutes,
      'description': description,
      'imageUrl': imageUrl,
      'isActive': isActive,
      'createdAt': FieldValue.serverTimestamp(),
    };
  }

  factory ServiceModel.fromSnapshot(DocumentSnapshot snap) {
    final map = snap.data() as Map<String, dynamic>;
    return ServiceModel(
      id: snap.id,
      name: map['name'] ?? '',
      category: map['category'] ?? 'Other',
      price: (map['price'] ?? 0).toDouble(),
      durationMinutes: map['durationMinutes'] ?? 30,
      description: map['description'] ?? '',
      imageUrl: map['imageUrl'] ?? '',
      isActive: map['isActive'] ?? true,
    );
  }
}
