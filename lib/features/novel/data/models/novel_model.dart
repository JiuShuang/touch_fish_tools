import 'dart:convert';
import '../../domain/entities/novel.dart';

class NovelModel extends NovelEntity {
  NovelModel({
    required super.id,
    required super.title,
    super.content = '',
    super.lastPosition = 0,
    super.currentChapterIndex = 0,
    required super.lastRead,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      // Metadata only to save space, content is in file system
      'lastPosition': lastPosition,
      'currentChapterIndex': currentChapterIndex,
      'lastRead': lastRead.millisecondsSinceEpoch,
    };
  }

  factory NovelModel.fromMap(Map<String, dynamic> map) {
    return NovelModel(
      id: map['id'] ?? '',
      title: map['title'] ?? '',
      content: map['content'] ?? '',
      lastPosition: map['lastPosition'] ?? 0,
      currentChapterIndex: map['currentChapterIndex'] ?? 0,
      lastRead: DateTime.fromMillisecondsSinceEpoch(
        map['lastRead'] ?? DateTime.now().millisecondsSinceEpoch,
      ),
    );
  }

  String toJson() => json.encode(toMap());

  factory NovelModel.fromJson(String source) =>
      NovelModel.fromMap(json.decode(source));

  factory NovelModel.fromEntity(NovelEntity entity) {
    return NovelModel(
      id: entity.id,
      title: entity.title,
      content: entity.content,
      lastPosition: entity.lastPosition,
      currentChapterIndex: entity.currentChapterIndex,
      lastRead: entity.lastRead,
    );
  }
}
