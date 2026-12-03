import 'package:flutter_test/flutter_test.dart';
import 'package:lab07_destini/story.dart';
import 'package:lab07_destini/story_brain.dart';

void main() {
  test('Story lưu văn bản, hai lựa chọn và đích có thể null', () {
    const story = Story(
      storyTitle: 'Đoạn kết',
      choice1: 'Bắt đầu lại',
      choice2: '',
      nextStory1: 0,
    );
    expect(story.storyTitle, 'Đoạn kết');
    expect(story.choice1, 'Bắt đầu lại');
    expect(story.choice2, isEmpty);
    expect(story.nextStory1, 0);
    expect(story.nextStory2, isNull);
  });

  test('Đoạn đầu, hai lựa chọn và nhánh về đoạn 1 hoặc 2', () {
    final brain = StoryBrain();
    expect(
      brain.getStory(),
      'Xe của bạn bị xẹp lốp trên một con đường vắng. Bạn quyết định đi nhờ xe. Một chiếc xe tải màu gỉ sét dừng lại bên cạnh bạn. Một người đàn ông với đôi mắt vô hồn mở cửa xe và hỏi: "Cần đi nhờ không?"',
    );
    expect(brain.getChoice1(), 'Đồng ý đi nhờ. Cảm ơn vì sự giúp đỡ!');
    expect(
      brain.getChoice2(),
      'Khoan đã, tốt hơn là tôi nên hỏi anh ta trước xem anh ta có phải là kẻ giết người không.',
    );
    expect(brain.buttonShouldBeVisible(), isTrue);
    brain.nextStory(2);
    expect(brain.getStory(), startsWith('Người đàn ông bật cười'));
    expect(brain.buttonShouldBeVisible(), isTrue);
    brain.nextStory(1);
    expect(brain.getStory(), startsWith('Bạn lên xe.'));
    brain.restart();
    brain.nextStory(1);
    expect(brain.getStory(), startsWith('Bạn lên xe.'));
  });

  test('Lựa chọn ngoài phạm vi giữ nguyên đoạn hiện tại', () {
    final brain = StoryBrain();
    final opening = brain.getStory();
    for (final choice in [-1, 0, 3, 100]) {
      brain.nextStory(choice);
      expect(brain.getStory(), opening);
    }
  });

  test('Nhánh 2 → 2 tới Story 3 rồi chơi lại', () {
    final brain = StoryBrain();
    final opening = brain.getStory();
    for (var round = 0; round < 2; round++) {
      for (final choice in [2, 2]) {
        expect(brain.buttonShouldBeVisible(), isTrue);
        brain.nextStory(choice);
      }
      expect(
        brain.getStory(),
        'Bạn quyết định không lên xe. Một lúc sau, xe cứu hộ đến và giúp bạn thay lốp. Bạn trở về nhà an toàn.',
      );
      expect(brain.getChoice1(), 'Bắt đầu lại');
      expect(brain.getChoice2(), isEmpty);
      expect(brain.buttonShouldBeVisible(), isFalse);
      brain.nextStory(2);
      expect(
        brain.getStory(),
        'Bạn quyết định không lên xe. Một lúc sau, xe cứu hộ đến và giúp bạn thay lốp. Bạn trở về nhà an toàn.',
      );
      brain.nextStory(1);
      expect(brain.getStory(), opening);
    }
  });

  test('Nhánh 1 → 1 tới Story 4 rồi chơi lại', () {
    final brain = StoryBrain();
    final opening = brain.getStory();
    for (var round = 0; round < 2; round++) {
      for (final choice in [1, 1]) {
        expect(brain.buttonShouldBeVisible(), isTrue);
        brain.nextStory(choice);
      }
      expect(
        brain.getStory(),
        'Người đàn ông mở chiếc hộp. Bên trong chỉ là những dụng cụ sửa xe. Ông ấy giúp bạn thay lốp và bạn cảm ơn ông ấy.',
      );
      expect(brain.getChoice1(), 'Bắt đầu lại');
      expect(brain.getChoice2(), isEmpty);
      expect(brain.buttonShouldBeVisible(), isFalse);
      brain.nextStory(2);
      expect(
        brain.getStory(),
        'Người đàn ông mở chiếc hộp. Bên trong chỉ là những dụng cụ sửa xe. Ông ấy giúp bạn thay lốp và bạn cảm ơn ông ấy.',
      );
      brain.nextStory(1);
      expect(brain.getStory(), opening);
    }
  });

  test('Nhánh 1 → 2 tới Story 5 rồi chơi lại', () {
    final brain = StoryBrain();
    final opening = brain.getStory();
    for (var round = 0; round < 2; round++) {
      for (final choice in [1, 2]) {
        expect(brain.buttonShouldBeVisible(), isTrue);
        brain.nextStory(choice);
      }
      expect(
        brain.getStory(),
        'Chiếc xe đưa bạn đến một trạm xăng gần đó. Bạn gọi người thân đến đón và kết thúc chuyến phiêu lưu.',
      );
      expect(brain.getChoice1(), 'Bắt đầu lại');
      expect(brain.getChoice2(), isEmpty);
      expect(brain.buttonShouldBeVisible(), isFalse);
      brain.nextStory(2);
      expect(
        brain.getStory(),
        'Chiếc xe đưa bạn đến một trạm xăng gần đó. Bạn gọi người thân đến đón và kết thúc chuyến phiêu lưu.',
      );
      brain.nextStory(1);
      expect(brain.getStory(), opening);
    }
  });

  test('Nhánh 2 → 1 → 1 tới Story 4 rồi chơi lại', () {
    final brain = StoryBrain();
    final opening = brain.getStory();
    for (var round = 0; round < 2; round++) {
      for (final choice in [2, 1, 1]) {
        expect(brain.buttonShouldBeVisible(), isTrue);
        brain.nextStory(choice);
      }
      expect(
        brain.getStory(),
        'Người đàn ông mở chiếc hộp. Bên trong chỉ là những dụng cụ sửa xe. Ông ấy giúp bạn thay lốp và bạn cảm ơn ông ấy.',
      );
      expect(brain.getChoice1(), 'Bắt đầu lại');
      expect(brain.getChoice2(), isEmpty);
      expect(brain.buttonShouldBeVisible(), isFalse);
      brain.nextStory(2);
      expect(
        brain.getStory(),
        'Người đàn ông mở chiếc hộp. Bên trong chỉ là những dụng cụ sửa xe. Ông ấy giúp bạn thay lốp và bạn cảm ơn ông ấy.',
      );
      brain.nextStory(1);
      expect(brain.getStory(), opening);
    }
  });

  test('Nhánh 2 → 1 → 2 tới Story 5 rồi chơi lại', () {
    final brain = StoryBrain();
    final opening = brain.getStory();
    for (var round = 0; round < 2; round++) {
      for (final choice in [2, 1, 2]) {
        expect(brain.buttonShouldBeVisible(), isTrue);
        brain.nextStory(choice);
      }
      expect(
        brain.getStory(),
        'Chiếc xe đưa bạn đến một trạm xăng gần đó. Bạn gọi người thân đến đón và kết thúc chuyến phiêu lưu.',
      );
      expect(brain.getChoice1(), 'Bắt đầu lại');
      expect(brain.getChoice2(), isEmpty);
      expect(brain.buttonShouldBeVisible(), isFalse);
      brain.nextStory(2);
      expect(
        brain.getStory(),
        'Chiếc xe đưa bạn đến một trạm xăng gần đó. Bạn gọi người thân đến đón và kết thúc chuyến phiêu lưu.',
      );
      brain.nextStory(1);
      expect(brain.getStory(), opening);
    }
  });
}
