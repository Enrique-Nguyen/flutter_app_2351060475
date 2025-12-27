import 'package:cloud_firestore/cloud_firestore.dart';
// import '../models/customers.dart';
import '../models/products.dart';
import '../models/orders.dart';

class DataSeeder {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Seed tất cả dữ liệu mẫu
  Future<void> seedAllData() async {
    try {
      // await seedCustomers();
      await seedProducts();
      await seedOrders();
      print('✅ Đã seed tất cả dữ liệu mẫu thành công!');
    } catch (e) {
      print('❌ Lỗi khi seed dữ liệu: $e');
      rethrow;
    }
  }

  // Seed dữ liệu mẫu cho Customers
  // Future<void> seedCustomers() async {
  //   final customers = [
  //     CustomerModel(
  //       customerId: 'customer1',
  //       email: 'nguyen.van.a@example.com',
  //       fullName: 'Nguyễn Văn A',
  //       phoneNumber: '0912345678',
  //       address: '123 Đường Nguyễn Huệ',
  //       city: 'Hồ Chí Minh',
  //       postalCode: '700000',
  //       createdAt: DateTime.now().subtract(Duration(days: 30)),
  //       isActive: true,
  //     ),
  //     CustomerModel(
  //       customerId: 'customer2',
  //       email: 'tran.thi.b@example.com',
  //       fullName: 'Trần Thị B',
  //       phoneNumber: '0987654321',
  //       address: '456 Đường Lê Lợi',
  //       city: 'Hà Nội',
  //       postalCode: '100000',
  //       createdAt: DateTime.now().subtract(Duration(days: 20)),
  //       isActive: true,
  //     ),
  //     CustomerModel(
  //       customerId: 'customer3',
  //       email: 'le.van.c@example.com',
  //       fullName: 'Lê Văn C',
  //       phoneNumber: '0909123456',
  //       address: '789 Đường Trần Hưng Đạo',
  //       city: 'Đà Nẵng',
  //       postalCode: '550000',
  //       createdAt: DateTime.now().subtract(Duration(days: 15)),
  //       isActive: true,
  //     ),
  //     CustomerModel(
  //       customerId: 'customer4',
  //       email: 'pham.thi.d@example.com',
  //       fullName: 'Phạm Thị D',
  //       phoneNumber: '0901234567',
  //       address: '321 Đường Hai Bà Trưng',
  //       city: 'Hồ Chí Minh',
  //       postalCode: '700000',
  //       createdAt: DateTime.now().subtract(Duration(days: 10)),
  //       isActive: false,
  //     ),
  //     CustomerModel(
  //       customerId: 'customer5',
  //       email: 'hoang.van.e@example.com',
  //       fullName: 'Hoàng Văn E',
  //       phoneNumber: '0911111111',
  //       address: '555 Đường Nguyễn Trãi',
  //       city: 'Cần Thơ',
  //       postalCode: '900000',
  //       createdAt: DateTime.now().subtract(Duration(days: 5)),
  //       isActive: true,
  //     ),
  //   ];

  //   for (var customer in customers) {
  //     await _firestore
  //         .collection('customers')
  //         .doc(customer.customerId)
  //         .set(customer.toMap());
  //   }
  //   print('✅ Đã seed ${customers.length} customers');
  // }

  // Seed dữ liệu mẫu cho Products
  Future<void> seedProducts() async {
    final products = [
      ProductModel(
        productId: 'product10',
        name: 'Bàn phím cơ Keychron K2',
        description: 'Bàn phím cơ không dây, switch Gateron Brown',
        price: 2190000,
        category: 'Electronics',
        brand: 'Keychron',
        stock: 0,
        imageUrl: 'https://via.placeholder.com/300x300?text=Keyboard',
        rating: 4.6,
        reviewCount: 178,
        isAvailable: false,
        createdAt: DateTime.now().subtract(Duration(days: 15)),
      ),
      // Thêm sản phẩm 11-18 để đủ 18 products
      ProductModel(
        productId: 'product11',
        name: 'Áo khoác hoodie Uniqlo',
        description: 'Áo khoác nỉ có mũ, chất liệu cotton ấm áp',
        price: 590000,
        category: 'Clothing',
        brand: 'Uniqlo',
        stock: 120,
        imageUrl: 'https://via.placeholder.com/300x300?text=Hoodie',
        rating: 4.4,
        reviewCount: 678,
        isAvailable: true,
        createdAt: DateTime.now().subtract(Duration(days: 12)),
      ),
      ProductModel(
        productId: 'product12',
        name: 'Cà phê hạt Trung Nguyên Legend',
        description: 'Cà phê hạt rang xay 500g, hương vị đậm đà',
        price: 185000,
        category: 'Food',
        brand: 'Trung Nguyên',
        stock: 300,
        imageUrl: 'https://via.placeholder.com/300x300?text=Coffee',
        rating: 4.5,
        reviewCount: 892,
        isAvailable: true,
        createdAt: DateTime.now().subtract(Duration(days: 10)),
      ),
      ProductModel(
        productId: 'product13',
        name: 'Sách "Đắc Nhân Tâm"',
        description: 'Nghệ thuật giao tiếp và ứng xử - Dale Carnegie',
        price: 89000,
        category: 'Books',
        brand: 'NXB Tổng Hợp',
        stock: 250,
        imageUrl: 'https://via.placeholder.com/300x300?text=Book',
        rating: 4.7,
        reviewCount: 2341,
        isAvailable: true,
        createdAt: DateTime.now().subtract(Duration(days: 8)),
      ),
      ProductModel(
        productId: 'product14',
        name: 'iPad Air M2',
        description: 'Máy tính bảng với chip M2, màn hình 11 inch',
        price: 15990000,
        category: 'Electronics',
        brand: 'Apple',
        stock: 25,
        imageUrl: 'https://via.placeholder.com/300x300?text=iPad+Air',
        rating: 4.8,
        reviewCount: 234,
        isAvailable: true,
        createdAt: DateTime.now().subtract(Duration(days: 7)),
      ),
      ProductModel(
        productId: 'product15',
        name: 'Mô hình Gundam RG 1/144',
        description: 'Mô hình lắp ráp Gundam Real Grade tỉ lệ 1/144',
        price: 850000,
        category: 'Toys',
        brand: 'Bandai',
        stock: 60,
        imageUrl: 'https://via.placeholder.com/300x300?text=Gundam',
        rating: 4.9,
        reviewCount: 156,
        isAvailable: true,
        createdAt: DateTime.now().subtract(Duration(days: 6)),
      ),
      ProductModel(
        productId: 'product16',
        name: 'Trà sữa Okinawa 10 gói',
        description: 'Trà sữa Okinawa đường đen, hộp 10 gói tiện lợi',
        price: 125000,
        category: 'Food',
        brand: 'Highland Coffee',
        stock: 180,
        imageUrl: 'https://via.placeholder.com/300x300?text=Milk+Tea',
        rating: 4.2,
        reviewCount: 445,
        isAvailable: true,
        createdAt: DateTime.now().subtract(Duration(days: 5)),
      ),
      ProductModel(
        productId: 'product17',
        name: 'Sách "Thinking, Fast and Slow"',
        description: 'Tư duy nhanh và chậm - Daniel Kahneman',
        price: 215000,
        category: 'Books',
        brand: 'NXB Thế Giới',
        stock: 90,
        imageUrl: 'https://via.placeholder.com/300x300?text=Thinking',
        rating: 4.9,
        reviewCount: 567,
        isAvailable: true,
        createdAt: DateTime.now().subtract(Duration(days: 4)),
      ),
      ProductModel(
        productId: 'product18',
        name: 'Váy dài nữ vintage',
        description: 'Váy dài phong cách vintage, chất liệu voan cao cấp',
        price: 380000,
        category: 'Clothing',
        brand: 'Local Brand',
        stock: 70,
        imageUrl: 'https://via.placeholder.com/300x300?text=Dress',
        rating: 4.3,
        reviewCount: 289,
        isAvailable: true,
        createdAt: DateTime.now().subtract(Duration(days: 3)),
      ),
    ];

    for (var product in products) {
      await _firestore
          .collection('products')
          .doc(product.productId)
          .set(product.toMap());
    }
    print('✅ Đã seed ${products.length} products');
  }

  // Seed dữ liệu mẫu cho Orders
  Future<void> seedOrders() async {
    final orders = [
      // Thêm orders 6-10 để đủ 10 orders với nhiều trạng thái
      OrderModel(
        orderId: 'order6',
        customerId: 'customer2',
        items: [
          OrderItem(
            productId: 'product14',
            productName: 'iPad Air M2',
            quantity: 1,
            price: 15990000,
          ),
          OrderItem(
            productId: 'product11',
            productName: 'Áo khoác hoodie Uniqlo',
            quantity: 2,
            price: 590000,
          ),
        ],
        subtotal: 17170000,
        shippingFee: 0,
        total: 17170000,
        orderDate: DateTime.now().subtract(Duration(days: 7)),
        shippingAddress: '456 Đường Lê Lợi, Hà Nội',
        status: 'delivered',
        paymentMethod: 'bank_transfer',
        paymentStatus: 'paid',
      ),
      OrderModel(
        orderId: 'order7',
        customerId: 'customer3',
        items: [
          OrderItem(
            productId: 'product12',
            productName: 'Cà phê hạt Trung Nguyên Legend',
            quantity: 5,
            price: 185000,
          ),
          OrderItem(
            productId: 'product16',
            productName: 'Trà sữa Okinawa 10 gói',
            quantity: 3,
            price: 125000,
          ),
        ],
        subtotal: 1300000,
        shippingFee: 35000,
        total: 1335000,
        orderDate: DateTime.now().subtract(Duration(days: 4)),
        shippingAddress: '789 Đường Trần Hưng Đạo, Đà Nẵng',
        status: 'shipped',
        paymentMethod: 'card',
        paymentStatus: 'paid',
      ),
      OrderModel(
        orderId: 'order8',
        customerId: 'customer1',
        items: [
          OrderItem(
            productId: 'product9',
            productName: 'Lego Star Wars Millennium Falcon',
            quantity: 1,
            price: 15990000,
          ),
        ],
        subtotal: 15990000,
        shippingFee: 0,
        total: 15990000,
        orderDate: DateTime.now().subtract(Duration(days: 8)),
        shippingAddress: '123 Đường Nguyễn Huệ, Hồ Chí Minh',
        status: 'cancelled',
        paymentMethod: 'card',
        paymentStatus: 'refunded',
      ),
      OrderModel(
        orderId: 'order9',
        customerId: 'customer5',
        items: [
          OrderItem(
            productId: 'product13',
            productName: 'Sách "Đắc Nhân Tâm"',
            quantity: 3,
            price: 89000,
          ),
          OrderItem(
            productId: 'product17',
            productName: 'Sách "Thinking, Fast and Slow"',
            quantity: 2,
            price: 215000,
          ),
          OrderItem(
            productId: 'product7',
            productName: 'Sách "Sapiens"',
            quantity: 1,
            price: 189000,
          ),
        ],
        subtotal: 886000,
        shippingFee: 30000,
        total: 916000,
        orderDate: DateTime.now().subtract(Duration(days: 6)),
        shippingAddress: '555 Đường Nguyễn Trãi, Cần Thơ',
        status: 'confirmed',
        paymentMethod: 'bank_transfer',
        paymentStatus: 'paid',
      ),
      OrderModel(
        orderId: 'order10',
        customerId: 'customer3',
        items: [
          OrderItem(
            productId: 'product15',
            productName: 'Mô hình Gundam RG 1/144',
            quantity: 2,
            price: 850000,
          ),
          OrderItem(
            productId: 'product18',
            productName: 'Váy dài nữ vintage',
            quantity: 1,
            price: 380000,
          ),
        ],
        subtotal: 2080000,
        shippingFee: 40000,
        total: 2120000,
        orderDate: DateTime.now().subtract(Duration(hours: 12)),
        shippingAddress: '789 Đường Trần Hưng Đạo, Đà Nẵng',
        status: 'pending',
        paymentMethod: 'cash',
        paymentStatus: 'pending',
      ),
    ];

    for (var order in orders) {
      await _firestore
          .collection('orders')
          .doc(order.orderId)
          .set(order.toMap());
    }
    print('✅ Đã seed ${orders.length} orders');
  }

  // Xóa tất cả dữ liệu (nếu muốn reset)
  Future<void> clearAllData() async {
    try {
      // Xóa customers
      final customersSnapshot = await _firestore.collection('customers').get();
      for (var doc in customersSnapshot.docs) {
        await doc.reference.delete();
      }

      // Xóa products
      final productsSnapshot = await _firestore.collection('products').get();
      for (var doc in productsSnapshot.docs) {
        await doc.reference.delete();
      }

      // Xóa orders
      final ordersSnapshot = await _firestore.collection('orders').get();
      for (var doc in ordersSnapshot.docs) {
        await doc.reference.delete();
      }

      print('✅ Đã xóa tất cả dữ liệu');
    } catch (e) {
      print('❌ Lỗi khi xóa dữ liệu: $e');
      rethrow;
    }
  }
}
