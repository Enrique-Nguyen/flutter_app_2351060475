import 'package:cloud_firestore/cloud_firestore.dart';

class ProductModel {
  final String productId; // Document ID
  final String name;
  final String description;
  final double price;
  final String category; // "Electronics", "Clothing", "Food", "Books", "Toys"
  final String brand;
  final int stock;
  final String imageUrl;
  final double rating; // 0.0 - 5.0
  final int reviewCount;
  final bool isAvailable;
  final DateTime createdAt;

  // Getter for id (alias for productId)
  String? get id => productId;

  ProductModel({
    required this.productId,
    required this.name,
    required this.description,
    required this.price,
    required this.category,
    required this.brand,
    required this.stock,
    required this.imageUrl,
    required this.rating,
    required this.reviewCount,
    required this.isAvailable,
    required this.createdAt,
  });

  // 1. Chuyển từ Firestore Map sang Object (fromMap)
  factory ProductModel.fromMap(Map<String, dynamic> map, String documentId) {
    return ProductModel(
      productId: documentId,
      name: map['name'] ?? '',
      description: map['description'] ?? '',
      // Lưu ý: Firestore đôi khi trả về int cho số chẵn (ví dụ 100 thay vì 100.0)
      // nên cần .toDouble() để tránh crash app
      price: (map['price'] ?? 0).toDouble(),
      category: map['category'] ?? 'General',
      brand: map['brand'] ?? '',
      stock: map['stock'] ?? 0,
      imageUrl: map['imageUrl'] ?? '',
      rating: (map['rating'] ?? 0.0).toDouble(),
      reviewCount: map['reviewCount'] ?? 0,
      isAvailable: map['isAvailable'] ?? false,
      createdAt: map['createdAt'] != null 
          ? (map['createdAt'] as Timestamp).toDate() 
          : DateTime.now(),
    );
  }

  // 2. Chuyển từ Object sang Firestore Map (toMap)
  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'description': description,
      'price': price,
      'category': category,
      'brand': brand,
      'stock': stock,
      'imageUrl': imageUrl,
      'rating': rating,
      'reviewCount': reviewCount,
      'isAvailable': isAvailable,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  // 3. Hàm copyWith (Giúp cập nhật nhanh, ví dụ khi user mua hàng thì giảm stock)
  ProductModel copyWith({
    String? name,
    String? description,
    double? price,
    String? category,
    String? brand,
    int? stock,
    String? imageUrl,
    double? rating,
    int? reviewCount,
    bool? isAvailable,
    DateTime? createdAt,
  }) {
    return ProductModel(
      productId: this.productId,
      name: name ?? this.name,
      description: description ?? this.description,
      price: price ?? this.price,
      category: category ?? this.category,
      brand: brand ?? this.brand,
      stock: stock ?? this.stock,
      imageUrl: imageUrl ?? this.imageUrl,
      rating: rating ?? this.rating,
      reviewCount: reviewCount ?? this.reviewCount,
      isAvailable: isAvailable ?? this.isAvailable,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}