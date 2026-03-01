class NovelEntity {
  final String id;
  final String title;
  String content;
  int lastPosition; // This represents scroll offset in the current chapter
  int currentChapterIndex; // Added to track current chapter
  DateTime lastRead;

  NovelEntity({
    required this.id,
    required this.title,
    this.content = '',
    this.lastPosition = 0,
    this.currentChapterIndex = 0,
    required this.lastRead,
  });
}
