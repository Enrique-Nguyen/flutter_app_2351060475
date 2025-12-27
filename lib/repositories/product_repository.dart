import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/products.dart';

/// Repository Pattern cho Product
/// Xử lý tất cả các thao tác CRUD với Firestore cho Product
class ProductRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  
  // Collection reference
  CollectionReference get _productsCollection => 
      _firestore.collection('products');

  // ==================== 1. THÊM PRODUCT ====================
  /// Thêm product mới vào Firestore
  /// 
  /// [product] - Product cần thêm
  /// Returns: ID của product vừa tạo
  /// Throws: Exception nếu có lỗi
  Future<String> addProduct(ProductModel product) async {
    try {
      // Thêm product mới
      DocumentReference docRef = await _productsCollection.add(product.toMap());
      
      print('✅ Đã thêm product thành công với ID: ${docRef.id}');
      return docRef.id;
    } catch (e) {
      print('❌ Lỗi khi thêm product: $e');
      rethrow;
    }
  }

  /// Thêm product với custom ID
  /// 
  /// [productId] - ID tùy chỉnh
  /// [product] - Product cần thêm
  Future<void> addProductWithId(String productId, ProductModel product) async {
    try {
      // Kiểm tra ID đã tồn tại chưa
      final doc = await _productsCollection.doc(productId).get();
      if (doc.exists) {
        throw Exception('Product ID đã tồn tại');
      }

      await _productsCollection.doc(productId).set(product.toMap());
      print('✅ Đã thêm product với ID: $productId');
    } catch (e) {
      print('❌ Lỗi khi thêm product với ID: $e');
      rethrow;
    }
  }

  /// Thêm nhiều products cùng lúc (batch operation)
  /// 
  /// [products] - List các products cần thêm
  Future<void> addMultipleProducts(List<ProductModel> products) async {
    try {
      WriteBatch batch = _firestore.batch();
      
      for (var product in products) {
        DocumentReference docRef = _productsCollection.doc();
        batch.set(docRef, product.toMap());
      }
      
      await batch.commit();
      print('✅ Đã thêm ${products.length} products');
    } catch (e) {
      print('❌ Lỗi khi thêm nhiều products: $e');
      rethrow;
    }
  }

  // ==================== 2. LẤY PRODUCT THEO ID ====================
  /// Lấy product theo ID
  /// 
  /// [productId] - ID của product cần lấy
  /// Returns: ProductModel hoặc null nếu không tìm thấy
  Future<ProductModel?> getProductById(String productId) async {
    try {
      DocumentSnapshot doc = await _productsCollection.doc(productId).get();
      
      if (!doc.exists) {
        print('⚠️ Không tìm thấy product với ID: $productId');
        return null;
      }

      return ProductModel.fromMap(
        doc.data() as Map<String, dynamic>,
        doc.id,
      );
    } catch (e) {
      print('❌ Lỗi khi lấy product theo ID: $e');
      rethrow;
    }
  }

  /// Lấy nhiều products theo list IDs
  /// 
  /// [productIds] - List các IDs của products
  /// Returns: List các ProductModel
  Future<List<ProductModel>> getProductsByIds(List<String> productIds) async {
    try {
      if (productIds.isEmpty) return [];
      
      // Firestore giới hạn 10 items cho whereIn, nên phải chia nhỏ
      List<ProductModel> products = [];
      
      for (int i = 0; i < productIds.length; i += 10) {
        final batch = productIds.skip(i).take(10).toList();
        
        QuerySnapshot querySnapshot = await _productsCollection
            .where(FieldPath.documentId, whereIn: batch)
            .get();
        
        products.addAll(
          querySnapshot.docs.map((doc) => ProductModel.fromMap(
            doc.data() as Map<String, dynamic>,
            doc.id,
          )),
        );
      }
      
      return products;
    } catch (e) {
      print('❌ Lỗi khi lấy products theo IDs: $e');
      rethrow;
    }
  }

  // ==================== 3. LẤY TẤT CẢ PRODUCTS ====================
  /// Lấy tất cả products
  /// 
  /// Returns: List các ProductModel
  Future<List<ProductModel>> getAllProducts() async {
    try {
      QuerySnapshot querySnapshot = await _productsCollection
          .orderBy('createdAt', descending: true)
          .get();
      
      return querySnapshot.docs
          .map((doc) => ProductModel.fromMap(
                doc.data() as Map<String, dynamic>,
                doc.id,
              ))
          .toList();
    } catch (e) {
      print('❌ Lỗi khi lấy tất cả products: $e');
      rethrow;
    }
  }

  /// Lấy products với phân trang
  /// 
  /// [limit] - Số lượng products tối đa
  /// [lastDocument] - Document cuối cùng của trang trước (dùng cho phân trang)
  /// Returns: List các ProductModel
  Future<List<ProductModel>> getProductsWithPagination({
    int limit = 20,
    DocumentSnapshot? lastDocument,
  }) async {
    try {
      Query query = _productsCollection
          .orderBy('createdAt', descending: true)
          .limit(limit);
      
      if (lastDocument != null) {
        query = query.startAfterDocument(lastDocument);
      }

      QuerySnapshot querySnapshot = await query.get();
      
      return querySnapshot.docs
          .map((doc) => ProductModel.fromMap(
                doc.data() as Map<String, dynamic>,
                doc.id,
              ))
          .toList();
    } catch (e) {
      print('❌ Lỗi khi lấy products với phân trang: $e');
      rethrow;
    }
  }

  /// Lấy products có sẵn (isAvailable = true)
  /// 
  /// Returns: List các ProductModel có sẵn
  Future<List<ProductModel>> getAvailableProducts() async {
    try {
      QuerySnapshot querySnapshot = await _productsCollection
          .where('isAvailable', isEqualTo: true)
          .orderBy('createdAt', descending: true)
          .get();
      
      return querySnapshot.docs
          .map((doc) => ProductModel.fromMap(
                doc.data() as Map<String, dynamic>,
                doc.id,
              ))
          .toList();
    } catch (e) {
      print('❌ Lỗi khi lấy available products: $e');
      rethrow;
    }
  }

  /// Lấy products còn hàng trong kho (stock > 0)
  /// 
  /// Returns: List các ProductModel còn hàng
  Future<List<ProductModel>> getProductsInStock() async {
    try {
      QuerySnapshot querySnapshot = await _productsCollection
          .where('stock', isGreaterThan: 0)
          .where('isAvailable', isEqualTo: true)
          .orderBy('stock', descending: true)
          .get();
      
      return querySnapshot.docs
          .map((doc) => ProductModel.fromMap(
                doc.data() as Map<String, dynamic>,
                doc.id,
              ))
          .toList();
    } catch (e) {
      print('❌ Lỗi khi lấy products in stock: $e');
      rethrow;
    }
  }

  /// Lấy products theo khoảng giá
  /// 
  /// [minPrice] - Giá tối thiểu
  /// [maxPrice] - Giá tối đa
  /// Returns: List các ProductModel trong khoảng giá
  Future<List<ProductModel>> getProductsByPriceRange({
    required double minPrice,
    required double maxPrice,
  }) async {
    try {
      QuerySnapshot querySnapshot = await _productsCollection
          .where('price', isGreaterThanOrEqualTo: minPrice)
          .where('price', isLessThanOrEqualTo: maxPrice)
          .orderBy('price')
          .get();
      
      return querySnapshot.docs
          .map((doc) => ProductModel.fromMap(
                doc.data() as Map<String, dynamic>,
                doc.id,
              ))
          .toList();
    } catch (e) {
      print('❌ Lỗi khi lấy products theo price range: $e');
      rethrow;
    }
  }

  /// Lấy top products theo rating
  /// 
  /// [limit] - Số lượng products cần lấy
  /// Returns: List các ProductModel có rating cao nhất
  Future<List<ProductModel>> getTopRatedProducts({int limit = 10}) async {
    try {
      QuerySnapshot querySnapshot = await _productsCollection
          .where('isAvailable', isEqualTo: true)
          .orderBy('rating', descending: true)
          .limit(limit)
          .get();
      
      return querySnapshot.docs
          .map((doc) => ProductModel.fromMap(
                doc.data() as Map<String, dynamic>,
                doc.id,
              ))
          .toList();
    } catch (e) {
      print('❌ Lỗi khi lấy top rated products: $e');
      rethrow;
    }
  }

  /// Lấy products mới nhất
  /// 
  /// [limit] - Số lượng products cần lấy
  /// Returns: List các ProductModel mới nhất
  Future<List<ProductModel>> getNewProducts({int limit = 10}) async {
    try {
      QuerySnapshot querySnapshot = await _productsCollection
          .where('isAvailable', isEqualTo: true)
          .orderBy('createdAt', descending: true)
          .limit(limit)
          .get();
      
      return querySnapshot.docs
          .map((doc) => ProductModel.fromMap(
                doc.data() as Map<String, dynamic>,
                doc.id,
              ))
          .toList();
    } catch (e) {
      print('❌ Lỗi khi lấy new products: $e');
      rethrow;
    }
  }

  /// Stream để lắng nghe thay đổi theo thời gian thực
  /// 
  /// Returns: Stream của List ProductModel
  Stream<List<ProductModel>> getProductsStream() {
    return _productsCollection
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => ProductModel.fromMap(
                  doc.data() as Map<String, dynamic>,
                  doc.id,
                ))
            .toList());
  }

  // ==================== 4. TÌM KIẾM PRODUCTS ====================
  /// Tìm kiếm products theo name, description, brand
  /// 
  /// [searchTerm] - Từ khóa tìm kiếm
  /// Returns: List các ProductModel khớp với từ khóa
  /// 
  /// Note: Firestore không hỗ trợ full-text search nên phải filter ở client
  Future<List<ProductModel>> searchProducts(String searchTerm) async {
    try {
      // Lấy tất cả products và filter ở client
      final allProducts = await getAllProducts();
      
      if (searchTerm.isEmpty) return allProducts;
      
      final searchLower = searchTerm.toLowerCase();
      
      return allProducts.where((product) {
        return product.name.toLowerCase().contains(searchLower) ||
               product.description.toLowerCase().contains(searchLower) ||
               product.brand.toLowerCase().contains(searchLower);
      }).toList();
    } catch (e) {
      print('❌ Lỗi khi tìm kiếm products: $e');
      rethrow;
    }
  }

  /// Tìm kiếm products với các filter nâng cao
  /// 
  /// [searchTerm] - Từ khóa tìm kiếm (optional)
  /// [category] - Lọc theo category (optional)
  /// [minPrice] - Giá tối thiểu (optional)
  /// [maxPrice] - Giá tối đa (optional)
  /// [minRating] - Rating tối thiểu (optional)
  /// [isAvailable] - Chỉ lấy products có sẵn (optional)
  /// Returns: List các ProductModel phù hợp
  Future<List<ProductModel>> searchProductsAdvanced({
    String? searchTerm,
    String? category,
    double? minPrice,
    double? maxPrice,
    double? minRating,
    bool? isAvailable,
  }) async {
    try {
      List<ProductModel> products = await getAllProducts();
      
      // Filter theo searchTerm
      if (searchTerm != null && searchTerm.isNotEmpty) {
        final searchLower = searchTerm.toLowerCase();
        products = products.where((product) {
          return product.name.toLowerCase().contains(searchLower) ||
                 product.description.toLowerCase().contains(searchLower) ||
                 product.brand.toLowerCase().contains(searchLower);
        }).toList();
      }
      
      // Filter theo category
      if (category != null && category.isNotEmpty) {
        products = products.where((p) => p.category == category).toList();
      }
      
      // Filter theo price range
      if (minPrice != null) {
        products = products.where((p) => p.price >= minPrice).toList();
      }
      if (maxPrice != null) {
        products = products.where((p) => p.price <= maxPrice).toList();
      }
      
      // Filter theo rating
      if (minRating != null) {
        products = products.where((p) => p.rating >= minRating).toList();
      }
      
      // Filter theo availability
      if (isAvailable != null) {
        products = products.where((p) => p.isAvailable == isAvailable).toList();
      }
      
      return products;
    } catch (e) {
      print('❌ Lỗi khi tìm kiếm products nâng cao: $e');
      rethrow;
    }
  }

  /// Tìm kiếm products theo brand
  /// 
  /// [brand] - Tên thương hiệu
  /// Returns: List các ProductModel của brand đó
  Future<List<ProductModel>> searchProductsByBrand(String brand) async {
    try {
      QuerySnapshot querySnapshot = await _productsCollection
          .where('brand', isEqualTo: brand)
          .orderBy('createdAt', descending: true)
          .get();
      
      return querySnapshot.docs
          .map((doc) => ProductModel.fromMap(
                doc.data() as Map<String, dynamic>,
                doc.id,
              ))
          .toList();
    } catch (e) {
      print('❌ Lỗi khi tìm kiếm products theo brand: $e');
      rethrow;
    }
  }

  // ==================== 5. LỌC PRODUCTS THEO CATEGORY ====================
  /// Lọc products theo category
  /// 
  /// [category] - Tên category (Electronics, Clothing, Food, Books, Toys)
  /// Returns: List các ProductModel thuộc category đó
  Future<List<ProductModel>> getProductsByCategory(String category) async {
    try {
      QuerySnapshot querySnapshot = await _productsCollection
          .where('category', isEqualTo: category)
          .orderBy('createdAt', descending: true)
          .get();
      
      return querySnapshot.docs
          .map((doc) => ProductModel.fromMap(
                doc.data() as Map<String, dynamic>,
                doc.id,
              ))
          .toList();
    } catch (e) {
      print('❌ Lỗi khi lấy products theo category: $e');
      rethrow;
    }
  }

  /// Lọc products theo category có sắp xếp
  /// 
  /// [category] - Tên category
  /// [sortBy] - Field để sort: 'price', 'rating', 'name', 'createdAt'
  /// [descending] - true để sort giảm dần, false tăng dần
  /// Returns: List các ProductModel đã được sort
  Future<List<ProductModel>> getProductsByCategoryWithSort({
    required String category,
    String sortBy = 'createdAt',
    bool descending = true,
  }) async {
    try {
      QuerySnapshot querySnapshot = await _productsCollection
          .where('category', isEqualTo: category)
          .orderBy(sortBy, descending: descending)
          .get();
      
      return querySnapshot.docs
          .map((doc) => ProductModel.fromMap(
                doc.data() as Map<String, dynamic>,
                doc.id,
              ))
          .toList();
    } catch (e) {
      print('❌ Lỗi khi lấy products theo category với sort: $e');
      rethrow;
    }
  }

  /// Lấy danh sách tất cả các categories có trong database
  /// 
  /// Returns: List các category name (unique)
  Future<List<String>> getAllCategories() async {
    try {
      QuerySnapshot querySnapshot = await _productsCollection.get();
      
      // Lấy unique categories
      final categories = querySnapshot.docs
          .map((doc) => (doc.data() as Map<String, dynamic>)['category'] as String)
          .toSet()
          .toList();
      
      categories.sort(); // Sort alphabetically
      return categories;
    } catch (e) {
      print('❌ Lỗi khi lấy categories: $e');
      rethrow;
    }
  }

  /// Đếm số lượng products trong mỗi category
  /// 
  /// Returns: Map với key là category name, value là số lượng
  Future<Map<String, int>> getProductCountByCategory() async {
    try {
      QuerySnapshot querySnapshot = await _productsCollection.get();
      
      Map<String, int> categoryCount = {};
      
      for (var doc in querySnapshot.docs) {
        final category = (doc.data() as Map<String, dynamic>)['category'] as String;
        categoryCount[category] = (categoryCount[category] ?? 0) + 1;
      }
      
      return categoryCount;
    } catch (e) {
      print('❌ Lỗi khi đếm products theo category: $e');
      rethrow;
    }
  }

  // ==================== 6. CẬP NHẬT PRODUCT ====================
  /// Cập nhật thông tin product
  /// 
  /// [productId] - ID của product cần cập nhật
  /// [product] - ProductModel với thông tin mới
  Future<void> updateProduct(String productId, ProductModel product) async {
    try {
      // Kiểm tra product có tồn tại không
      final doc = await _productsCollection.doc(productId).get();
      if (!doc.exists) {
        throw Exception('Product không tồn tại');
      }

      await _productsCollection.doc(productId).update(product.toMap());
      print('✅ Đã cập nhật product: $productId');
    } catch (e) {
      print('❌ Lỗi khi cập nhật product: $e');
      rethrow;
    }
  }

  /// Cập nhật một phần thông tin product (partial update)
  /// 
  /// [productId] - ID của product
  /// [data] - Map chứa các field cần cập nhật
  Future<void> updateProductPartial(
    String productId,
    Map<String, dynamic> data,
  ) async {
    try {
      final doc = await _productsCollection.doc(productId).get();
      if (!doc.exists) {
        throw Exception('Product không tồn tại');
      }

      await _productsCollection.doc(productId).update(data);
      print('✅ Đã cập nhật một phần product: $productId');
    } catch (e) {
      print('❌ Lỗi khi cập nhật một phần product: $e');
      rethrow;
    }
  }

  /// Cập nhật giá product
  /// 
  /// [productId] - ID của product
  /// [newPrice] - Giá mới
  Future<void> updateProductPrice(String productId, double newPrice) async {
    try {
      await updateProductPartial(productId, {'price': newPrice});
      print('✅ Đã cập nhật giá product: $productId');
    } catch (e) {
      print('❌ Lỗi khi cập nhật giá: $e');
      rethrow;
    }
  }

  /// Cập nhật số lượng tồn kho
  /// 
  /// [productId] - ID của product
  /// [quantity] - Số lượng thay đổi (dương: thêm, âm: giảm)
  Future<void> updateStock(String productId, int quantity) async {
    try {
      final product = await getProductById(productId);
      if (product == null) {
        throw Exception('Product không tồn tại');
      }

      final newStock = product.stock + quantity;
      if (newStock < 0) {
        throw Exception('Số lượng tồn kho không thể âm');
      }

      await updateProductPartial(productId, {
        'stock': newStock,
        'isAvailable': newStock > 0,
      });
      
      print('✅ Đã cập nhật stock product: $productId (${quantity > 0 ? "+$quantity" : quantity})');
    } catch (e) {
      print('❌ Lỗi khi cập nhật stock: $e');
      rethrow;
    }
  }

  /// Cập nhật rating và review count
  /// 
  /// [productId] - ID của product
  /// [newRating] - Rating mới
  /// [additionalReviews] - Số lượng review thêm vào
  Future<void> updateRating(
    String productId,
    double newRating, {
    int additionalReviews = 1,
  }) async {
    try {
      final product = await getProductById(productId);
      if (product == null) {
        throw Exception('Product không tồn tại');
      }

      // Tính rating trung bình mới
      final totalRating = (product.rating * product.reviewCount) + newRating;
      final newReviewCount = product.reviewCount + additionalReviews;
      final averageRating = totalRating / newReviewCount;

      await updateProductPartial(productId, {
        'rating': double.parse(averageRating.toStringAsFixed(1)),
        'reviewCount': newReviewCount,
      });
      
      print('✅ Đã cập nhật rating product: $productId');
    } catch (e) {
      print('❌ Lỗi khi cập nhật rating: $e');
      rethrow;
    }
  }

  /// Kích hoạt/Vô hiệu hóa product
  /// 
  /// [productId] - ID của product
  /// [isAvailable] - true để kích hoạt, false để vô hiệu hóa
  Future<void> toggleProductAvailability(String productId, bool isAvailable) async {
    try {
      await updateProductPartial(productId, {'isAvailable': isAvailable});
      print('✅ Đã ${isAvailable ? "kích hoạt" : "vô hiệu hóa"} product: $productId');
    } catch (e) {
      print('❌ Lỗi khi thay đổi trạng thái product: $e');
      rethrow;
    }
  }

  // ==================== XÓA PRODUCT ====================
  /// Xóa product
  /// 
  /// [productId] - ID của product cần xóa
  Future<void> deleteProduct(String productId) async {
    try {
      final doc = await _productsCollection.doc(productId).get();
      if (!doc.exists) {
        throw Exception('Product không tồn tại');
      }

      await _productsCollection.doc(productId).delete();
      print('✅ Đã xóa product: $productId');
    } catch (e) {
      print('❌ Lỗi khi xóa product: $e');
      rethrow;
    }
  }

  /// Xóa mềm product (chỉ đặt isAvailable = false)
  /// 
  /// [productId] - ID của product
  Future<void> softDeleteProduct(String productId) async {
    try {
      await toggleProductAvailability(productId, false);
      print('✅ Đã soft delete product: $productId');
    } catch (e) {
      print('❌ Lỗi khi soft delete product: $e');
      rethrow;
    }
  }

  // ==================== THỐNG KÊ & TIỆN ÍCH ====================
  /// Đếm tổng số products
  /// 
  /// Returns: Tổng số products
  Future<int> getProductCount() async {
    try {
      QuerySnapshot querySnapshot = await _productsCollection.get();
      return querySnapshot.docs.length;
    } catch (e) {
      print('❌ Lỗi khi đếm products: $e');
      rethrow;
    }
  }

  /// Lấy tổng giá trị kho hàng
  /// 
  /// Returns: Tổng giá trị (price * stock) của tất cả products
  Future<double> getTotalInventoryValue() async {
    try {
      final products = await getAllProducts();
      double total = 0;
      
      for (var product in products) {
        total += product.price * product.stock;
      }
      
      return total;
    } catch (e) {
      print('❌ Lỗi khi tính tổng giá trị kho: $e');
      rethrow;
    }
  }

  /// Lấy danh sách brands
  /// 
  /// Returns: List các brand name (unique)
  Future<List<String>> getAllBrands() async {
    try {
      QuerySnapshot querySnapshot = await _productsCollection.get();
      
      final brands = querySnapshot.docs
          .map((doc) => (doc.data() as Map<String, dynamic>)['brand'] as String)
          .toSet()
          .toList();
      
      brands.sort();
      return brands;
    } catch (e) {
      print('❌ Lỗi khi lấy brands: $e');
      rethrow;
    }
  }

  /// Kiểm tra product có còn hàng không
  /// 
  /// [productId] - ID của product
  /// Returns: true nếu còn hàng (stock > 0)
  Future<bool> isProductInStock(String productId) async {
    try {
      final product = await getProductById(productId);
      return product != null && product.stock > 0;
    } catch (e) {
      print('❌ Lỗi khi kiểm tra stock: $e');
      rethrow;
    }
  }
}
