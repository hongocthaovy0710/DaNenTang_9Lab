# Flutter Lab 1 – I Am Rich

Ứng dụng một màn hình hiển thị tiêu đề “I Am Rich” và một viên kim cương xanh. Bài thực hành giúp làm quen với Flutter SDK, giao diện Material, widget cơ bản và cách đóng gói ảnh vào ứng dụng.

## Công nghệ và cấu trúc

Dự án dùng Flutter 3.50.1, Dart 3.14.0 và Material 3 qua gói chính thức material_ui. Gói `cupertino_icons` được khai báo để có sẵn bộ biểu tượng Cupertino. Giao diện hiện tại dùng ảnh PNG cho viên kim cương.

```text
lab01_i_am_rich/
├── android/                  Cấu hình Android
├── ios/                      Cấu hình iOS
├── web/                      Trang khởi động Flutter Web
├── lib/main.dart             Màn hình I Am Rich
├── images/diamond.png        Ảnh PNG nền trong suốt
├── test/widget_test.dart     Kiểm thử ảnh và giao diện
├── analysis_options.yaml     Quy tắc phân tích Dart
├── pubspec.yaml               Dependency và tài nguyên
└── pubspec.lock               Phiên bản dependency đã khóa
```

`MaterialApp` thiết lập chủ đề và ẩn nhãn DEBUG. `Scaffold` chứa `AppBar` màu cam và phần nội dung màu hồng nhạt. `SafeArea` dành chỗ cho vùng màn hình hệ thống. `LayoutBuilder` lấy chiều rộng khả dụng, `Center` căn giữa và `Image.asset` hiển thị ảnh ở 73% chiều rộng, tối đa 330 điểm ảnh logic. `BoxFit.contain` giữ tỷ lệ ảnh. Hai widget chính dùng `StatelessWidget` vì màn hình chỉ hiển thị nội dung tĩnh.

Khai báo ảnh cục bộ trong `pubspec.yaml` để Flutter đóng gói ảnh vào ứng dụng.

```yaml
flutter:
  uses-material-design: true
  assets:
    - images/diamond.png
```

Ảnh kim cương được tạo cho bài lab bằng ImageGen dựa trên hình tham chiếu của đề bài.

<details>
<summary>Prompt gốc dùng để tạo ảnh kim cương</summary>

> Create a single realistic faceted round brilliant blue diamond, floating against a fully transparent background, isolated app PNG asset. Match the diamond in the supplied Flutter lab reference: front three-quarter view with a slightly visible broad flat elliptical upper table, a shallow rounded crown, very wide girdle and sharply pointed pavilion centered beneath. Wide silhouette, roughly 1.6 times wider than tall. Photorealistic icy cyan facets and white highlights across the top, rich sapphire and navy refractions near the edges, bright blue triangular facets converging at the lower tip. Gem centered, occupies most of canvas. No cast shadow, props, sparkles outside the gemstone, text, frames or background.

</details>

## Chạy trên Chrome

Cài SDK Flutter, Git và Chrome. Trong VS Code, cài extension Flutter và Dart nếu máy chưa có. Mở PowerShell trong thư mục Lab 1 và chạy các lệnh sau.

```powershell
flutter --version
dart --version
flutter doctor -v
flutter devices
flutter pub get
flutter run -d chrome --web-port=8082
```

Dừng phiên Chrome bằng `Ctrl+C` trước khi dùng cùng cổng cho Web Server.

## Mở trên Safari của iPhone qua Wi-Fi

Kiểm tra cổng 8082. Nếu lệnh đầu tiên trả về một dòng có trạng thái `LISTENING`, hãy xác định ứng dụng đang dùng cổng trước khi chạy Web Server.

```powershell
netstat -ano -p tcp | Select-String ':8082\s'
flutter run -d web-server --web-hostname=0.0.0.0 --web-port=8082
```

1. Giữ terminal Web Server đang chạy và mở [http://localhost:8082](http://localhost:8082) trên Windows.
2. Kết nối Windows và iPhone cùng một mạng Wi-Fi. Chạy `ipconfig` trên Windows và tìm dòng `IPv4 Address` của card `Wi-Fi`.
3. Trên Safari, nhập `http://<IPv4-của-Windows>:8082` với IPv4 vừa tìm được.
4. Nếu Safari không kết nối, kiểm tra lại địa chỉ, cổng, mạng Wi-Fi và xem điểm truy cập có cách ly các thiết bị hay không. Nếu Windows Firewall chặn kết nối, chỉ cấp quyền cần thiết cho TCP 8082 trên mạng riêng tư đáng tin cậy.

Safari chạy bản Flutter Web ngay trên iPhone. Để build và ký bản iOS native, cần macOS và Xcode.

## Chạy Android native trên điện thoại thật

Dùng chung Flutter SDK và Android SDK cho các lab. Lab 1 dùng JDK 21 để chạy Gradle, Android SDK Platform 36, Platform-Tools (ADB), Build-Tools, Command-line Tools và phiên bản NDK mà Flutter chỉ định. Mở CMD tại thư mục dự án và kiểm tra môi trường.

```cmd
flutter doctor -v
flutter doctor --android-licenses
```

Đọc từng giấy phép và nhập `y` nếu đồng ý. Nếu CMD chưa nhận `flutter`, chạy `set "PATH=D:\flutter_sdk\flutter_source\bin;%PATH%"` trong terminal hiện tại hoặc mở lại VS Code.

1. Trên điện thoại, mở **Cài đặt → Giới thiệu điện thoại** và nhấn **Số bản dựng** 7 lần. Trên một số máy, mục này nằm trong **Thông tin phần mềm**.
2. Mở **Tùy chọn nhà phát triển** và bật **Gỡ lỗi USB**. Cắm cáp USB có truyền dữ liệu, mở khóa điện thoại và chọn **Cho phép** khi máy hiện yêu cầu gỡ lỗi.
3. Kiểm tra kết nối và dùng ID Android do Flutter hiển thị thay cho `DEVICE_ID`.

```cmd
adb devices
flutter devices
flutter run -d DEVICE_ID
```

Nếu CMD chưa nhận `adb`, chạy `"%LOCALAPPDATA%\Android\sdk\platform-tools\adb.exe" devices`. Trạng thái `device` nghĩa là ADB đã được cấp quyền. Nếu thấy `unauthorized`, mở khóa điện thoại và chấp nhận hộp thoại gỡ lỗi. Nếu danh sách trống, thử cáp và cổng USB khác, rồi kiểm tra driver USB của hãng điện thoại trên Windows.

Giữ phiên `flutter run` mặc định ở chế độ debug. Sau khi lưu một thay đổi giao diện, nhấn `r` trong terminal để Hot Reload. Nhấn `q` để thoát.

### Tạo APK để kiểm thử

```cmd
flutter build apk
```

APK nằm ở `build/app/outputs/flutter-apk/app-release.apk`. Cấu hình mẫu hiện ký APK bằng khóa debug để cài thử.


## Kiểm thử và build Web

```powershell
dart format lib test
flutter analyze
flutter test
flutter build web
```

Bộ kiểm thử xác minh PNG giải mã được, tiêu đề và màu sắc đúng, ảnh căn giữa và thay đổi kích thước theo màn hình tại các mốc 320, 375, 390, 430, 768, 1280 và 1920 px. Bản build Web nằm trong `build/web/`, với ảnh tại `build/web/assets/images/diamond.png`.
