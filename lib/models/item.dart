import 'package:cloud_firestore/cloud_firestore.dart';

class Item {
  final String id;
  final String title;
  final double price;
  final String size;
  final String brand;
  final String condition;
  final String city;
  final List<String> images;
  final String sellerId;
  final String sellerName;
  final DateTime createdAt;
  final bool isSold;

  Item({
    required this.id,
    required this.title,
    required this.price,
    required this.size,
    required this.brand,
    required this.condition,
    required this.city,
    required this.images,
    required this.sellerId,
    required this.sellerName,
    required this.createdAt,
    this.isSold = false,
  });

  factory Item.fromMap(String id, Map<String, dynamic> map) {
    return Item(
      id: id,
      title: map['title']?.toString() ?? 'Sans titre',
      price: double.tryParse(map['price'].toString()) ?? 0.0,
      size: map['size']?.toString() ?? '',
      brand: map['brand']?.toString() ?? '',
      condition: map['condition']?.toString() ?? '',
      city: map['city']?.toString() ?? '',
      images: List<String>.from(map['images'] ?? []),
      sellerId: map['sellerId']?.toString() ?? '',
      sellerName: map['sellerName']?.toString() ?? 'Anonyme',
      createdAt: (map['createdAt'] is Timestamp) 
          ? (map['createdAt'] as Timestamp).toDate() 
          : DateTime.now(),
      isSold: map['isSold'] ?? false,
    );
  }
}
