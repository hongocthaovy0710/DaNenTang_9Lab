# Flutter Lab 7 – Destini

Destini là câu chuyện tương tác tiếng Việt. Chọn một trong hai hành động để đổi đoạn trên cùng một màn hình. Mỗi kết thúc chỉ có nút **Bắt đầu lại**.

## Mã nguồn và hình nền

- `lib/story.dart` định nghĩa một `Story` với nội dung, hai lựa chọn và các đích.
- `lib/story_brain.dart` lưu `List<Story>`, chỉ số hiện tại và logic điều hướng.
- `lib/main.dart` hiển thị nội dung, nút bấm và hình nền.
- `images/background.png` là hình nền sao 1080 × 1920 px. Có thể tạo lại bằng `node tools/generate_background.js`.
- `test/story_brain_test.dart` kiểm tra dữ liệu và các nhánh. `test/widget_test.dart` kiểm tra bố cục và thao tác.
- `android/`, `ios/`, `web/` chứa cấu hình nền tảng.

`StoryBrain.getStory()`, `getChoice1()` và `getChoice2()` đọc đoạn hiện tại. `nextStory(1)` lấy `nextStory1`, còn `nextStory(2)` lấy `nextStory2`. Kiểu `int?` cho phép đích thứ hai là `null` ở đoạn kết. Chỉ số hợp lệ được lưu vào `_storyNumber`. `restart()` đưa chỉ số về 0. Nút **Bắt đầu lại** cũng về 0 qua `nextStory1` của đoạn kết.

`StoryPage` là `StatefulWidget`. Mỗi `TextButton` gọi `setState()` để cập nhật truyện. `Visibility` dùng `buttonShouldBeVisible()` để ẩn cả nút thứ hai và khoảng cách ở đoạn kết. `SafeArea`, `Column`, `Expanded` và `SingleChildScrollView` giữ nội dung dễ đọc trong các kích thước màn hình. `Container` dùng `BoxDecoration` với `DecorationImage`, `AssetImage` và `BoxFit.cover` để phủ nền.

```yaml
flutter:
  uses-material-design: true
  assets:
    - images/background.png
```

## Sơ đồ câu chuyện

```text
0 Xẹp lốp
├─ chọn 1 → 2 Chiếc hộp
│           ├─ chọn 1 → 4 Dụng cụ sửa xe
│           └─ chọn 2 → 5 Trạm xăng
└─ chọn 2 → 1 Hỏi người đàn ông
            ├─ chọn 1 → 2 Chiếc hộp
            └─ chọn 2 → 3 Xe cứu hộ

3, 4, 5 ─ Bắt đầu lại → 0
```

Để chỉnh truyện, sửa các đối tượng trong `_storyData`. Khi thêm đoạn, kiểm tra đích `nextStory1` và `nextStory2` khớp chỉ số từ 0. Đoạn kết dùng `choice1: 'Bắt đầu lại'`, `choice2: ''`, `nextStory1: 0` và `nextStory2: null`.

## Chạy

Mở CMD tại `D:\FLUTTER_LABS\lab07_destini`. Nếu CMD chưa nhận Flutter, chạy `set "PATH=D:\flutter_sdk\flutter_source\bin;%PATH%"`.

```cmd
flutter pub get
flutter run -d chrome --web-port=8088
```

Để mở trên Safari, dừng phiên Chrome bằng `q`, bảo đảm cổng 8088 trống rồi chạy:

```cmd
flutter run -d web-server --web-hostname=0.0.0.0 --web-port=8088
```

Máy tính mở [http://localhost:8088](http://localhost:8088). iPhone kết nối cùng Wi-Fi, rồi mở `http://<IPv4-của-Windows>:8088` trong Safari. Lấy IPv4 của Wi-Fi bằng `ipconfig`. Có thể thêm `--release` để chạy bản release. iOS native cần macOS và Xcode để build.

Trên Android, bật **Gỡ lỗi USB** trong **Tùy chọn nhà phát triển**, cắm cáp dữ liệu và chấp nhận hộp thoại cấp quyền. Thay `DEVICE_ID` bằng ID Android do Flutter hiển thị:

```cmd
"%LOCALAPPDATA%\Android\Sdk\platform-tools\adb.exe" devices
flutter devices
flutter run -d DEVICE_ID
```

Sau khi sửa và lưu mã Dart, nhấn `r` trong phiên debug để Hot Reload hoặc `q` để dừng.

## Kiểm thử và build

```cmd
dart format lib test
flutter analyze
flutter test
flutter build web
flutter build apk
```

Bản Web nằm ở `build/web/`. APK thử nghiệm ở `build/app/outputs/flutter-apk/app-release.apk`. Android dùng tên **Destini** và ID `com.example.lab07_destini`.
