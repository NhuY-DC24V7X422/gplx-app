# GPLX Pro – Ứng dụng di động

Ứng dụng ôn thi lý thuyết giấy phép lái xe hạng A1, A, B (Flutter).
Chạy hoàn toàn trên máy, **không cần mạng, không cần tài khoản**: bộ câu hỏi đóng kèm
được nạp vào SQLite ở lần mở đầu tiên. Khi có mạng, ứng dụng tự tải phần dữ liệu mới
từ máy chủ.

## Chức năng

- Thiết lập ban đầu: hạng bằng, ngày thi, số câu mới mỗi ngày
- Học theo 6 chủ đề, câu điểm liệt, sổ câu sai, câu đã lưu; giải thích sau mỗi câu
- Thi thử đúng cấu trúc từng hạng, đồng hồ đếm ngược, làm tiếp bài dở, xem lại bài
- Ôn tập ngắt quãng (SM-2), Trang chủ với lộ trình hôm nay và chuỗi ngày học
- Thống kê theo chủ đề và mức sẵn sàng đi thi
- Tra cứu biển báo, mức phạt (gõ không dấu vẫn tìm được), thẻ ghi nhớ biển báo
- Tab Cá nhân: đổi hạng, ngày thi, mục tiêu; nhắc học mỗi ngày bằng thông báo cục bộ

## Chạy thử

Cần Flutter 3.47+ (Dart 3.13) và máy ảo Android (hoặc điện thoại thật).

```bash
flutter pub get
flutter run
```

Ứng dụng mặc định gọi API ở `http://10.0.2.2:3000/api/v1` (máy ảo Android gọi máy tính).
Đổi địa chỉ khi chạy:

```bash
flutter run --dart-define=API_BASE_URL=https://ten-may-chu/api/v1
```

Không chạy API thì ứng dụng vẫn dùng bình thường bằng dữ liệu đóng kèm.

## Kiểm thử

```bash
flutter test      # 124 ca trong 14 tệp
```

## Cấu trúc

```
lib/
├── app/          khởi tạo app, điều hướng (go_router), provider (Riverpod), giao diện chung
├── core/         cơ sở dữ liệu SQLite (Drift), tải dữ liệu mới, thông báo nhắc học
├── data/         model và repository (đọc/ghi SQLite)
├── domain/       giải thuật thuần: sinh đề, chấm điểm, SM-2, tính lại tiến độ, lộ trình, dự đoán
└── features/     các màn hình: splash, onboarding, home, study, exam, progress, lookup, account
assets/catalog/   gói câu hỏi đóng kèm (catalog.json) và ảnh
test/             kiểm thử; test/vectors dùng chung bộ ca với máy chủ
```