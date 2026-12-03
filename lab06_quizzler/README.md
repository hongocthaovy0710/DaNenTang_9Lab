# Flutter Lab 6 – Quizzler

Quizzler là trò chơi Đúng/Sai gồm 10 câu tiếng Việt. Sau mỗi đáp án, app hiển thị dấu tích xanh hoặc dấu X đỏ rồi chuyển câu. Sau câu cuối, kết quả được giữ 400 ms trước khi tự về câu đầu và xóa hàng điểm.

## Cấu trúc và giao diện

- `lib/main.dart` chứa giao diện và xử lý thao tác.
- `lib/question.dart` định nghĩa dữ liệu một câu hỏi.
- `lib/quiz_brain.dart` chứa danh sách và điều khiển thứ tự câu.
- `test/widget_test.dart` kiểm tra bố cục, thao tác, reset và vòng đời của bộ hẹn giờ.
- `test/quiz_brain_test.dart` kiểm tra lớp dữ liệu và chuyển câu.
- `pubspec.yaml` và `pubspec.lock` khai báo và khóa dependencies.
- `android/`, `ios/` và `web/` chứa cấu hình cho từng nền tảng.

`MaterialApp` đặt tên app và ẩn nhãn DEBUG. `Scaffold` đặt nền xám đen. `SafeArea` chừa khoảng cho thanh hệ thống. `Column` xếp nội dung dọc, `Expanded` dành phần lớn chiều cao cho câu hỏi, còn hai `TextButton` dùng `StadiumBorder` để bo hai đầu. `Row` hiển thị lần lượt các `Icon` kết quả và cuộn ngang khi thiếu chỗ.

## Câu hỏi và logic

`Question` có constructor nhận `questionText` kiểu `String` và `questionAnswer` kiểu `bool`. `true` nghĩa là Đúng và `false` nghĩa là Sai. `List<Question>` giữ nội dung và đáp án của mỗi câu trong cùng đối tượng.

`QuizBrain` lưu `_questionBank` và `_questionNumber`. Dấu gạch dưới đánh dấu thuộc tính riêng của thư viện Dart.

| Phương thức | Công việc |
|---|---|
| `getQuestionText()` | Lấy nội dung câu đang hiển thị. |
| `getCorrectAnswer()` | Lấy đáp án đúng của câu đó. |
| `nextQuestion()` | Tăng chỉ số nếu chưa đến câu cuối. |
| `isFinished()` | Kiểm tra câu hiện tại có phải câu cuối. |
| `reset()` | Đưa chỉ số về 0. |

`QuizzlerApp` dùng `StatelessWidget` để thiết lập ứng dụng. `QuizPage` dùng `StatefulWidget` để giữ `QuizBrain` và `scoreKeeper`. Khi người dùng bấm **Đúng** hoặc **Sai**, `checkAnswer()` so sánh lựa chọn với đáp án và dùng `setState()` để thêm biểu tượng, đồng thời hiển thị câu tiếp theo. Ở câu cuối, hai nút tạm khóa để tránh bấm trùng. Sau 400 ms, bộ hẹn giờ gọi `reset()`, xóa `scoreKeeper` và mở lại hai nút. Bộ hẹn giờ được hủy khi rời màn hình.

Sửa hoặc thêm một đối tượng `Question` trong `_questionBank` tại `lib/quiz_brain.dart`. Thứ tự trong danh sách là thứ tự chơi. Giữ ít nhất một câu.

| # | Câu hỏi | Đáp án |
|---|---|---|
| 1 | Việt Nam có đường biên giới với Campuchia. | Đúng |
| 2 | Mặt Trời quay quanh Trái Đất. | Sai |
| 3 | Flutter sử dụng ngôn ngữ Dart. | Đúng |
| 4 | Một tuần có 8 ngày. | Sai |
| 5 | Tokyo là thủ đô của Nhật Bản. | Đúng |
| 6 | Một giờ có 100 phút. | Sai |
| 7 | Trái Đất có một vệ tinh tự nhiên là Mặt Trăng. | Đúng |
| 8 | Đà Nẵng là thủ đô của Việt Nam. | Sai |
| 9 | Một tam giác có ba cạnh. | Đúng |
| 10 | Thái Bình Dương là đại dương lớn nhất thế giới. | Đúng |

## Chạy ứng dụng

Mở CMD trong `D:\FLUTTER_LABS\lab06_quizzler`. Nếu CMD chưa nhận Flutter, chạy `set "PATH=D:\flutter_sdk\flutter_source\bin;%PATH%"`.

### Chrome

```cmd
flutter pub get
flutter run -d chrome --web-port=8087
```

Nhấn `q` để đóng phiên Chrome trước khi chạy Web Server trên cùng cổng.

### Safari trên iPhone

Kiểm tra cổng bằng `netstat -ano | findstr :8087`. Khi cổng trống, chạy lệnh sau và giữ terminal mở.

```cmd
flutter run -d web-server --web-hostname=0.0.0.0 --web-port=8087
```

Mở [http://localhost:8087](http://localhost:8087) trên máy tính. Kết nối iPhone cùng Wi-Fi. Dùng `ipconfig` để lấy IPv4 của card Wi-Fi Windows, rồi mở `http://IP-MAY-TINH:8087` trên Safari. Đây là bản Web. Build iOS native cần macOS và Xcode.

### Android thật và Hot Reload

Bật **Tùy chọn nhà phát triển** bằng cách nhấn **Số bản dựng** 7 lần. Bật **Gỡ lỗi USB**, cắm cáp dữ liệu, mở khóa máy và bấm **Cho phép**. Dùng ID từ `flutter devices` thay cho `DEVICE_ID`.

```cmd
"%LOCALAPPDATA%\Android\Sdk\platform-tools\adb.exe" devices
flutter devices
flutter run -d DEVICE_ID
```

Lưu thay đổi Dart rồi nhấn `r` trong phiên debug để Hot Reload. Dùng `q` để kết thúc.

## Kiểm thử và build

```cmd
dart format lib test
flutter analyze
flutter test
flutter build web
flutter build apk
```

Bản Web nằm ở `build/web/`. APK thử nghiệm nằm ở `build/app/outputs/flutter-apk/app-release.apk`. Tên app Android là **Quizzler** và application ID là `com.example.lab06_quizzler`. Dữ liệu câu hỏi nằm trong mã Dart và được đóng gói cùng app.
