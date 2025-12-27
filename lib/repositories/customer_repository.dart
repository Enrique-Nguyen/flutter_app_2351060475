import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/customers.dart';
import '../models/orders.dart';

/// Repository Pattern cho Customer
/// Xử lý tất cả các thao tác CRUD với Firestore cho Customer
class CustomerRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  
  // Collection reference
  CollectionReference get _customersCollection => 
      _firestore.collection('customers');
  
  CollectionReference get _ordersCollection => 
      _firestore.collection('orders');

  // ==================== 1. THÊM CUSTOMER ====================
  /// Thêm customer mới vào Firestore
  /// 
  /// [customer] - Customer cần thêm
  /// Returns: ID của customer vừa tạo
  /// Throws: Exception nếu có lỗi
  Future<String> addCustomer(CustomerModel customer) async {
    try {
      // Kiểm tra email đã tồn tại chưa
      final existingCustomer = await _customersCollection
          .where('email', isEqualTo: customer.email)
          .limit(1)
          .get();
      
      if (existingCustomer.docs.isNotEmpty) {
        throw Exception('Email đã tồn tại trong hệ thống');
      }

      // Thêm customer mới
      DocumentReference docRef = await _customersCollection.add(customer.toMap());
      
      print('✅ Đã thêm customer thành công với ID: ${docRef.id}');
      return docRef.id;
    } catch (e) {
      print('❌ Lỗi khi thêm customer: $e');
      rethrow;
    }
  }

  /// Thêm customer với custom ID
  /// 
  /// [customerId] - ID tùy chỉnh
  /// [customer] - Customer cần thêm
  Future<void> addCustomerWithId(String customerId, CustomerModel customer) async {
    try {
      // Kiểm tra ID đã tồn tại chưa
      final doc = await _customersCollection.doc(customerId).get();
      if (doc.exists) {
        throw Exception('Customer ID đã tồn tại');
      }

      // Kiểm tra email đã tồn tại chưa
      final existingCustomer = await _customersCollection
          .where('email', isEqualTo: customer.email)
          .limit(1)
          .get();
      
      if (existingCustomer.docs.isNotEmpty) {
        throw Exception('Email đã tồn tại trong hệ thống');
      }

      await _customersCollection.doc(customerId).set(customer.toMap());
      print('✅ Đã thêm customer với ID: $customerId');
    } catch (e) {
      print('❌ Lỗi khi thêm customer với ID: $e');
      rethrow;
    }
  }

  // ==================== 2. LẤY CUSTOMER THEO ID ====================
  /// Lấy customer theo ID
  /// 
  /// [customerId] - ID của customer cần lấy
  /// Returns: CustomerModel hoặc null nếu không tìm thấy
  Future<CustomerModel?> getCustomerById(String customerId) async {
    try {
      DocumentSnapshot doc = await _customersCollection.doc(customerId).get();
      
      if (!doc.exists) {
        print('⚠️ Không tìm thấy customer với ID: $customerId');
        return null;
      }

      return CustomerModel.fromMap(
        doc.data() as Map<String, dynamic>,
        doc.id,
      );
    } catch (e) {
      print('❌ Lỗi khi lấy customer theo ID: $e');
      rethrow;
    }
  }

  /// Lấy customer theo email
  /// 
  /// [email] - Email của customer
  /// Returns: CustomerModel hoặc null nếu không tìm thấy
  Future<CustomerModel?> getCustomerByEmail(String email) async {
    try {
      QuerySnapshot querySnapshot = await _customersCollection
          .where('email', isEqualTo: email)
          .limit(1)
          .get();
      
      if (querySnapshot.docs.isEmpty) {
        print('⚠️ Không tìm thấy customer với email: $email');
        return null;
      }

      final doc = querySnapshot.docs.first;
      return CustomerModel.fromMap(
        doc.data() as Map<String, dynamic>,
        doc.id,
      );
    } catch (e) {
      print('❌ Lỗi khi lấy customer theo email: $e');
      rethrow;
    }
  }

  // ==================== 3. LẤY TẤT CẢ CUSTOMERS ====================
  /// Lấy tất cả customers
  /// 
  /// Returns: List các CustomerModel
  Future<List<CustomerModel>> getAllCustomers() async {
    try {
      QuerySnapshot querySnapshot = await _customersCollection
          .orderBy('createdAt', descending: true)
          .get();
      
      return querySnapshot.docs
          .map((doc) => CustomerModel.fromMap(
                doc.data() as Map<String, dynamic>,
                doc.id,
              ))
          .toList();
    } catch (e) {
      print('❌ Lỗi khi lấy tất cả customers: $e');
      rethrow;
    }
  }

  /// Lấy customers với phân trang
  /// 
  /// [limit] - Số lượng customers tối đa
  /// [lastDocument] - Document cuối cùng của trang trước (dùng cho phân trang)
  /// Returns: List các CustomerModel
  Future<List<CustomerModel>> getCustomersWithPagination({
    int limit = 10,
    DocumentSnapshot? lastDocument,
  }) async {
    try {
      Query query = _customersCollection
          .orderBy('createdAt', descending: true)
          .limit(limit);
      
      if (lastDocument != null) {
        query = query.startAfterDocument(lastDocument);
      }

      QuerySnapshot querySnapshot = await query.get();
      
      return querySnapshot.docs
          .map((doc) => CustomerModel.fromMap(
                doc.data() as Map<String, dynamic>,
                doc.id,
              ))
          .toList();
    } catch (e) {
      print('❌ Lỗi khi lấy customers với phân trang: $e');
      rethrow;
    }
  }

  /// Lấy customers đang hoạt động
  /// 
  /// Returns: List các CustomerModel có isActive = true
  Future<List<CustomerModel>> getActiveCustomers() async {
    try {
      QuerySnapshot querySnapshot = await _customersCollection
          .where('isActive', isEqualTo: true)
          .orderBy('createdAt', descending: true)
          .get();
      
      return querySnapshot.docs
          .map((doc) => CustomerModel.fromMap(
                doc.data() as Map<String, dynamic>,
                doc.id,
              ))
          .toList();
    } catch (e) {
      print('❌ Lỗi khi lấy active customers: $e');
      rethrow;
    }
  }

  /// Lấy customers theo thành phố
  /// 
  /// [city] - Tên thành phố
  /// Returns: List các CustomerModel trong thành phố đó
  Future<List<CustomerModel>> getCustomersByCity(String city) async {
    try {
      QuerySnapshot querySnapshot = await _customersCollection
          .where('city', isEqualTo: city)
          .orderBy('createdAt', descending: true)
          .get();
      
      return querySnapshot.docs
          .map((doc) => CustomerModel.fromMap(
                doc.data() as Map<String, dynamic>,
                doc.id,
              ))
          .toList();
    } catch (e) {
      print('❌ Lỗi khi lấy customers theo city: $e');
      rethrow;
    }
  }

  /// Stream để lắng nghe thay đổi theo thời gian thực
  /// 
  /// Returns: Stream của List CustomerModel
  Stream<List<CustomerModel>> getCustomersStream() {
    return _customersCollection
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => CustomerModel.fromMap(
                  doc.data() as Map<String, dynamic>,
                  doc.id,
                ))
            .toList());
  }

  // ==================== 4. CẬP NHẬT CUSTOMER ====================
  /// Cập nhật thông tin customer
  /// 
  /// [customerId] - ID của customer cần cập nhật
  /// [customer] - CustomerModel với thông tin mới
  Future<void> updateCustomer(String customerId, CustomerModel customer) async {
    try {
      // Kiểm tra customer có tồn tại không
      final doc = await _customersCollection.doc(customerId).get();
      if (!doc.exists) {
        throw Exception('Customer không tồn tại');
      }

      // Kiểm tra email mới có trùng với customer khác không
      if (customer.email != (doc.data() as Map<String, dynamic>)['email']) {
        final existingCustomer = await _customersCollection
            .where('email', isEqualTo: customer.email)
            .limit(1)
            .get();
        
        if (existingCustomer.docs.isNotEmpty && 
            existingCustomer.docs.first.id != customerId) {
          throw Exception('Email đã được sử dụng bởi customer khác');
        }
      }

      await _customersCollection.doc(customerId).update(customer.toMap());
      print('✅ Đã cập nhật customer: $customerId');
    } catch (e) {
      print('❌ Lỗi khi cập nhật customer: $e');
      rethrow;
    }
  }

  /// Cập nhật một phần thông tin customer (partial update)
  /// 
  /// [customerId] - ID của customer
  /// [data] - Map chứa các field cần cập nhật
  Future<void> updateCustomerPartial(
    String customerId,
    Map<String, dynamic> data,
  ) async {
    try {
      final doc = await _customersCollection.doc(customerId).get();
      if (!doc.exists) {
        throw Exception('Customer không tồn tại');
      }

      await _customersCollection.doc(customerId).update(data);
      print('✅ Đã cập nhật một phần customer: $customerId');
    } catch (e) {
      print('❌ Lỗi khi cập nhật một phần customer: $e');
      rethrow;
    }
  }

  /// Kích hoạt/Vô hiệu hóa customer
  /// 
  /// [customerId] - ID của customer
  /// [isActive] - true để kích hoạt, false để vô hiệu hóa
  Future<void> toggleCustomerStatus(String customerId, bool isActive) async {
    try {
      await updateCustomerPartial(customerId, {'isActive': isActive});
      print('✅ Đã ${isActive ? "kích hoạt" : "vô hiệu hóa"} customer: $customerId');
    } catch (e) {
      print('❌ Lỗi khi thay đổi trạng thái customer: $e');
      rethrow;
    }
  }

  // ==================== 5. XÓA CUSTOMER - KIỂM TRA ĐÔN HÀNG ====================
  /// Kiểm tra customer có đơn hàng đang xử lý không
  /// 
  /// [customerId] - ID của customer
  /// Returns: true nếu có đơn hàng đang xử lý, false nếu không
  Future<bool> hasProcessingOrders(String customerId) async {
    try {
      // Các trạng thái được coi là "đang xử lý"
      final processingStatuses = ['pending', 'confirmed', 'shipped'];
      
      QuerySnapshot querySnapshot = await _ordersCollection
          .where('customerId', isEqualTo: customerId)
          .where('status', whereIn: processingStatuses)
          .limit(1)
          .get();
      
      return querySnapshot.docs.isNotEmpty;
    } catch (e) {
      print('❌ Lỗi khi kiểm tra orders: $e');
      rethrow;
    }
  }

  /// Lấy số lượng đơn hàng của customer theo trạng thái
  /// 
  /// [customerId] - ID của customer
  /// Returns: Map với key là status, value là số lượng
  Future<Map<String, int>> getOrderCountByStatus(String customerId) async {
    try {
      QuerySnapshot querySnapshot = await _ordersCollection
          .where('customerId', isEqualTo: customerId)
          .get();
      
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

  /// Xóa customer - với kiểm tra đơn hàng đang xử lý
  /// 
  /// [customerId] - ID của customer cần xóa
  /// [forceDelete] - true để xóa ngay cả khi có đơn hàng đang xử lý
  /// Throws: Exception nếu customer có đơn hàng đang xử lý và forceDelete = false
  Future<void> deleteCustomer(
    String customerId, {
    bool forceDelete = false,
  }) async {
    try {
      // Kiểm tra customer có tồn tại không
      final doc = await _customersCollection.doc(customerId).get();
      if (!doc.exists) {
        throw Exception('Customer không tồn tại');
      }

      // Kiểm tra đơn hàng đang xử lý
      if (!forceDelete) {
        final hasOrders = await hasProcessingOrders(customerId);
        if (hasOrders) {
          throw Exception(
            'Không thể xóa customer vì còn đơn hàng đang xử lý. '
            'Vui lòng hoàn thành hoặc hủy các đơn hàng trước, '
            'hoặc sử dụng forceDelete = true để xóa bắt buộc.'
          );
        }
      }

      // Xóa customer
      await _customersCollection.doc(customerId).delete();
      print('✅ Đã xóa customer: $customerId');
    } catch (e) {
      print('❌ Lỗi khi xóa customer: $e');
      rethrow;
    }
  }

  /// Xóa mềm customer (chỉ đặt isActive = false thay vì xóa hẳn)
  /// 
  /// [customerId] - ID của customer
  Future<void> softDeleteCustomer(String customerId) async {
    try {
      await toggleCustomerStatus(customerId, false);
      print('✅ Đã soft delete customer: $customerId');
    } catch (e) {
      print('❌ Lỗi khi soft delete customer: $e');
      rethrow;
    }
  }

  // ==================== THỐNG KÊ & TIỆN ÍCH ====================
  /// Đếm tổng số customers
  /// 
  /// Returns: Tổng số customers
  Future<int> getCustomerCount() async {
    try {
      QuerySnapshot querySnapshot = await _customersCollection.get();
      return querySnapshot.docs.length;
    } catch (e) {
      print('❌ Lỗi khi đếm customers: $e');
      rethrow;
    }
  }

  /// Tìm kiếm customers theo tên hoặc email
  /// 
  /// [searchTerm] - Từ khóa tìm kiếm
  /// Returns: List các CustomerModel khớp với từ khóa
  Future<List<CustomerModel>> searchCustomers(String searchTerm) async {
    try {
      // Lấy tất cả customers và filter ở client
      // Note: Firestore không hỗ trợ full-text search nên phải filter ở client
      final allCustomers = await getAllCustomers();
      
      final searchLower = searchTerm.toLowerCase();
      
      return allCustomers.where((customer) {
        return customer.fullName.toLowerCase().contains(searchLower) ||
               customer.email.toLowerCase().contains(searchLower) ||
               customer.phoneNumber.contains(searchTerm);
      }).toList();
    } catch (e) {
      print('❌ Lỗi khi tìm kiếm customers: $e');
      rethrow;
    }
  }
}
