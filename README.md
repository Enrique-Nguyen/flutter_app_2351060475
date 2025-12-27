# Shopping App - 2351060475

Ứng dụng mua sắm trực tuyến được phát triển bằng Flutter với Firebase Firestore.

## 📋 Thông tin dự án

- **Mã số sinh viên**: 2351060475
- **Framework**: Flutter ^3.9.2
- **Database**: Firebase Firestore
- **Architecture**: Repository Pattern
- **State Management**: StatefulWidget with setState

## 🚀 Tính năng chính

### 1. Xác thực người dùng (Authentication)
- ✅ Đăng ký tài khoản mới
  - Validation email, số điện thoại, mã bưu điện
  - Kiểm tra email trùng lặp
  - Lưu thông tin vào Firestore
- ✅ Đăng nhập
  - Xác thực bằng email
  - Lưu session với SharedPreferences
  - Auto-login khi mở lại app
- ✅ Đăng xuất
  - Xóa session
  - Quay về màn hình đăng nhập

### 2. Quản lý sản phẩm (Products)
- ✅ Danh sách sản phẩm
  - Hiển thị real-time với StreamBuilder
  - Chuyển đổi view: Grid/List
  - Badge "HẾT HÀNG" cho sản phẩm hết stock
- ✅ Tìm kiếm & Lọc
  - Tìm kiếm theo tên/mô tả/thương hiệu
  - Lọc theo danh mục (dropdown)
  - Lọc theo khoảng giá (slider)
- ✅ Chi tiết sản phẩm
  - Hiển thị đầy đủ thông tin
  - Chọn số lượng (+/- buttons)
  - Thêm vào giỏ hàng
  - Kiểm tra stock

### 3. Giỏ hàng (Shopping Cart)
- ✅ Quản lý giỏ hàng
  - Singleton pattern để lưu giỏ trong session
  - Hiển thị danh sách sản phẩm đã thêm
  - Tăng/giảm số lượng
  - Xóa sản phẩm
  - Tính tổng tiền tự động
- ✅ Badge số lượng
  - Hiển thị trên icon giỏ hàng
  - Cập nhật real-time

### 4. Thanh toán (Checkout)
- ✅ Form đặt hàng
  - Tự động load thông tin khách hàng
  - Chọn/thay đổi địa chỉ giao hàng
  - Chọn phương thức thanh toán:
    - COD (Thanh toán khi nhận hàng)
    - Chuyển khoản ngân hàng
    - Ví điện tử (MoMo, ZaloPay)
  - Nhập ghi chú cho đơn hàng
- ✅ Tính phí vận chuyển
  - Phí cố định: 30.000đ
  - Hiển thị tạm tính + phí ship + tổng cộng
- ✅ Xử lý đơn hàng
  - Validation stock trước khi đặt
  - Transaction support (đảm bảo data consistency)
  - Tự động trừ stock khi đặt hàng thành công
  - Clear giỏ hàng sau khi hoàn tất
  - Hiển thị mã đơn hàng

### 5. Quản lý đơn hàng (Orders)
- ✅ Danh sách đơn hàng
  - Hiển thị đơn hàng của user real-time
  - Thông tin mỗi đơn: ID, ngày, tổng tiền, trạng thái
  - Màu sắc & icon theo status:
    - **Pending** (Chờ xác nhận) - Cam 🕐
    - **Confirmed** (Đã xác nhận) - Xanh dương ✓
    - **Shipped** (Đang giao) - Tím 🚚
    - **Delivered** (Đã giao) - Xanh lá ✓✓
    - **Cancelled** (Đã hủy) - Đỏ ✕
  - Pull to refresh
- ✅ Chi tiết đơn hàng
  - Hiển thị đầy đủ thông tin
  - Danh sách sản phẩm trong đơn
  - Địa chỉ giao hàng
  - Phương thức thanh toán
  - Ghi chú
  - Tổng kết đơn hàng
- ✅ Hủy đơn hàng
  - Chỉ cho phép với status = "pending"
  - Dialog xác nhận
  - Tự động hoàn lại stock vào kho
  - Cập nhật UI ngay lập tức

## 🏗️ Kiến trúc (Architecture)

### Repository Pattern
```
┌─────────────┐
│   Screens   │ (UI Layer)
└──────┬──────┘
       │
┌──────▼──────┐
│ Repositories│ (Business Logic Layer)
└──────┬──────┘
       │
┌──────▼──────┐
│  Firebase   │ (Data Layer)
│  Firestore  │
└─────────────┘
```

### Repositories
1. **CustomerRepository** - Quản lý khách hàng
   - CRUD operations
   - Validation email trùng
   - Kiểm tra đơn hàng trước khi xóa
   - Tìm kiếm khách hàng

2. **ProductRepository** - Quản lý sản phẩm
   - CRUD operations
   - Tìm kiếm & lọc
   - Quản lý stock
   - Top rated products
   - 30+ methods

3. **OrderRepository** - Quản lý đơn hàng
   - Tạo đơn hàng với validation
   - Cập nhật trạng thái
   - Transaction support
   - Tự động trừ/hoàn stock
   - Tính toán revenue
   - Stream orders real-time

## 📦 Models

### CustomerModel
- customerId, email, fullName
- phoneNumber, address, city, postalCode
- createdAt, isActive

### ProductModel
- productId, name, description
- price, category, brand
- stock, imageUrl
- rating, reviewCount
- isAvailable, createdAt

### OrderModel
- orderId, customerId
- items (List<OrderItem>)
- subtotal, shippingFee, total
- orderDate, shippingAddress
- status, paymentMethod, paymentStatus
- notes

## 🛠️ Tech Stack

### Core
- **Flutter SDK**: ^3.9.2
- **Dart**: Latest

### Firebase
- **firebase_core**: ^4.3.0
- **cloud_firestore**: ^6.1.1

### State & Storage
- **shared_preferences**: ^2.5.4 (Local session storage)

### Utilities
- **intl**: ^0.20.2 (Date & Currency formatting)

## 📂 Cấu trúc thư mục

```
lib/
├── firebase_options.dart          # Firebase config
├── main.dart                      # Entry point & HomePage
├── models/                        # Data models
│   ├── customers.dart
│   ├── orders.dart
│   └── products.dart
├── repositories/                  # Business logic
│   ├── customer_repository.dart
│   ├── order_repository.dart
│   └── product_repository.dart
├── screens/                       # UI screens
│   ├── login_screen.dart
│   ├── singup_screen.dart
│   ├── products_list_screen.dart
│   ├── product_detail_screen.dart
│   ├── cart_screen.dart
│   ├── payment_screen.dart
│   ├── orders_list_screen.dart
│   └── order_detail_screen.dart
└── services/                      # Utilities
    ├── data_seeder.dart          # Sample data
    └── firebase_service.dart
```

## 🎨 UI/UX Features

- ✅ Material Design 3
- ✅ Responsive layouts
- ✅ Loading states với CircularProgressIndicator
- ✅ Empty states với icon & message
- ✅ Error handling đầy đủ
- ✅ SnackBar notifications
- ✅ Confirmation dialogs
- ✅ Pull-to-refresh
- ✅ Real-time updates với StreamBuilder
- ✅ Currency formatting chuẩn VN (₫)
- ✅ Date formatting (dd/MM/yyyy HH:mm)

## 🗄️ Dữ liệu mẫu (Data Seeder)

### Sample Data
- **5 Customers** - Khách hàng mẫu
- **18 Products** - Phân bổ đều các category:
  - Electronics: 5 sản phẩm
  - Clothing: 5 sản phẩm
  - Books: 4 sản phẩm
  - Toys: 2 sản phẩm
  - Food: 2 sản phẩm
- **10 Orders** - Đơn hàng mẫu với các trạng thái:
  - Pending: 3
  - Confirmed: 2
  - Shipped: 2
  - Delivered: 2
  - Cancelled: 1

### Seed Commands
```dart
// Trong DataSeeder class
await seedAllData();      // Seed tất cả
await clearAllData();     // Xóa tất cả
await seedCustomers();    // Chỉ seed customers
await seedProducts();     // Chỉ seed products
await seedOrders();       // Chỉ seed orders
```

## 🔒 Security & Validation

### Input Validation
- ✅ Email regex validation
- ✅ Số điện thoại (10 số, bắt đầu 0)
- ✅ Mã bưu điện (6 số)
- ✅ Required fields checking

### Business Rules
- ✅ Stock validation trước khi đặt hàng
- ✅ Không cho xóa customer có đơn đang xử lý
- ✅ Chỉ cho hủy đơn hàng ở trạng thái "pending"
- ✅ Tự động hoàn stock khi hủy đơn
- ✅ Transaction support để đảm bảo consistency

### Data Integrity
- ✅ Firestore transactions
- ✅ Optimistic locking
- ✅ Error handling & rollback
- ✅ Null safety

## 📱 Màn hình

1. **Splash Screen** - Kiểm tra login status
2. **Login Screen** - Đăng nhập
3. **Signup Screen** - Đăng ký
4. **Home Screen** - Trang chủ (Shopping App - 2351060475)
5. **Products List** - Danh sách sản phẩm
6. **Product Detail** - Chi tiết sản phẩm
7. **Cart Screen** - Giỏ hàng
8. **Payment Screen** - Thanh toán
9. **Orders List** - Danh sách đơn hàng
10. **Order Detail** - Chi tiết đơn hàng

## 🚦 Luồng ứng dụng

```
Splash Screen
     │
     ├─→ (Chưa login) → Login → Signup
     │                    ↓
     └─→ (Đã login) ───→ Home (Shopping App - 2351060475)
                          │
                          ├─→ Products List
                          │        ↓
                          │   Product Detail
                          │        ↓
                          │      Cart
                          │        ↓
                          │     Payment
                          │        ↓
                          │  Order Success
                          │
                          └─→ Orders List
                                   ↓
                              Order Detail
                                   ↓
                              Cancel Order
```

## 📊 Thống kê

- **Total Lines of Code**: ~3000+ lines
- **Total Files**: 17 Dart files
- **Models**: 3
- **Repositories**: 3
- **Screens**: 10
- **Services**: 2

## ⚠️ Code Quality

### Flutter Analyze Results
```
✓ 0 errors
⚠ 125 issues (chủ yếu là info về avoid_print)
```

### Best Practices
- ✅ Repository Pattern
- ✅ Separation of Concerns
- ✅ DRY (Don't Repeat Yourself)
- ✅ Error Handling
- ✅ Async/Await patterns
- ✅ StreamBuilder for real-time
- ✅ Null Safety
- ✅ Code Documentation

## 🔧 Cài đặt & Chạy

### Prerequisites
```bash
flutter --version  # Flutter 3.9.2 or higher
dart --version     # Dart 3.0.0 or higher
```

### Installation
```bash
# Clone repository
git clone <repository-url>
cd flutter_app_2351060475

# Install dependencies
flutter pub get

# Run app
flutter run
```

### Firebase Setup
1. Tạo project trên Firebase Console
2. Enable Firestore Database
3. Download `google-services.json` (Android)
4. Download `GoogleService-Info.plist` (iOS)
5. Cập nhật `firebase_options.dart`

### Seed Sample Data
```dart
// Uncomment trong main.dart hoặc gọi từ UI
import 'services/data_seeder.dart';

final seeder = DataSeeder();
await seeder.seedAllData();
```

## 📝 Demo Account

```
Email: nguyenvana@example.com
(Hoặc đăng ký tài khoản mới)
```

## 🎯 Các tính năng nổi bật

### 1. Real-time Updates
- Sử dụng StreamBuilder để cập nhật UI tự động
- Products list tự động refresh khi có thay đổi
- Orders list hiển thị real-time

### 2. Transaction Support
- Đảm bảo consistency khi tạo đơn hàng
- Atomic operations (trừ stock + tạo order)
- Auto-rollback nếu có lỗi

### 3. Smart Cart Management
- Singleton pattern để lưu giỏ hàng
- Badge counter cập nhật real-time
- Tự động merge sản phẩm trùng

### 4. Order Lifecycle
```
Pending → Confirmed → Shipped → Delivered
   ↓
Cancelled (chỉ từ Pending)
```

### 5. Stock Management
- Validation trước khi thêm vào giỏ
- Tự động trừ khi đặt hàng
- Tự động hoàn khi hủy đơn
- Update isAvailable flag

## 🐛 Known Issues & Limitations

- ⚠️ 125 info warnings về `avoid_print` (không ảnh hưởng chức năng)
- ℹ️ Một số deprecated warnings về RadioListTile (Flutter SDK)
- ℹ️ withOpacity deprecated warnings (minor)

## 🔮 Future Enhancements

- [ ] Payment integration (VNPay, MoMo)
- [ ] Push notifications
- [ ] Order tracking với map
- [ ] Product reviews & ratings
- [ ] Wishlist feature
- [ ] Dark mode
- [ ] Multi-language support
- [ ] Analytics & reporting
- [ ] Admin panel
- [ ] Chat support

## 👨‍💻 Tác giả

**Sinh viên**: 2351060475  
**Môn học**: Phát triển ứng dụng di động  
**Năm học**: 2024-2025  

## 📄 License

This project is created for educational purposes.

---

**© 2025 Shopping App - 2351060475**
