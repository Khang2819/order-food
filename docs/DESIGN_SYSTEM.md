# 🎨 HỆ THỐNG THIẾT KẾ (DESIGN SYSTEM) — BẾP VIỆT ORDER FOOD

Tài liệu này là **Quy chuẩn giao diện duy nhất (Single Source of Truth for UI/UX)** dành cho ứng dụng **Bếp Việt (Mobile & Admin)**. Mọi màn hình mới khi thiết kế hoặc code bắt buộc phải áp dụng đúng các biến màu, cỡ chữ, độ bo góc và quy tắc component được quy định dưới đây.

---

## 1. 🌟 ĐỊNH VỊ THƯƠNG HIỆU & PHONG CÁCH (BRAND IDENTITY)

- **Tên thương hiệu**: Bếp Việt • Hương Vị Nguyên Bản
- **Phong cách chủ đạo**: Hiện đại, ấm cúng, đậm nét ẩm thực Việt Nam (Modern Warm Culinary).
- **Cặp màu linh hồn**: **Màu cam đất (Rust Orange)** kết hợp cùng **Nền kem sáng (Clean Warm Surface)**, tạo cảm giác món ăn ngon miệng, sạch sẽ và thân thiện.

---

## 2. 🎨 BẢNG MÀU CHUẨN (COLOR PALETTE & TOKENS)

### A. Màu thương hiệu (Brand Colors)
| Tên Token | Mã HEX | Flutter Token (`AppColors`) | Mục đích sử dụng |
| :--- | :--- | :--- | :--- |
| **Primary Rust** | `#8B3A1C` | `AppColors.primaryRust` | Nút bấm chính, Icon nhận diện, Tab active, Giá tiền nổi bật |
| **Primary Orange** | `#EA580C` | `AppColors.primaryOrange` | Nút phụ, điểm nhấn sale/khuyến mãi, tag hot |
| **Warm Peach (Nền phụ)** | `#FFECE5` | `AppColors.surfaceWarm` | Nền thẻ Banner lặp lại đơn, nền icon danh mục |
| **Peach Border** | `#FFD5C6` | `AppColors.borderPeach` | Viền các thẻ khuyến mãi, banner quà tặng |

### B. Màu trạng thái nghiệp vụ (Semantic / Status Colors)
| Trạng thái | Mã Màu Nền | Mã Màu Chữ | Ý nghĩa nghiệp vụ |
| :--- | :--- | :--- | :--- |
| **Success (Thành công)** | `#E8F8EE` | `#16A34A` | Đã giao hàng, Đã liên kết ví, Đặt đơn thành công |
| **Warning (Cảnh báo/Chờ)** | `#FEF3C7` | `#D97706` | Đang chuẩn bị món, Chờ tài xế nhận đơn |
| **Error / Destructive (Hủy/Lỗi)** | `#FFF1F2` | `#DC2626` | Đã hủy đơn, Hết món, Đăng xuất tài khoản |
| **Info / Banking (Thông tin)** | `#EFF6FF` | `#2563EB` | Thẻ ngân hàng Napas/Visa, Ghi chú giao hàng |

### C. Màu trung tính & Nền (Neutrals & Backgrounds)
| Tên Token | Mã HEX | Mục đích sử dụng |
| :--- | :--- | :--- |
| **Background Screen** | `#FCFCFD` | Nền tổng thể của toàn bộ các màn hình |
| **Surface White** | `#FFFFFF` | Nền của các thẻ Card (Card món, Card địa chỉ, Card thanh toán) |
| **Border Light** | `#EEEEEE` | Đường viền mỏng bo quanh các thẻ Card |
| **Text Main (Tiêu đề)** | `#1F2937` | Tiêu đề màn hình, tên món ăn, tên quán, tổng tiền |
| **Text Sub (Phụ trợ)** | `#6B7280` | Địa chỉ, mô tả món, ngày giờ, số điện thoại |
| **Text Hint (Gợi ý)** | `#9CA3AF` | Chữ mờ trong ô tìm kiếm ("Tìm món, quán..."), icon placeholder |

---

## 3. ✍️ HỆ THỐNG KIỂU CHỮ (TYPOGRAPHY HIERARCHY)

Font chữ chuẩn: **Inter** hoặc **Roboto** (hỗ trợ hiển thị tiếng Việt hoàn hảo, không bị lỗi dấu).

| Cấp bậc (Level) | Cỡ chữ (Size) | Độ đậm (Weight) | Màu chữ mặc định | Ví dụ áp dụng thực tế |
| :--- | :--- | :--- | :--- | :--- |
| **Display / Header** | `22px` | `w900` (Black) | `TextMain` | "Đơn Hàng Của Bạn", "Chào buổi sáng!" |
| **Screen Title** | `18px` | `w800` (ExtraBold) | `TextMain` | Tiêu đề trên AppBar: "Tài Khoản", "Giỏ Hàng" |
| **Card Heading** | `15px - 16px` | `w800` (Bold) | `TextMain` | Tên quán: "Quán Cơm Tấm Sài Gòn", "Ví MoMo" |
| **Body Primary** | `13px - 14px` | `w600` (SemiBold) | `TextMain` | Tóm tắt món: "1× Cơm Tấm Sườn...", tên địa chỉ |
| **Body Secondary** | `12px - 12.5px`| `w400` (Regular) | `TextSub` | "Quận 1 • Hôm nay, 14 Thg 11 • 11:30" |
| **Badge / Caption** | `10.5px - 11px`| `w700` (Bold) | `White` hoặc `Status` | "Mặc định", "Đã giao", "Đã liên kết" |
| **Overline (Dòng trên)**| `11px` | `w800` (Letter-spacing: 0.8) | `PrimaryRust` | "THỰC ĐƠN QUEN THUỘC", "GỢI Ý HÔM NAY" |

---

## 4. 📐 HỆ THỐNG BO GÓC & ĐỔ BÓNG (SHAPE & ELEVATION)

### A. Độ bo góc (Border Radius Standards)
- **`Radius 8px - 10px` (Nhỏ)**: Các badge trạng thái ("Đã giao", "Mặc định"), khung chứa icon danh mục.
- **`Radius 12px - 14px` (Trung bình)**: Ảnh món ăn (Avatar vuông), ô tìm kiếm `TextField`.
- **`Radius 16px - 20px` (Lớn)**: Toàn bộ các thẻ Card nội dung chính (Card đơn hàng, Card địa chỉ, Card thông tin user).
- **`Radius 25px - 99px` (Con nhộng / Capsule)**: Các nút bấm chính (`PrimaryButton`), nút chuyển Tab Segmented.

### B. Đổ bóng (Box Shadow / Elevation)
- **Đổ bóng thẻ Card nhẹ nhàng (Subtle Shadow)**:
  ```dart
  boxShadow: const [
    BoxShadow(
      color: Color(0x06000000), // Độ mờ 6% cực kỳ thanh thoát
      blurRadius: 8,
      offset: Offset(0, 2),
    ),
  ]
  ```
- **Đổ bóng nút bấm thương hiệu (Brand Button Glow)**:
  ```dart
  boxShadow: const [
    BoxShadow(
      color: Color(0x208B3A1C), // Màu cam đất mờ 20%
      blurRadius: 6,
      offset: Offset(0, 2),
    ),
  ]
  ```

---

## 5. 🧩 QUY CHUẨN THÀNH PHẦN GIAO DIỆN (UI COMPONENTS)

### 1. Nút bấm chính (Primary Action Button)
- **Kích thước**: Chiều cao `48px - 52px`, bo góc `25px`.
- **Màu sắc**: Nền `PrimaryRust (#8B3A1C)`, chữ màu trắng in hoa đậm (`w800`), kèm icon phía trước.
- **Ví dụ**: `[⟲] ĐẶT LẠI ĐƠN NÀY`, `TIẾP TỤC ĐẶT HÀNG`.

### 2. Thẻ Đơn hàng (Order Card Item)
- **Khung ngoài**: Nền trắng, viền xám mỏng `#EEEEEE`, bo góc `20px`.
- **Header**: Ảnh đại diện quán vuông góc tròn `52x52px` -> Tên quán + Tích xanh xác thực -> Badge trạng thái ở góc phải.
- **Body**: Hộp màu xám nhạt `#F9FAFB` bo góc `12px` tóm tắt món và tiền.
- **Footer**: 2 nút phân cấp: Nút phụ viền xám ("Xem chi tiết") + Nút chính màu cam đất ("Đặt lại đơn").

### 3. Nút chuyển Tab (Segmented Pill Toggle)
- **Khung chứa**: Nền xám `#ECEEF1`, bo góc `16px`, padding `4px`.
- **Tab được chọn (Active)**: Nền trắng tinh bo góc `12px`, chữ đậm màu đen, đổ bóng nhẹ.
- **Tab chưa chọn (Inactive)**: Nền trong suốt, chữ xám `#6B7280`.
- **Badge số lượng đính kèm**: Vòng tròn nhỏ đếm số lượng (Ví dụ: `[1]` đỏ cam, `[12]` xám).

### 4. Ô tìm kiếm (Search Bar)
- **Chiều cao**: `44px`, bo góc `14px`, nền trắng viền `#E5E7EB`.
- **Icon kính lúp**: `#9CA3AF` nằm bên trái, chữ gợi ý màu xám nhạt `13px`.
