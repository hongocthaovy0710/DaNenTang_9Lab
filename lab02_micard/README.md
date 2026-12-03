# Flutter Lab 2 – MiCard

MiCard là danh thiếp kỹ thuật số một màn hình cho Thao Vy. Bài thực hành dùng Flutter, Dart và Material Design để hiển thị ảnh đại diện, tên, nghề nghiệp và hai thẻ thông tin liên hệ.

## Cấu trúc và widget

- `lib/main.dart` chứa giao diện và bốn hằng số thông tin cá nhân.
- `images/avatar.png` chứa ảnh đại diện minh họa.
- `fonts/` chứa hai font TTF và giấy phép SIL OFL đi kèm.
- `pubspec.yaml` khai báo dependencies, hình ảnh và font. `pubspec.lock` khóa phiên bản dependencies.
- `android/`, `ios/` và `web/` chứa cấu hình chạy trên từng nền tảng.
- `test/widget_test.dart` kiểm tra bố cục và tài nguyên.

`MaterialApp` đặt tên ứng dụng và tắt nhãn DEBUG. `Scaffold` tạo màn hình nền cam với `AppBar` đồng màu, cao 0 px. `SafeArea` giữ nội dung trong vùng an toàn. `Column` xếp thông tin từ trên xuống. `ClipOval` cắt `Image.asset` thành hình tròn, cùng mục đích hiển thị avatar tròn như `CircleAvatar`. `Card` tạo nền trắng bo góc và `ListTile` đặt biểu tượng cạnh nội dung.

Các biểu tượng `CupertinoIcons.phone_fill` và `CupertinoIcons.mail_solid` được khai báo qua `cupertino_ui` và dùng glyph từ `cupertino_icons`. Thông tin liên hệ hiển thị dưới dạng văn bản.

## Đổi thông tin và ảnh

Sửa `profileName`, `profileRole`, `profilePhone` hoặc `profileEmail` ở đầu `lib/main.dart`. Số điện thoại hiện tại là số minh họa. Để thay ảnh, ghi ảnh PNG vuông vào `images/avatar.png`. `Image.asset` đọc đường dẫn đã khai báo dưới `flutter.assets`.

```yaml
flutter:
  assets:
    - images/avatar.png
  fonts:
    - family: Pacifico
      fonts:
        - asset: fonts/Pacifico-Regular.ttf
    - family: Source Sans 3
      fonts:
        - asset: fonts/SourceSans3-Regular.ttf
```

Tên dùng Pacifico. Nghề nghiệp và thông tin liên hệ dùng Source Sans 3. Cả hai tệp TTF được đóng gói cùng app. [Nguồn Pacifico](https://github.com/google/fonts/tree/main/ofl/pacifico) · [Nguồn Source Sans 3](https://github.com/adobe-fonts/source-sans)

Ảnh avatar minh họa được tạo bằng ImageGen. Có thể thay bằng ảnh riêng khi cần.

<details>
<summary>Prompt tạo ảnh avatar</summary>

> Square profile avatar for a beginner Flutter digital business card, a fictional young adult Vietnamese woman developer with dark shoulder-length hair and a warm relaxed smile, drawn as a refined simple editorial illustration with softly shaded colors and crisp edges. Bust portrait facing forward with head and shoulders entirely inside the central circular crop, comfortably centered. Solid pale peach background, muted cream blouse, warm brown and charcoal accents. Visual should read clearly at 100 pixels. One portrait only, no circle frame, no icon, no text or lettering.

</details>

## Chạy và kiểm thử

Mở CMD hoặc terminal VS Code trong `D:\FLUTTER_LABS\lab02_micard`. Nếu CMD cũ chưa nhận Flutter, chạy `set "PATH=D:\flutter_sdk\flutter_source\bin;%PATH%"` hoặc mở lại VS Code.

```cmd
flutter pub get
dart format lib test
flutter analyze
flutter test
flutter build web
flutter build apk
```

Bản build Web nằm trong `build/web/`. APK kiểm thử nằm tại `build/app/outputs/flutter-apk/app-release.apk`. Android dùng tên **MiCard** và application ID `com.example.lab02_micard`. Cấu hình mẫu ký APK bằng khóa debug.

### Chrome

```cmd
flutter run -d chrome --web-port=8083
```

Nhấn `q` để dừng phiên Chrome trước khi dùng cùng cổng cho Web Server.

### Safari trên iPhone

Xem cổng 8083 đã có tiến trình lắng nghe chưa bằng `netstat -ano | findstr :8083`. Khi cổng trống, chạy Web Server.

```cmd
flutter run -d web-server --web-hostname=0.0.0.0 --web-port=8083
```

Mở [http://localhost:8083](http://localhost:8083) trên máy tính. Kết nối iPhone cùng Wi-Fi, dùng `ipconfig` để lấy IPv4 của card Wi-Fi Windows, rồi nhập `http://IP-MAY-TINH:8083` vào Safari. Giữ terminal chạy trong lúc kiểm thử. Safari chạy bản Flutter Web. Để build iOS native cần macOS và Xcode.

### Android thật và Hot Reload

Bật **Tùy chọn nhà phát triển** bằng cách nhấn **Số bản dựng** 7 lần trong phần giới thiệu điện thoại. Bật **Gỡ lỗi USB**, cắm cáp dữ liệu và bấm **Cho phép** trên điện thoại. Chạy các lệnh sau trong CMD và thay `DEVICE_ID` bằng ID dòng Android do Flutter trả về.

```cmd
"%LOCALAPPDATA%\Android\Sdk\platform-tools\adb.exe" devices
flutter devices
flutter run -d DEVICE_ID
```

Giữ phiên chạy ở chế độ debug. Lưu thay đổi Dart và nhấn `r` trong terminal để Hot Reload. Nhấn `q` để kết thúc.
