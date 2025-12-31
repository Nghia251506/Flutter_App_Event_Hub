# Tech-Events Hub

**Tech-Events Hub** là ứng dụng di động được xây dựng bằng **Flutter** dành cho công ty **Global Tech Solutions**. Ứng dụng giúp quản lý và đăng ký tham gia các sự kiện công nghệ (hội thảo, workshop, tech-talk) một cách chuyên nghiệp, thay thế quy trình thủ công bằng Google Forms trước đây.

## Tính năng chính

- **Splash Screen**: Hiển thị logo công ty khi mở ứng dụng.
- **Bottom Navigation Bar**: Điều hướng nhanh giữa các màn hình chính.
- **Danh sách sự kiện**:
    - Lấy dữ liệu thực tế từ backend Strapi.
    - Hỗ trợ **Infinite Scroll** (tự động tải thêm khi cuộn xuống cuối).
- **Bộ lọc theo danh mục**: Lọc sự kiện theo chủ đề (Web, AI, Mobile, Cloud...).
- **Form đăng ký tham gia**:
    - Nhập Họ tên, Email, Số điện thoại.
    - Validate dữ liệu đầu vào (email hợp lệ, các trường không bỏ trống, số điện thoại đúng định dạng).
    - Gửi dữ liệu đăng ký trực tiếp lên Strapi qua API.

## Công nghệ sử dụng

- **Frontend**: Flutter (Dart) – hỗ trợ cả Android và iOS.
- **Backend**: Strapi CMS (Headless CMS) – quản lý nội dung sự kiện, danh mục và đăng ký.
- **Giao tiếp**: REST API (HTTP) với package `http`.

## Cấu trúc dự án
tech_events_hub/
├── lib/
│   ├── main.dart                # Điểm khởi chạy ứng dụng
│   ├── screens/
│   │   ├── splash_screen.dart   # Màn hình chào
│   │   ├── home_screen.dart     # Khung chính với Bottom Navigation
│   │   ├── events_screen.dart   # Danh sách sự kiện + filter + infinite scroll
│   │   └── registration_form.dart # Form đăng ký
│   └── models/
│       └── event.dart           # Model dữ liệu sự kiện
├── android/                     # Cấu hình Android (cleartext HTTP cho test local)
└── pubspec.yaml

## Cách chạy ứng dụng (Development)

### 1. Chuẩn bị Backend (Strapi)
- Clone github strapi_be(https://github.com/Nghia251506/Strapi_be_Event_Hub.git) về và run lên
- Tạo các Content Types:
    - `Category` (field: name - Text)
    - `Event` (fields: name, description, date, image, category - Relation)
    - `Registration` (fields: name, email, phone, event - Relation)
- Bật quyền Public:
    - Settings → Users & Permissions → Roles → Public
    - Tick `find`, `findOne` cho Category và Event
    - Tick `create` cho Registration
- Chạy Strapi: `npm run develop`
- Thêm dữ liệu test và Publish.

### 2. Chạy Frontend (Flutter)
- Clone dự án và mở bằng Android Studio hoặc VS Code.
- Chạy lệnh:
  ```bash
  flutter pub get
  flutter run