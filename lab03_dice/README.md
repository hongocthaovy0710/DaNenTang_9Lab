# Flutter Lab 3 – Dice

Dice mô phỏng lắc hai viên xúc xắc. Ban đầu, viên trái hiện mặt 6 và viên phải hiện mặt 4. Bấm **Roll Dice** hoặc bấm vào một trong hai viên để lắc cả hai.

## Giao diện và trạng thái

`MaterialApp` đặt tên ứng dụng và tắt nhãn DEBUG. `Scaffold` chứa `AppBar` với tiêu đề Dice và thân màn hình màu trắng. `SafeArea` chừa chỗ cho thanh hệ thống. `Center` và `Column` căn giữa nhóm nội dung và đặt nút `ElevatedButton` bên dưới. `Row`, `Expanded` và `AspectRatio` giữ hai ảnh vuông cùng kích thước và nằm cạnh nhau.

`DiceApp` là `StatelessWidget` vì nó chỉ thiết lập ứng dụng. `DicePage` là `StatefulWidget` vì màn hình phải lưu hai giá trị thay đổi là `leftDiceNumber` và `rightDiceNumber`.

Hàm `rollDice()` lấy hai số bằng cách gọi `nextInt(6) + 1` hai lần trên đối tượng `Random` từ `dart:math`. `nextInt(6)` trả về giá trị từ 0 đến 5, nên sau khi cộng 1 mỗi viên có thể hiện mặt 1 đến 6. Hai viên có thể ra cùng số hoặc lặp lại kết quả trước. `setState()` cập nhật cặp số và Flutter dựng lại phần giao diện cần thiết. `Image.asset('assets/dice$number.png')` chọn ảnh tương ứng ngay trên thiết bị.

## Cấu trúc và tài nguyên

- `lib/main.dart` chứa giao diện và logic lắc.
- `assets/dice1.png` đến `assets/dice6.png` là sáu ảnh 256 × 256 px được vẽ cho bài này.
- `pubspec.yaml` khai báo dependencies và thư mục ảnh.
- `test/widget_test.dart` kiểm tra bố cục, số chấm, các thao tác và nhiều lượt lắc.
- `android/`, `ios/` và `web/` chứa cấu hình nền tảng.

```yaml
flutter:
  uses-material-design: true
  assets:
    - assets/
```

## Chạy trên máy tính và điện thoại

Mở CMD trong thư mục `D:\FLUTTER_LABS\lab03_dice`. Nếu CMD chưa nhận Flutter, chạy `set "PATH=D:\flutter_sdk\flutter_source\bin;%PATH%"` trước.

### Chrome

```cmd
flutter pub get
flutter run -d chrome --web-port=8084
```

Nhấn `q` để dừng phiên Chrome trước khi dùng cổng 8084 cho Web Server.

### Safari trên iPhone cùng Wi-Fi

Kiểm tra cổng bằng `netstat -ano | findstr :8084`. Khi cổng trống, chạy lệnh sau và giữ terminal mở.

```cmd
flutter run -d web-server --web-hostname=0.0.0.0 --web-port=8084
```

Trên Windows mở [http://localhost:8084](http://localhost:8084). Trên iPhone kết nối cùng Wi-Fi, chạy `ipconfig` trên Windows để lấy IPv4 của card Wi-Fi, rồi mở `http://IP-MAY-TINH:8084` trong Safari. Đây là bản Flutter Web. Bản iOS native cần macOS và Xcode để build.

### Android thật và Hot Reload

Bật **Tùy chọn nhà phát triển** bằng cách nhấn **Số bản dựng** 7 lần, bật **Gỡ lỗi USB**, cắm cáp dữ liệu và bấm **Cho phép** trên điện thoại. Dùng `flutter devices` để lấy ID thay cho `DEVICE_ID`.

```cmd
"%LOCALAPPDATA%\Android\Sdk\platform-tools\adb.exe" devices
flutter devices
flutter run -d DEVICE_ID
```

Khi chỉnh Dart, lưu file rồi nhấn `r` trong terminal để Hot Reload. Nhấn `q` để đóng phiên debug.

## Kiểm thử và build

```cmd
dart format lib test
flutter analyze
flutter test
flutter build web
flutter build apk
```

Bản Web nằm ở `build/web/`. APK thử nghiệm nằm ở `build/app/outputs/flutter-apk/app-release.apk`. Tên hiển thị trên Android là **Dice** và application ID là `com.example.lab03_dice`.
