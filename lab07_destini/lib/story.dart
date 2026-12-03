// Một Story chứa nội dung, hai lựa chọn và chỉ số để chuyển đoạn.
class Story {
  const Story({
    required this.storyTitle,
    required this.choice1,
    required this.choice2,
    required this.nextStory1,
    this.nextStory2,
  });

  final String storyTitle;
  final String choice1;
  final String choice2;
  final int nextStory1;
  final int? nextStory2;
}
