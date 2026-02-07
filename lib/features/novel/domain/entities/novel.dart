class NovelEntity {
  final String id;
  final String title;
  String content;
  int lastPosition;
  DateTime lastRead;

  NovelEntity({
    required this.id,
    required this.title,
    this.content = '',
    this.lastPosition = 0,
    required this.lastRead,
  });
}
