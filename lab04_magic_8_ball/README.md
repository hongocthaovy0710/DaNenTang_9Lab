# Flutter Lab 4 – Magic 8 Ball

Magic 8 Ball hiển thị một quả cầu tiên tri. Hãy nghĩ đến một câu hỏi và nhấn vào quả cầu để nhận câu trả lời tiếng Anh. Màn hình mở đầu dùng câu **THE ANSWER IS YES.**

## Giao diện và trạng thái

`MaterialApp` đặt tên ứng dụng và tắt nhãn DEBUG. `Scaffold` bố trí `AppBar` màu lavender và thân màn hình tím rất nhạt. `SafeArea` chừa khoảng cho thanh hệ thống. `Center`, `Column` và `LayoutBuilder` căn giữa quả cầu, giữ ảnh vuông và điều chỉnh kích thước theo chiều rộng lẫn chiều cao. Trên desktop, quả cầu rộng tối đa 330 px logic.

`Magic8BallApp` là `StatelessWidget` vì nó thiết lập ứng dụng. `Magic8BallPage` là `StatefulWidget` vì cần lưu `ballNumber`. Toàn bộ ảnh nằm trong `TextButton`. Khi em nhấn vào ảnh, `onPressed` gọi `changeBall()`. Hàm dùng `random.nextInt(5) + 1` từ `dart:math`. `nextInt(5)` cho số từ 0 đến 4, cộng 1 để khớp số thứ tự 1 đến 5. `setState()` cập nhật `ballNumber` và Flutter dựng lại ảnh bằng `Image.asset('assets/ball$ballNumber.png')`. Câu trả lời có thể lặp lại.

## Cấu trúc và tài nguyên

- `lib/main.dart` chứa giao diện và logic.
- `assets/` chứa năm ảnh PNG nền trong suốt, cùng kích thước 512 × 512 px.
- `pubspec.yaml` khai báo dependencies và thư mục ảnh.
- `test/widget_test.dart` kiểm tra tài nguyên, bố cục dọc và ngang, thao tác nhấn và câu trả lời lặp.
- `android/`, `ios/` và `web/` chứa cấu hình từng nền tảng.

| Ảnh | Câu trả lời |
|---|---|
| `ball1.png` | THE ANSWER IS YES. |
| `ball2.png` | NO. |
| `ball3.png` | ASK AGAIN LATER. |
| `ball4.png` | YES. |
| `ball5.png` | I HAVE NO IDEA. |

```yaml
flutter:
  uses-material-design: true
  assets:
    - assets/
```

## Chạy ứng dụng

Mở CMD trong `D:\FLUTTER_LABS\lab04_magic_8_ball`. Nếu CMD chưa nhận Flutter, nhập `set "PATH=D:\flutter_sdk\flutter_source\bin;%PATH%"`.

### Chrome

```cmd
flutter pub get
flutter run -d chrome --web-port=8085
```

Nhấn `q` để dừng phiên Chrome trước khi dùng chung cổng 8085 cho Web Server.

### Safari trên iPhone

Kết nối máy tính và iPhone cùng Wi-Fi. Dùng `netstat -ano | findstr :8085` để kiểm tra cổng. Khi cổng trống, chạy lệnh và giữ terminal mở.

```cmd
flutter run -d web-server --web-hostname=0.0.0.0 --web-port=8085
```

Trên máy tính mở [http://localhost:8085](http://localhost:8085). Trên Windows chạy `ipconfig` để lấy IPv4 của card Wi-Fi, rồi mở `http://IP-MAY-TINH:8085` trong Safari. Safari chạy phiên bản Flutter Web. Bản iOS native cần macOS và Xcode để build.

### Android thật và Hot Reload

Bật **Tùy chọn nhà phát triển** bằng cách nhấn **Số bản dựng** 7 lần. Bật **Gỡ lỗi USB**, cắm cáp dữ liệu và bấm **Cho phép**. Lấy ID thiết bị bằng `flutter devices` và thay vào lệnh.

```cmd
"%LOCALAPPDATA%\Android\Sdk\platform-tools\adb.exe" devices
flutter devices
flutter run -d DEVICE_ID
```

Lưu thay đổi Dart rồi nhấn `r` trong phiên debug để Hot Reload. Nhấn `q` để kết thúc.

## Kiểm thử và build

```cmd
dart format lib test
flutter analyze
flutter test
flutter build web
flutter build apk
```

Bản Web ở `build/web/`. APK thử nghiệm ở `build/app/outputs/flutter-apk/app-release.apk`. Tên hiển thị trên Android là **Magic 8 Ball** và application ID là `com.example.lab04_magic_8_ball`.
