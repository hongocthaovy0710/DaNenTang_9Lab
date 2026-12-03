# Flutter Lab 8 – BMI Calculator

Bài thực hành Flutter gồm hai màn hình nhập dữ liệu và xem chỉ số BMI. Mục tiêu là tái sử dụng widget, quản lý trạng thái bằng `setState()` và truyền dữ liệu qua Navigator.

## Cấu trúc và cách hoạt động

- `lib/main.dart` khởi tạo `MaterialApp` và chủ đề.
- `lib/constants.dart` chứa màu, kiểu chữ, kích thước và giới hạn nhập. Chỉnh file này để đổi giao diện hoặc phạm vi Slider, cân nặng và tuổi.
- `lib/screens/input_page.dart` chứa thẻ `Gender`, Slider chiều cao và hai bộ tăng giảm. Enum `Gender` giúp chỉ có một giới tính được chọn. `StatefulWidget` và `setState()` giữ giao diện đồng bộ với dữ liệu. `SliderTheme` đặt màu thanh trượt.
- `lib/screens/results_page.dart` nhận kết quả qua constructor. `Navigator.push()` mở trang mới và `Navigator.pop()` quay về trang nhập đã lưu state. Tuổi và giới tính là trường tương tác của bài lab.
- `lib/components/` gồm `ReusableCard` cho thẻ, `IconContent` cho biểu tượng và nhãn, `RoundIconButton` cho nút tăng giảm và `BottomButton` cho hai nút cuối trang.
- `lib/calculator_brain.dart` kiểm tra dữ liệu, tính BMI, định dạng một chữ số thập phân và chọn diễn giải.
- `test/` kiểm tra số liệu, bố cục, giới hạn và điều hướng. `android/`, `ios/`, `web/` chứa cấu hình nền tảng.

BMI được tính bằng cân nặng tính theo kg chia cho bình phương chiều cao tính theo mét. Lab phân loại giá trị chưa làm tròn thành Underweight dưới 18,5, Normal từ 18,5 đến dưới 25 và Overweight từ 25. Đây là ba nhóm của đề bài. Kết quả chỉ có ý nghĩa sàng lọc và học tập. CDC dùng công cụ người lớn cho tuổi từ 20 và có phân loại chi tiết hơn. [CDC về BMI](https://www.cdc.gov/bmi/about/) · [Các nhóm BMI của CDC](https://www.cdc.gov/bmi/adult-calculator/bmi-categories.html)

## Chạy và kiểm thử

Mở CMD ở `D:\FLUTTER_LABS\lab08_bmi_calculator`. Nếu CMD chưa nhận Flutter, dùng `set "PATH=D:\flutter_sdk\flutter_source\bin;%PATH%"`.

```cmd
flutter pub get
dart format lib test
flutter analyze
flutter test
flutter build web
flutter build apk
```

APK nằm ở `build/app/outputs/flutter-apk/app-release.apk`. Tên Android là **BMI Calculator**, ID là `com.example.lab08_bmi_calculator`.

### Chrome và Safari

```cmd
flutter run -d chrome --web-port=8089
```

Dừng phiên Chrome bằng `q` trước khi dùng cùng cổng cho Web Server:

```cmd
flutter run -d web-server --web-hostname=0.0.0.0 --web-port=8089
```

Máy tính mở [http://localhost:8089](http://localhost:8089). Trên iPhone cùng Wi-Fi, mở `http://<IPv4-của-Windows>:8089` bằng Safari. Dùng `ipconfig` trên Windows để lấy IP. Build iOS native cần macOS và Xcode.

### Android và Hot Reload

Bật **Gỡ lỗi USB** trong **Tùy chọn nhà phát triển**, cắm cáp dữ liệu, mở khóa điện thoại và chấp nhận kết nối. Lấy ID bằng `flutter devices` và thay vào `flutter run -d DEVICE_ID`. Sau khi lưu thay đổi Dart, dùng `r` trong phiên debug để Hot Reload hoặc `q` để dừng.


## Ảnh giao diện

Ảnh chụp từ Chrome ở kích thước desktop 1280 × 800 và mobile 390 × 844.

| Màn hình | Desktop | Mobile |
| --- | --- | --- |
| Nhập dữ liệu | [Xem ảnh](screenshots/desktop-input.png) | [Xem ảnh](screenshots/mobile-input.png) |
| Kết quả BMI | [Xem ảnh](screenshots/desktop-results.png) | [Xem ảnh](screenshots/mobile-results.png) |
