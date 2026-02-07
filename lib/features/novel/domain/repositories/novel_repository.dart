import '../entities/novel.dart';

abstract class NovelRepository {
  Future<List<NovelEntity>> getNovels();
  Future<void> saveNovels(List<NovelEntity> novels);
  Future<NovelEntity?> importNovel();
  Future<String> loadContent(String id);
}
