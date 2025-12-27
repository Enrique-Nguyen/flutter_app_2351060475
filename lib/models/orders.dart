import 'package:cloud_firestore/cloud_firestore.dart';

// 1. Class phụ để xử lý từng sản phẩm trong giỏ hàng (items)
class OrderItem {
  final String productId;
  final String productName;
  final int quantity;
  final double price; // Giá tại thời điểm đặt

  OrderItem({
    required this.productId,
    required this.productName,
    required this.quantity,
    required this.price,
  });

  // Convert từ Map (trong Firestore) sang Object
  factory OrderItem.fromMap(Map<String, dynamic> map) {
    return OrderItem(
      productId: map['productId'] ?? '',
      productName: map['productName'] ?? '',
      quantity: map['quantity'] ?? 0,
      price: (map['price'] ?? 0).toDouble(),
    );
  }

  // Convert từ Object sang Map (để lưu lên Firestore)
  Map<String, dynamic> toMap() {
    return {
      'productId': productId,
      'productName': productName,
      'quantity': quantity,
      'price': price,
    };
  }
}

// 2. Class chính OrderModel
class OrderModel {
  final String orderId; // Document ID
  final String customerId;
  final List<OrderItem> items; // Danh sách sản phẩm
  final double subtotal;
  final double shippingFee;
  final double total;
  final DateTime orderDate;
  final String shippingAddress;
  final String status; // "pending", "confirmed", "shipped", etc.
  final String paymentMethod; // "cash", "card", "bank_transfer"
  final String paymentStatus; // "pending", "paid", "failed"
  final String? notes; // Nullable

  OrderModel({
    required this.orderId,
    required this.customerId,
    required this.items,
    required this.subtotal,
    required this.shippingFee,
    required this.total,
    required this.orderDate,
    required this.shippingAddress,
    required this.status,
    required this.paymentMethod,
    required this.paymentStatus,
    this.notes,
  });

  factory OrderModel.fromMap(Map<String, dynamic> map, String documentId) {
    return OrderModel(
      orderId: documentId,
      customerId: map['customerId'] ?? '',
      // Xử lý mảng items: Map từng phần tử trong List dynamic thành OrderItem
      items: (map['items'] as List<dynamic>?)
              ?.map((item) => OrderItem.fromMap(item as Map<String, dynamic>))
              .toList() ??
          [],
      subtotal: (map['subtotal'] ?? 0).toDouble(),
      shippingFee: (map['shippingFee'] ?? 0).toDouble(),
      total: (map['total'] ?? 0).toDouble(),
      orderDate: map['orderDate'] != null
          ? (map['orderDate'] as Timestamp).toDate()
          : DateTime.now(),
      shippingAddress: map['shippingAddress'] ?? '',
      status: map['status'] ?? 'pending',
      paymentMethod: map['paymentMethod'] ?? 'cash',
      paymentStatus: map['paymentStatus'] ?? 'pending',
      notes: map['notes'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'customerId': customerId,
      // Convert list các object OrderItem thành list Map để Firestore hiểu
      'items': items.map((item) => item.toMap()).toList(),
      'subtotal': subtotal,
      'shippingFee': shippingFee,
      'total': total,
      'orderDate': Timestamp.fromDate(orderDate),
      'shippingAddress': shippingAddress,
      'status': status,
      'paymentMethod': paymentMethod,
      'paymentStatus': paymentStatus,
      'notes': notes,
    };
  }
}