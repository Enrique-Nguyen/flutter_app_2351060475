import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/orders.dart';
import '../models/products.dart';

/// Repository Pattern cho Order
/// Xử lý tất cả các thao tác CRUD với Firestore cho Order
class OrderRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  
  // Collection references
  CollectionReference get _ordersCollection => 
      _firestore.collection('orders');
  
  CollectionReference get _productsCollection => 
      _firestore.collection('products');

  // ==================== 1. ĐẶT HÀNG (CREATE ORDER) ====================
  /// Tạo đơn hàng mới với đầy đủ validation và cập nhật stock
  /// 
  /// [customerId] - ID của customer đặt hàng
  /// [items] - Danh sách sản phẩm trong đơn
  /// [shippingAddress] - Địa chỉ giao hàng
  /// [paymentMethod] - Phương thức thanh toán (cash, card, bank_transfer)
  /// [notes] - Ghi chú (optional)
  /// 
  /// Returns: ID của order vừa tạo
  /// Throws: Exception nếu validation thất bại
  Future<String> createOrder({
    required String customerId,
    required List<OrderItem> items,
    required String shippingAddress,
    String? shippingCity,
    double? shippingFee,
    required String paymentMethod,
    String? notes,
  }) async {
    try {
      // ===== BƯỚC 1: Validate items không rỗng =====
      if (items.isEmpty) {
        throw Exception('Đơn hàng phải có ít nhất 1 sản phẩm');
      }

      // ===== BƯỚC 2: Kiểm tra stock đủ cho tất cả items =====
      List<ProductModel> products = [];
      for (var item in items) {
        // Lấy thông tin product
        DocumentSnapshot productDoc = await _productsCollection
            .doc(item.productId)
            .get();
        
        if (!productDoc.exists) {
          throw Exception('Sản phẩm ${item.productName} không tồn tại');
        }

        ProductModel product = ProductModel.fromMap(
          productDoc.data() as Map<String, dynamic>,
          productDoc.id,
        );

        // Validate stock >= quantity
        if (product.stock < item.quantity) {
          throw Exception(
            'Sản phẩm "${product.name}" không đủ hàng. '
            'Còn lại: ${product.stock}, yêu cầu: ${item.quantity}'
          );
        }

        // Validate product có sẵn
        if (!product.isAvailable) {
          throw Exception('Sản phẩm "${product.name}" hiện không khả dụng');
        }

        products.add(product);
      }

      // ===== BƯỚC 3: Tính toán subtotal, shippingFee, total =====
      double subtotal = 0;
      for (var item in items) {
        subtotal += item.price * item.quantity;
      }

      // Logic tính phí ship (có thể tùy chỉnh)
      double calculatedShippingFee = shippingFee ?? _calculateShippingFee(subtotal);
      double total = subtotal + calculatedShippingFee;

      // ===== BƯỚC 4: Tạo order với status = "pending" =====
      OrderModel newOrder = OrderModel(
        orderId: '', // Sẽ được Firestore tạo tự động
        customerId: customerId,
        items: items,
        subtotal: subtotal,
        shippingFee: calculatedShippingFee,
        total: total,
        orderDate: DateTime.now(),
        shippingAddress: shippingAddress,
        status: 'pending',
        paymentMethod: paymentMethod,
        paymentStatus: 'pending',
        notes: notes,
      );

      // ===== BƯỚC 5: Sử dụng Transaction để đảm bảo tính nhất quán =====
      String orderId = '';
      
      await _firestore.runTransaction((transaction) async {
        // Tạo order
        DocumentReference orderRef = _ordersCollection.doc();
        orderId = orderRef.id;
        
        transaction.set(orderRef, newOrder.toMap());

        // Giảm stock của từng product
        for (int i = 0; i < items.length; i++) {
          DocumentReference productRef = _productsCollection
              .doc(items[i].productId);
          
          int newStock = products[i].stock - items[i].quantity;
          
          // Cập nhật stock và isAvailable
          transaction.update(productRef, {
            'stock': newStock,
            'isAvailable': newStock > 0,
          });
        }
      });

      print('✅ Đã tạo order thành công: $orderId');
      return orderId;
      
    } catch (e) {
      print('❌ Lỗi khi tạo order: $e');
      rethrow;
    }
  }

  /// Tính phí ship dựa trên subtotal
  /// 
  /// Logic: 
  /// - Miễn phí ship nếu đơn >= 500k
  /// - 50k nếu đơn >= 200k
  /// - 30k nếu đơn < 200k
  double _calculateShippingFee(double subtotal) {
    if (subtotal >= 500000) {
      return 0; // Miễn phí ship
    } else if (subtotal >= 200000) {
      return 50000;
    } else {
      return 30000;
    }
  }

  // ==================== 2. CẬP NHẬT TRẠNG THÁI ĐƠN HÀNG ====================
  /// Cập nhật trạng thái đơn hàng
  /// 
  /// [orderId] - ID của order
  /// [status] - Trạng thái mới (pending, confirmed, shipped, delivered, cancelled)
  /// 
  /// Logic đặc biệt:
  /// - Nếu cancel: tăng stock lại cho các products
  Future<void> updateOrderStatus(String orderId, String status) async {
    try {
      // Validate status hợp lệ
      final validStatuses = [
        'pending',
        'confirmed',
        'shipped',
        'delivered',
        'cancelled'
      ];
      
      if (!validStatuses.contains(status)) {
        throw Exception('Trạng thái không hợp lệ: $status');
      }

      // Lấy thông tin order hiện tại
      DocumentSnapshot orderDoc = await _ordersCollection.doc(orderId).get();
      
      if (!orderDoc.exists) {
        throw Exception('Order không tồn tại');
      }

      OrderModel order = OrderModel.fromMap(
        orderDoc.data() as Map<String, dynamic>,
        orderDoc.id,
      );

      String oldStatus = order.status;

      // ===== XỬ LÝ ĐẶC BIỆT KHI CANCEL =====
      if (status == 'cancelled' && oldStatus != 'cancelled') {
        // Sử dụng transaction để tăng stock lại
        await _firestore.runTransaction((transaction) async {
          // Cập nhật status của order
          transaction.update(_ordersCollection.doc(orderId), {
            'status': status,
            'paymentStatus': oldStatus == 'pending' ? 'pending' : 'refunded',
          });

          // Tăng stock lại cho từng product
          for (var item in order.items) {
            DocumentSnapshot productDoc = await transaction
                .get(_productsCollection.doc(item.productId));
            
            if (productDoc.exists) {
              ProductModel product = ProductModel.fromMap(
                productDoc.data() as Map<String, dynamic>,
                productDoc.id,
              );

              int newStock = product.stock + item.quantity;
              
              transaction.update(_productsCollection.doc(item.productId), {
                'stock': newStock,
                'isAvailable': true, // Đặt lại available vì đã có stock
              });
            }
          }
        });

        print('✅ Đã cancel order và hoàn lại stock: $orderId');
      } else {
        // Cập nhật status bình thường
        await _ordersCollection.doc(orderId).update({
          'status': status,
        });
        
        print('✅ Đã cập nhật trạng thái order $orderId: $oldStatus -> $status');
      }
    } catch (e) {
      print('❌ Lỗi khi cập nhật trạng thái order: $e');
      rethrow;
    }
  }

  /// Cập nhật trạng thái thanh toán
  /// 
  /// [orderId] - ID của order
  /// [paymentStatus] - Trạng thái thanh toán (pending, paid, failed, refunded)
  Future<void> updatePaymentStatus(String orderId, String paymentStatus) async {
    try {
      final validStatuses = ['pending', 'paid', 'failed', 'refunded'];
      
      if (!validStatuses.contains(paymentStatus)) {
        throw Exception('Trạng thái thanh toán không hợp lệ: $paymentStatus');
      }

      await _ordersCollection.doc(orderId).update({
        'paymentStatus': paymentStatus,
      });
      
      print('✅ Đã cập nhật trạng thái thanh toán: $orderId -> $paymentStatus');
    } catch (e) {
      print('❌ Lỗi khi cập nhật trạng thái thanh toán: $e');
      rethrow;
    }
  }

  // ==================== 3. LẤY ĐƠN HÀNG CỦA CUSTOMER ====================
  /// Lấy tất cả đơn hàng của một customer
  /// 
  /// [customerId] - ID của customer
  /// Returns: List các OrderModel sắp xếp theo orderDate giảm dần
  Future<List<OrderModel>> getOrdersByCustomer(String customerId) async {
    try {
      QuerySnapshot querySnapshot = await _ordersCollection
          .where('customerId', isEqualTo: customerId)
          .orderBy('orderDate', descending: true)
          .get();
      
      return querySnapshot.docs
          .map((doc) => OrderModel.fromMap(
                doc.data() as Map<String, dynamic>,
                doc.id,
              ))
          .toList();
    } catch (e) {
      print('❌ Lỗi khi lấy orders của customer: $e');
      rethrow;
    }
  }

  /// Lấy đơn hàng của customer theo trạng thái
  /// 
  /// [customerId] - ID của customer
  /// [status] - Trạng thái cần lọc
  /// Returns: List các OrderModel
  Future<List<OrderModel>> getOrdersByCustomerAndStatus(
    String customerId,
    String status,
  ) async {
    try {
      QuerySnapshot querySnapshot = await _ordersCollection
          .where('customerId', isEqualTo: customerId)
          .where('status', isEqualTo: status)
          .orderBy('orderDate', descending: true)
          .get();
      
      return querySnapshot.docs
          .map((doc) => OrderModel.fromMap(
                doc.data() as Map<String, dynamic>,
                doc.id,
              ))
          .toList();
    } catch (e) {
      print('❌ Lỗi khi lấy orders của customer theo status: $e');
      rethrow;
    }
  }

  /// Stream để lắng nghe orders của customer theo thời gian thực
  /// 
  /// [customerId] - ID của customer
  /// Returns: Stream của List OrderModel
  Stream<List<OrderModel>> getOrdersByCustomerStream(String customerId) {
    return _ordersCollection
        .where('customerId', isEqualTo: customerId)
        .orderBy('orderDate', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => OrderModel.fromMap(
                  doc.data() as Map<String, dynamic>,
                  doc.id,
                ))
            .toList());
  }

  // ==================== 4. LẤY ĐƠN HÀNG THEO TRẠNG THÁI ====================
  /// Lấy tất cả đơn hàng theo trạng thái
  /// 
  /// [status] - Trạng thái cần lọc (pending, confirmed, shipped, delivered, cancelled)
  /// Returns: List các OrderModel
  Future<List<OrderModel>> getOrdersByStatus(String status) async {
    try {
      QuerySnapshot querySnapshot = await _ordersCollection
          .where('status', isEqualTo: status)
          .orderBy('orderDate', descending: true)
          .get();
      
      return querySnapshot.docs
          .map((doc) => OrderModel.fromMap(
                doc.data() as Map<String, dynamic>,
                doc.id,
              ))
          .toList();
    } catch (e) {
      print('❌ Lỗi khi lấy orders theo status: $e');
      rethrow;
    }
  }

  /// Lấy orders theo nhiều trạng thái
  /// 
  /// [statuses] - List các trạng thái cần lọc
  /// Returns: List các OrderModel
  Future<List<OrderModel>> getOrdersByMultipleStatuses(
    List<String> statuses,
  ) async {
    try {
      if (statuses.isEmpty) {
        return [];
      }

      QuerySnapshot querySnapshot = await _ordersCollection
          .where('status', whereIn: statuses)
          .orderBy('orderDate', descending: true)
          .get();
      
      return querySnapshot.docs
          .map((doc) => OrderModel.fromMap(
                doc.data() as Map<String, dynamic>,
                doc.id,
              ))
          .toList();
    } catch (e) {
      print('❌ Lỗi khi lấy orders theo multiple statuses: $e');
      rethrow;
    }
  }

  /// Stream để lắng nghe orders theo trạng thái realtime
  /// 
  /// [status] - Trạng thái cần theo dõi
  /// Returns: Stream của List OrderModel
  Stream<List<OrderModel>> getOrdersByStatusStream(String status) {
    return _ordersCollection
        .where('status', isEqualTo: status)
        .orderBy('orderDate', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => OrderModel.fromMap(
                  doc.data() as Map<String, dynamic>,
                  doc.id,
                ))
            .toList());
  }

  // ==================== 5. LẤY ĐƠN HÀNG THEO ID ====================
  /// Lấy order theo ID
  /// 
  /// [orderId] - ID của order cần lấy
  /// Returns: OrderModel hoặc null nếu không tìm thấy
  Future<OrderModel?> getOrderById(String orderId) async {
    try {
      DocumentSnapshot doc = await _ordersCollection.doc(orderId).get();
      
      if (!doc.exists) {
        print('⚠️ Không tìm thấy order với ID: $orderId');
        return null;
      }

      return OrderModel.fromMap(
        doc.data() as Map<String, dynamic>,
        doc.id,
      );
    } catch (e) {
      print('❌ Lỗi khi lấy order theo ID: $e');
      rethrow;
    }
  }

  /// Stream để lắng nghe một order cụ thể theo thời gian thực
  /// 
  /// [orderId] - ID của order
  /// Returns: Stream của OrderModel
  Stream<OrderModel?> getOrderByIdStream(String orderId) {
    return _ordersCollection
        .doc(orderId)
        .snapshots()
        .map((doc) {
          if (!doc.exists) return null;
          return OrderModel.fromMap(
            doc.data() as Map<String, dynamic>,
            doc.id,
          );
        });
  }

  // ==================== QUẢN LÝ ĐƠN HÀNG KHÁC ====================
  /// Lấy tất cả orders
  /// 
  /// Returns: List tất cả OrderModel
  Future<List<OrderModel>> getAllOrders() async {
    try {
      QuerySnapshot querySnapshot = await _ordersCollection
          .orderBy('orderDate', descending: true)
          .get();
      
      return querySnapshot.docs
          .map((doc) => OrderModel.fromMap(
                doc.data() as Map<String, dynamic>,
                doc.id,
              ))
          .toList();
    } catch (e) {
      print('❌ Lỗi khi lấy tất cả orders: $e');
      rethrow;
    }
  }

  /// Lấy orders với phân trang
  /// 
  /// [limit] - Số lượng orders tối đa
  /// [lastDocument] - Document cuối cùng của trang trước
  /// Returns: List các OrderModel
  Future<List<OrderModel>> getOrdersWithPagination({
    int limit = 20,
    DocumentSnapshot? lastDocument,
  }) async {
    try {
      Query query = _ordersCollection
          .orderBy('orderDate', descending: true)
          .limit(limit);
      
      if (lastDocument != null) {
        query = query.startAfterDocument(lastDocument);
      }

      QuerySnapshot querySnapshot = await query.get();
      
      return querySnapshot.docs
          .map((doc) => OrderModel.fromMap(
                doc.data() as Map<String, dynamic>,
                doc.id,
              ))
          .toList();
    } catch (e) {
      print('❌ Lỗi khi lấy orders với phân trang: $e');
      rethrow;
    }
  }

  /// Lấy orders trong khoảng thời gian
  /// 
  /// [startDate] - Ngày bắt đầu
  /// [endDate] - Ngày kết thúc
  /// Returns: List các OrderModel
  Future<List<OrderModel>> getOrdersByDateRange({
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    try {
      QuerySnapshot querySnapshot = await _ordersCollection
          .where('orderDate', isGreaterThanOrEqualTo: Timestamp.fromDate(startDate))
          .where('orderDate', isLessThanOrEqualTo: Timestamp.fromDate(endDate))
          .orderBy('orderDate', descending: true)
          .get();
      
      return querySnapshot.docs
          .map((doc) => OrderModel.fromMap(
                doc.data() as Map<String, dynamic>,
                doc.id,
              ))
          .toList();
    } catch (e) {
      print('❌ Lỗi khi lấy orders theo date range: $e');
      rethrow;
    }
  }

  /// Cập nhật order (partial update)
  /// 
  /// [orderId] - ID của order
  /// [data] - Map chứa các field cần cập nhật
  Future<void> updateOrderPartial(
    String orderId,
    Map<String, dynamic> data,
  ) async {
    try {
      final doc = await _ordersCollection.doc(orderId).get();
      if (!doc.exists) {
        throw Exception('Order không tồn tại');
      }

      await _ordersCollection.doc(orderId).update(data);
      print('✅ Đã cập nhật order: $orderId');
    } catch (e) {
      print('❌ Lỗi khi cập nhật order: $e');
      rethrow;
    }
  }

  /// Xóa order
  /// 
  /// [orderId] - ID của order cần xóa
  /// [restoreStock] - true để tăng stock lại khi xóa
  Future<void> deleteOrder(String orderId, {bool restoreStock = false}) async {
    try {
      if (restoreStock) {
        // Lấy thông tin order trước
        final order = await getOrderById(orderId);
        if (order != null) {
          // Tăng stock lại
          await _firestore.runTransaction((transaction) async {
            for (var item in order.items) {
              DocumentSnapshot productDoc = await transaction
                  .get(_productsCollection.doc(item.productId));
              
              if (productDoc.exists) {
                ProductModel product = ProductModel.fromMap(
                  productDoc.data() as Map<String, dynamic>,
                  productDoc.id,
                );

                int newStock = product.stock + item.quantity;
                
                transaction.update(_productsCollection.doc(item.productId), {
                  'stock': newStock,
                  'isAvailable': true,
                });
              }
            }
            
            // Xóa order
            transaction.delete(_ordersCollection.doc(orderId));
          });
        }
      } else {
        await _ordersCollection.doc(orderId).delete();
      }
      
      print('✅ Đã xóa order: $orderId');
    } catch (e) {
      print('❌ Lỗi khi xóa order: $e');
      rethrow;
    }
  }

  // ==================== THỐNG KÊ & TIỆN ÍCH ====================
  /// Đếm tổng số orders
  Future<int> getOrderCount() async {
    try {
      QuerySnapshot querySnapshot = await _ordersCollection.get();
      return querySnapshot.docs.length;
    } catch (e) {
      print('❌ Lỗi khi đếm orders: $e');
      rethrow;
    }
  }

  /// Đếm số orders theo từng trạng thái
  /// 
  /// Returns: Map với key là status, value là số lượng
  Future<Map<String, int>> getOrderCountByStatus() async {
    try {
      QuerySnapshot querySnapshot = await _ordersCollection.get();
      
      Map<String, int> statusCount = {};
      
      for (var doc in querySnapshot.docs) {
        final order = OrderModel.fromMap(
          doc.data() as Map<String, dynamic>,
          doc.id,
        );
        statusCount[order.status] = (statusCount[order.status] ?? 0) + 1;
      }
      
      return statusCount;
    } catch (e) {
      print('❌ Lỗi khi đếm orders theo status: $e');
      rethrow;
    }
  }

  /// Tính tổng doanh thu
  /// 
  /// [status] - Chỉ tính orders có status này (optional)
  /// [paymentStatus] - Chỉ tính orders đã thanh toán (optional)
  /// Returns: Tổng doanh thu
  Future<double> getTotalRevenue({
    String? status,
    String? paymentStatus = 'paid',
  }) async {
    try {
      Query query = _ordersCollection;
      
      if (status != null) {
        query = query.where('status', isEqualTo: status);
      }
      
      if (paymentStatus != null) {
        query = query.where('paymentStatus', isEqualTo: paymentStatus);
      }
      
      QuerySnapshot querySnapshot = await query.get();
      
      double totalRevenue = 0;
      for (var doc in querySnapshot.docs) {
        final order = OrderModel.fromMap(
          doc.data() as Map<String, dynamic>,
          doc.id,
        );
        totalRevenue += order.total;
      }
      
      return totalRevenue;
    } catch (e) {
      print('❌ Lỗi khi tính tổng revenue: $e');
      rethrow;
    }
  }

  /// Lấy sản phẩm bán chạy nhất
  /// 
  /// [limit] - Số lượng sản phẩm cần lấy
  /// Returns: Map với key là productId, value là số lượng bán
  Future<Map<String, int>> getTopSellingProducts({int limit = 10}) async {
    try {
      QuerySnapshot querySnapshot = await _ordersCollection
          .where('status', whereIn: ['confirmed', 'shipped', 'delivered'])
          .get();
      
      Map<String, int> productSales = {};
      
      for (var doc in querySnapshot.docs) {
        final order = OrderModel.fromMap(
          doc.data() as Map<String, dynamic>,
          doc.id,
        );
        
        for (var item in order.items) {
          productSales[item.productId] = 
              (productSales[item.productId] ?? 0) + item.quantity;
        }
      }
      
      // Sắp xếp và lấy top
      var sortedEntries = productSales.entries.toList()
        ..sort((a, b) => b.value.compareTo(a.value));
      
      return Map.fromEntries(sortedEntries.take(limit));
    } catch (e) {
      print('❌ Lỗi khi lấy top selling products: $e');
      rethrow;
    }
  }

  /// Kiểm tra customer có đơn hàng nào đang pending không
  /// 
  /// [customerId] - ID của customer
  /// Returns: true nếu có đơn hàng pending
  Future<bool> hasActivePendingOrders(String customerId) async {
    try {
      QuerySnapshot querySnapshot = await _ordersCollection
          .where('customerId', isEqualTo: customerId)
          .where('status', isEqualTo: 'pending')
          .limit(1)
          .get();
      
      return querySnapshot.docs.isNotEmpty;
    } catch (e) {
      print('❌ Lỗi khi kiểm tra pending orders: $e');
      rethrow;
    }
  }
}
