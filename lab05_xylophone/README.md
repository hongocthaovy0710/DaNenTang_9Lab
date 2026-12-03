# Flutter Lab 5 – Xylophone

Xylophone là bài thực hành Flutter phát nốt nhạc khi chạm vào bảy phím màu. Mục tiêu là làm quen với Material Design, bố cục chia đều, tài nguyên âm thanh cục bộ và vòng đời của AudioPlayer.

## Cấu trúc và giao diện

- `lib/main.dart` chứa giao diện và logic phát nốt.
- `assets/` chứa bảy tệp WAV. `tools/generate_notes.js` tạo lại các tệp bằng Node.js.
- `pubspec.yaml` khai báo thư mục tài nguyên và package. `pubspec.lock` khóa phiên bản.
- `test/widget_test.dart` kiểm tra bố cục, tệp WAV, thao tác nhấn và giải phóng player.
- `android/`, `ios/` và `web/` chứa cấu hình cho từng nền tảng.

`MaterialApp` thiết lập tên ứng dụng. `Scaffold` đặt nền đen và dùng `AppBar` cao 0 px để cấu hình thanh trạng thái. `SafeArea` giữ phím bên trong vùng hiển thị an toàn. `Column` xếp các phím dọc, `Expanded` chia đều chiều cao. `buildKey()` nhận màu và số nốt rồi tạo một `TextButton` bo hai đầu bằng `StadiumBorder`. Nhãn `Semantics` giúp trình đọc màn hình đọc tên nốt.

## Âm thanh

`audioplayers` 6.8.1 phát âm thanh từ `AssetSource`. `playSound()` chọn player theo số nốt. Mỗi nốt có một `AudioPlayer` được chuẩn bị sẵn. Các lệnh của cùng một nốt chạy lần lượt để có thể tua về đầu khi bấm lại. Các nốt khác nhau phát độc lập. Màn hình gọi `dispose()` cho từng player khi bị hủy. App bắt đầu phát âm thanh khi em chạm vào phím.

| Phím | Nốt | Tần số | Tệp |
|---|---|---:|---|
| Đỏ | Đô C4 | 261,63 Hz | `note1.wav` |
| Cam | Rê D4 | 293,66 Hz | `note2.wav` |
| Vàng | Mi E4 | 329,63 Hz | `note3.wav` |
| Xanh lá | Fa F4 | 349,23 Hz | `note4.wav` |
| Xanh ngọc | Sol G4 | 392,00 Hz | `note5.wav` |
| Xanh dương | La A4 | 440,00 Hz | `note6.wav` |
| Tím | Si B4 | 493,88 Hz | `note7.wav` |

Âm thanh được tổng hợp từ dao động cơ bản và các bội tần tắt dần như thanh gõ. Mỗi tệp là PCM WAV mono, 16 bit, 44.100 Hz và dài 0,68 giây. Chạy `node tools/generate_notes.js` từ thư mục Lab 5 để tạo lại. Flutter đóng gói thư mục theo khai báo dưới đây. Khi gọi `AssetSource('note1.wav')`, package tự thêm tiền tố `assets/`.

```yaml
flutter:
  uses-material-design: true
  assets:
    - assets/
```

Cài thư viện bằng `flutter pub add audioplayers`. Project hiện tại đã khai báo package, nên chỉ cần `flutter pub get` khi tải project về. [API audioplayers](https://pub.dev/documentation/audioplayers/latest/)

## Chạy ứng dụng

Mở CMD trong `D:\FLUTTER_LABS\lab05_xylophone`. Nếu CMD chưa nhận Flutter, chạy `set "PATH=D:\flutter_sdk\flutter_source\bin;%PATH%"`.

### Chrome

```cmd
flutter pub get
flutter run -d chrome --web-port=8086
```

Nhấn `q` để đóng phiên Chrome trước khi chạy Web Server trên cổng 8086.

### Safari trên iPhone

Kết nối iPhone và máy tính vào cùng Wi-Fi. Kiểm tra cổng bằng `netstat -ano | findstr :8086`. Khi cổng trống, chạy lệnh và giữ terminal mở.

```cmd
flutter run -d web-server --web-hostname=0.0.0.0 --web-port=8086
```

Mở [http://localhost:8086](http://localhost:8086) trên máy tính. Dùng `ipconfig` để lấy IPv4 của Wi-Fi Windows, rồi mở `http://IP-MAY-TINH:8086` trên Safari. Safari chạy bản Flutter Web. Bản iOS native cần macOS và Xcode để build. Có thể thêm `--release` vào lệnh Web Server để mở bản release trên cả Chrome và Safari.

### Android thật và Hot Reload

Bật **Tùy chọn nhà phát triển** bằng cách nhấn **Số bản dựng** 7 lần, rồi bật **Gỡ lỗi USB**. Dùng cáp dữ liệu, mở khóa điện thoại và bấm **Cho phép**. Lấy ID từ `flutter devices` để thay vào lệnh dưới đây.

```cmd
"%LOCALAPPDATA%\Android\Sdk\platform-tools\adb.exe" devices
flutter devices
flutter run -d DEVICE_ID
```

Sau khi sửa Dart, lưu file và nhấn `r` trong phiên debug để Hot Reload. Dùng `q` để dừng. Nếu mới thêm plugin, dừng và chạy lại app để Flutter đăng ký plugin native.

## Kiểm thử, build và xử lý âm thanh

```cmd
dart format lib test
flutter analyze
flutter test
flutter build web
flutter build apk
```

Bản Web nằm trong `build/web/`. APK thử nghiệm ở `build/app/outputs/flutter-apk/app-release.apk`. Tên Android là **Xylophone**, ID là `com.example.lab05_xylophone`. Cấu hình Gradle của Lab 5 giới hạn bộ nhớ và tắt cache Kotlin gia tăng để build trên máy Windows này.

Nếu im tiếng, hãy chạm phím trực tiếp, kiểm tra âm lượng đa phương tiện và xem tab trình duyệt có bị tắt âm không. Trên Chrome, mở DevTools để xem lỗi Console và kiểm tra request `assets/assets/note1.wav` trong Network. Android phát từ tệp đi kèm APK. Widget test kiểm tra lệnh gửi đến player giả. Để đánh giá âm sắc và âm lượng, hãy nghe bằng loa của thiết bị thật.
