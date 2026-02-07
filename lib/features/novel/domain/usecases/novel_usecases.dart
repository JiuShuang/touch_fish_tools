import '../entities/novel.dart';
import '../repositories/novel_repository.dart';

class GetNovels {
  final NovelRepository repository;
  GetNovels(this.repository);
  Future<List<NovelEntity>> call() => repository.getNovels();
}

class SaveNovels {
  final NovelRepository repository;
  SaveNovels(this.repository);
  Future<void> call(List<NovelEntity> novels) => repository.saveNovels(novels);
}

class ImportNovel {
  final NovelRepository repository;
  ImportNovel(this.repository);
  Future<NovelEntity?> call() => repository.importNovel();
}

class LoadContent {
  final NovelRepository repository;
  LoadContent(this.repository);
  Future<String> call(String id) => repository.loadContent(id);
}
