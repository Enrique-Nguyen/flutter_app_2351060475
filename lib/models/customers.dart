import 'package:cloud_firestore/cloud_firestore.dart';

class CustomerModel {
  final String customerId; // Document ID
  final String email;
  final String fullName;
  final String phoneNumber;
  final String address;
  final String city;
  final String postalCode;
  final DateTime createdAt;
  final bool isActive;

  // Getter for id (alias for customerId)
  String? get id => customerId;

  CustomerModel({
    required this.customerId,
    required this.email,
    required this.fullName,
    required this.phoneNumber,
    required this.address,
    required this.city,
    required this.postalCode,
    required this.createdAt,
    required this.isActive,
  });

  // 1. Chuyển từ Firestore Map sang Object (fromMap)
  factory CustomerModel.fromMap(Map<String, dynamic> map, String documentId) {
    return CustomerModel(
      customerId: documentId, // Lấy ID trực tiếp từ Document Snapshot
      email: map['email'] ?? '',
      fullName: map['fullName'] ?? '',
      phoneNumber: map['phoneNumber'] ?? '',
      address: map['address'] ?? '',
      city: map['city'] ?? '',
      postalCode: map['postalCode'] ?? '',
      // Xử lý Timestamp: Kiểm tra null trước khi convert sang DateTime
      createdAt: map['createdAt'] != null 
          ? (map['createdAt'] as Timestamp).toDate() 
          : DateTime.now(), 
      // Mặc định là false nếu không có dữ liệu
      isActive: map['isActive'] ?? false, 
    );
  }

  // 2. Chuyển từ Object sang Firestore Map (toMap)
  Map<String, dynamic> toMap() {
    return {
      'email': email,
      'fullName': fullName,
      'phoneNumber': phoneNumber,
      'address': address,
      'city': city,
      'postalCode': postalCode,
      'createdAt': Timestamp.fromDate(createdAt), // Convert DateTime về Timestamp
      'isActive': isActive,
    };
  }
  
  // 3. Hàm copyWith (Tùy chọn: giúp cập nhật 1 vài trường mà không cần tạo object mới từ đầu)
  CustomerModel copyWith({
    String? email,
    String? fullName,
    String? phoneNumber,
    String? address,
    String? city,
    String? postalCode,
    DateTime? createdAt,
    bool? isActive,
  }) {
    return CustomerModel(
      customerId: this.customerId,
      email: email ?? this.email,
      fullName: fullName ?? this.fullName,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      address: address ?? this.address,
      city: city ?? this.city,
      postalCode: postalCode ?? this.postalCode,
      createdAt: createdAt ?? this.createdAt,
      isActive: isActive ?? this.isActive,
    );
  }
}