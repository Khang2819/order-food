# Quy tắc bắt buộc cho AI Agent (Project Rules)

Khi hỗ trợ viết code, thêm tính năng, hoặc chỉnh sửa bất kỳ file nào trong dự án **Order Food** (`backend/` và `mobile/`), bạn **BẮT BUỘC** phải đọc và tuân thủ tuyệt đối các tài liệu kỹ thuật được lưu trong thư mục `docs/`:

1. **Kiến trúc hệ thống & Quy ước code**: [docs/ARCHITECTURE.md](./docs/ARCHITECTURE.md)
@[ARCHITECTURE.md](./docs/ARCHITECTURE.md)

2. **Hệ thống thiết kế UI & Màu sắc**: [docs/DESIGN_SYSTEM.md](./docs/DESIGN_SYSTEM.md)
@[DESIGN_SYSTEM.md](./docs/DESIGN_SYSTEM.md)

## Quy trình bắt buộc trước khi tạo hoặc sửa file:
1. **Kiểm tra đúng vị trí thư mục**: Đối chiếu đường dẫn file sắp tạo với cây thư mục trong `docs/ARCHITECTURE.md` (ví dụ: không đặt nhầm `models`, `data`, `cubit`, `presentation/widgets/`, hoặc `core/`).
2. **Tuân thủ giao diện chuẩn**: Tra cứu bảng màu (`AppColors`), kích cỡ chữ và bo góc trong `docs/DESIGN_SYSTEM.md` trước khi code màn hình hoặc widget mới.
3. **Tái sử dụng `core/`**: Luôn sử dụng màu sắc từ `core/constants/app_colors.dart`, kết nối mạng từ `core/network/api_client.dart`, và các widget/tiện ích dùng chung trong `core/`.
4. **Cập nhật tài liệu**: Nếu người dùng yêu cầu thêm một module/feature hoàn toàn mới chưa có trong `docs/ARCHITECTURE.md`, hãy cập nhật bổ sung vào `docs/ARCHITECTURE.md` để tài liệu luôn đồng bộ với code thực tế.
