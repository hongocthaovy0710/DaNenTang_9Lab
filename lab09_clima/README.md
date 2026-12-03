# Flutter Lab 9 – Clima

Clima xem thời tiết hiện tại theo tên thành phố hoặc vị trí của thiết bị. Bài thực hành dùng Flutter, Material Design, HTTP, JSON, quyền vị trí và quản lý trạng thái với StatefulWidget.

## Mã nguồn

| Tệp | Vai trò |
| --- | --- |
| lib/main.dart, lib/constants.dart | Khởi tạo MaterialApp, chủ đề, màu và kiểu chữ dùng chung |
| lib/screens/weather_page.dart | Ô nhập, Search, trạng thái tải/lỗi, kết quả và nút định vị |
| lib/widgets/weather_info_card.dart | Thẻ dùng chung cho độ ẩm, gió, Min Temp và Max Temp |
| lib/services/networking.dart | NetworkHelper dùng http 1.6.0 để gửi GET qua HTTPS, giới hạn thời gian chờ, kiểm tra mã HTTP và giải mã JSON |
| lib/services/location.dart | Location dùng geolocator 14.1.2 để kiểm tra dịch vụ, xin quyền trong lúc dùng ứng dụng và lấy một tọa độ |
| lib/services/weather_model.dart | WeatherModel ghép các dịch vụ, chọn kết quả theo mã quốc gia và ánh xạ mã điều kiện vào Material Icons |
| lib/models/weather_data.dart | WeatherData.fromJson đọc cấu trúc JSON thành các trường Dart có kiểu rõ ràng |
| test/ | Kiểm thử mock HTTP, fake quyền vị trí, model, widget và các kích thước màn hình |

**Tìm theo thành phố:** Clima ưu tiên OpenWeatherMap Geocoding. Khi dịch vụ này trả 401 và có khóa WeatherAPI.com, Clima dùng WeatherAPI Search để lấy tọa độ rồi gọi OpenWeatherMap Current Weather. Với Đà Nẵng, luồng dự phòng tra mã IATA `DAD` vì tìm theo tên cho tọa độ sai. [WeatherAPI Search](https://www.weatherapi.com/docs/) · [OpenWeatherMap Current Weather](https://openweathermap.org/api/current)

Nhập Hanoi, Da Nang, London, Tokyo hoặc tên có dấu như Đà Nẵng nếu dịch vụ có kết quả. Search và Enter cùng xử lý khoảng trắng và chặn chuỗi rỗng. Dùng Hanoi,VN để chọn quốc gia. Nếu nhập tên trùng và thiếu mã quốc gia, ứng dụng dùng kết quả đầu của Geocoding.

**Tìm theo vị trí:** nút Use current location lấy latitude và longitude một lần. Android khai báo quyền INTERNET, ACCESS_COARSE_LOCATION và ACCESS_FINE_LOCATION trong manifest chính. Quyền vị trí gần đúng được hỗ trợ. iOS có mô tả quyền khi dùng ứng dụng. Chức năng tìm theo tên vẫn khả dụng khi thiếu quyền vị trí.

**Dữ liệu:** Geocoding đi từ tên sang tọa độ. Current Weather trả dữ liệu trực tiếp cho tọa độ từ Geocoding hoặc thiết bị. App đọc JSON bằng jsonDecode, rồi factory WeatherData.fromJson kiểm tra trường bắt buộc. units=metric cung cấp °C và m/s. Giờ thành phố là giờ UTC tại lúc nhận dữ liệu cộng timezone (giây). Min Temp và Max Temp là số liệu tại thời điểm hiện tại của API. Thiếu một trong hai hiển thị N/A. [Geocoding API](https://openweathermap.org/api/geocoding-api) · [Current Weather API](https://openweathermap.org/api/current)

**Trạng thái:** async/await giữ giao diện phản hồi trong khi chờ Future. StatefulWidget dùng setState() cho loading, dữ liệu và lỗi. Chỉ một yêu cầu chạy tại một thời điểm. Nếu tra cứu mới lỗi, dữ liệu trước được gắn nhãn. Kiểm tra mounted sau khi chờ và giải phóng controller, HTTP client bằng dispose().

## Cấu hình API key

1. [Tạo tài khoản OpenWeatherMap](https://home.openweathermap.org/users/sign_up) và xác minh email.
2. Mở [API keys](https://home.openweathermap.org/api_keys), lấy khóa cá nhân và đợi kích hoạt nếu vừa tạo.
3. Từ thư mục project, dùng PowerShell sao chép tệp mẫu.

~~~powershell
if (!(Test-Path config.local.json)) { Copy-Item config.example.json config.local.json }
~~~

4. Mở config.local.json trên máy và thay YOUR_API_KEY_HERE bằng khóa cá nhân. config.local.json nằm trong .gitignore. Điền thêm `WEATHERAPI_API_KEY` nếu dùng tìm kiếm dự phòng. Khởi động lại phiên Flutter sau khi sửa khóa.

Current Weather và Geocoding được OpenWeatherMap liệt kê trong gói Free. Lab dùng hai endpoint /geo/1.0/direct và /data/2.5/weather. [Gói OpenWeatherMap](https://openweathermap.org/price)

dart-define tránh đưa khóa vào mã nguồn Git, nhưng người có bản build client vẫn có thể trích xuất khóa. Giữ các bản build chứa khóa ở phạm vi kiểm thử cá nhân. Nếu sau này triển khai công khai, đặt khóa ở backend proxy.

## Chạy Lab 9

Mở PowerShell tại D:\FLUTTER_LABS\lab09_clima. Nếu terminal chưa nhận flutter, thêm SDK vào PATH của terminal hiện tại.

~~~powershell
Set-Location D:\FLUTTER_LABS\lab09_clima
$env:Path = "D:\flutter_sdk\flutter_source\bin;$env:Path"
flutter pub get
flutter run -d chrome --web-port=8090 --dart-define-from-file=config.local.json
~~~

Dùng q để dừng phiên Chrome trước khi chuyển sang Web Server cùng cổng.

~~~powershell
flutter run -d web-server --web-hostname=0.0.0.0 --web-port=8090 --dart-define-from-file=config.local.json
~~~

Nếu chưa cấu hình khóa, có thể chạy lệnh bỏ tham số --dart-define-from-file=config.local.json. Giao diện sẽ hướng dẫn cấu hình.

Khi đã thêm khóa, dừng phiên Clima đang chạy trước khi mở lại ở cổng 8090. Nếu Clima chạy nền, dùng netstat -ano -p tcp | findstr :8090 để lấy PID ở dòng LISTENING. Kiểm tra PID đó bằng Get-CimInstance Win32_Process -Filter "ProcessId = PID". Chỉ dừng bằng Stop-Process -Id PID sau khi xác nhận CommandLine thuộc phiên Flutter Web Server của Clima trên cổng 8090.

- **Windows:** mở http://localhost:8090.
- **iPhone Safari:** kết nối cùng Wi-Fi, dùng ipconfig để tìm IPv4 của Wi-Fi trên Windows, rồi mở http://IP-CUA-WINDOWS:8090 trên iPhone. Định vị trên Web cần HTTPS hoặc localhost, nên HTTP qua IP nội bộ chỉ phù hợp để thử luồng tìm thành phố. [Geolocation](https://developer.mozilla.org/en-US/docs/Web/API/Geolocation_API) · [Secure contexts](https://developer.mozilla.org/en-US/docs/Web/Security/Defenses/Secure_Contexts)
- **Android thật:** bật Tùy chọn nhà phát triển và Gỡ lỗi USB, cắm cáp dữ liệu, mở khóa điện thoại và chấp nhận hộp thoại tin cậy. Dùng adb devices và flutter devices để lấy ID. Có thể dùng Wireless Debugging nếu ADB đã ghép đôi.

~~~powershell
flutter devices
flutter run -d DEVICE_ID --dart-define-from-file=config.local.json
~~~

Dùng r để Hot Reload và q để dừng. Android native xin quyền vị trí khi nhấn nút.

## Kiểm thử và build

~~~powershell
dart format lib test
flutter analyze
flutter test
flutter build web --dart-define-from-file=config.local.json
flutter build apk --dart-define-from-file=config.local.json
~~~

Bỏ tham số --dart-define-from-file nếu chỉ kiểm tra khả năng build. Web được tạo trong build/web. APK nằm ở build/app/outputs/flutter-apk/app-release.apk và dùng khóa ký debug để cài thử. Tên Android là Clima, ID là com.example.lab09_clima. Build iOS native cần macOS.

Kiểm thử tự động mô phỏng phản hồi của OpenWeatherMap và trạng thái quyền GPS. Để kiểm thử thực tế với khóa đã kích hoạt, tìm Hanoi,VN, Da Nang,VN, London,GB và Tokyo,JP. Trên Android, thử cho phép và từ chối quyền vị trí, sau đó kiểm tra tìm thành phố vẫn dùng được.

| Tình huống | Cách xử lý |
| --- | --- |
| Thiếu khóa hoặc HTTP 401 | Kiểm tra config.local.json, khóa đã kích hoạt và lệnh chạy có dart-define |
| Thành phố không tìm thấy | Thử tên khác hoặc thêm mã quốc gia như Hanoi,VN |
| GPS tắt hoặc bị từ chối | Bật dịch vụ vị trí, xem quyền của Clima trong cài đặt, hoặc tìm theo tên |
| Không kết nối hoặc hết thời gian | Kiểm tra mạng rồi tìm lại |
| HTTP 429 hoặc dịch vụ tạm lỗi | Chờ rồi thử lại |


## Ảnh giao diện

Các ảnh Chrome dưới đây ghi lại trạng thái trước khi cấu hình khóa.

- [Desktop 1280 × 800](screenshots/desktop-setup.png)
- [Mobile 390 × 844](screenshots/mobile-setup.png)