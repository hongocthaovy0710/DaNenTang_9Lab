import 'story.dart';

// StoryBrain giữ dữ liệu và điều hướng theo lựa chọn của người đọc.
class StoryBrain {
  // Mỗi phần tử là một đoạn. Các đích trong dữ liệu là chỉ số từ 0.
  final List<Story> _storyData = const [
    Story(
      storyTitle: 'Xe của bạn bị xẹp lốp trên một con đường vắng. Bạn quyết định đi nhờ xe. Một chiếc xe tải màu gỉ sét dừng lại bên cạnh bạn. Một người đàn ông với đôi mắt vô hồn mở cửa xe và hỏi: "Cần đi nhờ không?"',
      choice1: 'Đồng ý đi nhờ. Cảm ơn vì sự giúp đỡ!',
      choice2: 'Khoan đã, tốt hơn là tôi nên hỏi anh ta trước xem anh ta có phải là kẻ giết người không.',
      nextStory1: 2,
      nextStory2: 1,
    ),
    Story(
      storyTitle: 'Người đàn ông bật cười và nói rằng ông ấy chỉ đang trên đường về nhà. Ông ấy tiếp tục mời bạn lên xe.',
      choice1: 'Được rồi, tôi sẽ đi cùng ông.',
      choice2: 'Không, tôi sẽ tự tìm cách khác.',
      nextStory1: 2,
      nextStory2: 3,
    ),
    Story(
      storyTitle: 'Bạn lên xe. Trong lúc di chuyển, bạn nhìn thấy một chiếc hộp bí ẩn bên cạnh ghế ngồi.',
      choice1: 'Hỏi người đàn ông về chiếc hộp.',
      choice2: 'Im lặng và tiếp tục chuyến đi.',
      nextStory1: 4,
      nextStory2: 5,
    ),
    Story(
      storyTitle: 'Bạn quyết định không lên xe. Một lúc sau, xe cứu hộ đến và giúp bạn thay lốp. Bạn trở về nhà an toàn.',
      choice1: 'Bắt đầu lại',
      choice2: '',
      nextStory1: 0,
    ),
    Story(
      storyTitle: 'Người đàn ông mở chiếc hộp. Bên trong chỉ là những dụng cụ sửa xe. Ông ấy giúp bạn thay lốp và bạn cảm ơn ông ấy.',
      choice1: 'Bắt đầu lại',
      choice2: '',
      nextStory1: 0,
    ),
    Story(
      storyTitle: 'Chiếc xe đưa bạn đến một trạm xăng gần đó. Bạn gọi người thân đến đón và kết thúc chuyến phiêu lưu.',
      choice1: 'Bắt đầu lại',
      choice2: '',
      nextStory1: 0,
    ),
  ];

  // Chỉ số đoạn đang hiển thị. Đoạn mở đầu ở vị trí 0.
  int _storyNumber = 0;

  Story get _currentStory => _storyData[_storyNumber];

  String getStory() => _currentStory.storyTitle;

  String getChoice1() => _currentStory.choice1;

  String getChoice2() => _currentStory.choice2;

  bool _isValidIndex(int? index) {
    return index != null && index >= 0 && index < _storyData.length;
  }

  // Lấy đích từ dữ liệu, rồi chỉ chuyển khi chỉ số hợp lệ.
  void nextStory(int choiceNumber) {
    final story = _currentStory;
    final destination = switch (choiceNumber) {
      1 => story.nextStory1,
      2 => story.nextStory2,
      _ => null,
    };

    if (destination == null || !_isValidIndex(destination)) return;
    _storyNumber = destination;
  }

  // nextStory2 bằng null ở đoạn kết, nên nút thứ hai được ẩn.
  bool buttonShouldBeVisible() {
    return getChoice2().isNotEmpty && _isValidIndex(_currentStory.nextStory2);
  }

  // Bắt đầu lại từ đoạn mở đầu.
  void restart() {
    _storyNumber = 0;
  }
}
