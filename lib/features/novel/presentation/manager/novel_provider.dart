import 'dart:async';
import 'package:flutter/material.dart';
import '../../domain/entities/novel.dart';
import '../../domain/entities/chapter.dart';
import '../../domain/usecases/novel_usecases.dart';
import 'package:shared_preferences/shared_preferences.dart';

class NovelChunk {
  final int chapterIndex;
  final String text;
  NovelChunk(this.chapterIndex, this.text);
}

class NovelProvider extends ChangeNotifier {
  final GetNovels getNovelsUseCase;
  final SaveNovels saveNovelsUseCase;
  final ImportNovel importNovelUseCase;
  final LoadContent loadContentUseCase;

  List<NovelEntity> _novels = [];
  NovelEntity? _currentNovel;
  bool _isLoading = false;
  bool _isImporting = false;
  List<ChapterEntity> _chapters = [];
  List<NovelChunk> _allChunks = [];
  int _centerChunkIndex = 0;
  Timer? _saveTimer;

  List<NovelEntity> get novels => _novels;
  NovelEntity? get currentNovel => _currentNovel;
  bool get isLoading => _isLoading;
  bool get isImporting => _isImporting;
  List<ChapterEntity> get chapters => _chapters;
  List<NovelChunk> get allChunks => _allChunks;
  int get centerChunkIndex => _centerChunkIndex;

  NovelProvider({
    required this.getNovelsUseCase,
    required this.saveNovelsUseCase,
    required this.importNovelUseCase,
    required this.loadContentUseCase,
  }) {
    loadNovels();
  }

  @override
  void dispose() {
    _saveTimer?.cancel();
    super.dispose();
  }

  Future<void> loadNovels() async {
    _isLoading = true;
    notifyListeners();

    _novels = await getNovelsUseCase();

    final prefs = await SharedPreferences.getInstance();
    final currentId = prefs.getString('currentNovelId');
    if (currentId != null) {
      try {
        final novel = _novels.firstWhere((n) => n.id == currentId);
        await setCurrentNovel(novel);
      } catch (_) {}
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> setCurrentNovel(NovelEntity? novel) async {
    if (novel != null && (novel.content.isEmpty)) {
      _isLoading = true;
      notifyListeners();

      final content = await loadContentUseCase(novel.id);
      novel.content = content;
      _splitContentIntoChapters(content, novel.currentChapterIndex);

      _isLoading = false;
    } else if (novel != null) {
      _splitContentIntoChapters(novel.content, novel.currentChapterIndex);
    } else {
      _chapters = [];
      _allChunks = [];
      _centerChunkIndex = 0;
    }

    _currentNovel = novel;
    final prefs = await SharedPreferences.getInstance();
    if (novel != null) {
      prefs.setString('currentNovelId', novel.id);
    } else {
      prefs.remove('currentNovelId');
    }
    notifyListeners();
  }

  void _splitContentIntoChapters(String content, int startIndex) {
    _chapters = [];
    _allChunks = [];
    if (content.isEmpty) return;

    final regex = RegExp(
      r'^.*第[0-9零一二三四五六七八九十百千万]+[章回节卷集幕计].*$',
      multiLine: true,
    );
    final matches = regex.allMatches(content).toList();

    if (matches.isEmpty) {
      _chapters.add(ChapterEntity(title: '正文', content: content));
    } else {
      for (int i = 0; i < matches.length; i++) {
        final match = matches[i];

        if (i == 0 && match.start > 0) {
          final prefix = content.substring(0, match.start).trim();
          if (prefix.isNotEmpty) {
            _chapters.add(ChapterEntity(title: '前言/序', content: prefix));
          }
        }

        final title = match.group(0)!.trim();
        final startContent = match.end;
        final endContent = (i + 1 < matches.length)
            ? matches[i + 1].start
            : content.length;

        final chapterContent = content
            .substring(startContent, endContent)
            .trim();
        _chapters.add(
          ChapterEntity(title: title, content: '$title\n\n$chapterContent'),
        );
      }
    }

    if (_chapters.isEmpty) {
      _chapters.add(ChapterEntity(title: '正文', content: content));
    }

    const int chunkSize = 8000;
    for (int i = 0; i < _chapters.length; i++) {
      final chapterText = _chapters[i].content;
      for (int j = 0; j < chapterText.length; j += chunkSize) {
        int end = (j + chunkSize < chapterText.length)
            ? j + chunkSize
            : chapterText.length;
        _allChunks.add(NovelChunk(i, chapterText.substring(j, end)));
      }
    }

    if (startIndex >= 0 && startIndex < _chapters.length) {
      _centerChunkIndex = _allChunks.indexWhere(
        (c) => c.chapterIndex == startIndex,
      );
      if (_centerChunkIndex == -1) _centerChunkIndex = 0;
    } else {
      _centerChunkIndex = 0;
    }
  }

  Future<void> jumpToChapter(int index) async {
    if (_currentNovel != null && index >= 0 && index < _chapters.length) {
      final targetChunkIndex = _allChunks.indexWhere(
        (c) => c.chapterIndex == index,
      );
      if (targetChunkIndex != -1) {
        _centerChunkIndex = targetChunkIndex;
        _currentNovel!.currentChapterIndex = index;
        _currentNovel!.lastPosition = 0;

        notifyListeners();
        await saveNovelsUseCase(_novels);
      }
    }
  }

  void updateCurrentChapterLocally(int chapterIndex) {
    if (_currentNovel != null &&
        _currentNovel!.currentChapterIndex != chapterIndex &&
        chapterIndex >= 0 &&
        chapterIndex < _chapters.length) {
      _currentNovel!.currentChapterIndex = chapterIndex;
      notifyListeners();
      // Debounce saving to disk
      _saveTimer?.cancel();
      _saveTimer = Timer(const Duration(seconds: 2), () async {
        await saveNovelsUseCase(_novels);
      });
    }
  }

  Future<void> nextChapter() async {
    if (_currentNovel != null) {
      final nextIndex = _currentNovel!.currentChapterIndex + 1;
      if (nextIndex < _chapters.length) {
        await jumpToChapter(nextIndex);
      }
    }
  }

  Future<void> previousChapter() async {
    if (_currentNovel != null) {
      final prevIndex = _currentNovel!.currentChapterIndex - 1;
      if (prevIndex >= 0) {
        await jumpToChapter(prevIndex);
      }
    }
  }

  Future<void> importNewNovel() async {
    _isImporting = true;
    notifyListeners();

    try {
      final novel = await importNovelUseCase();
      if (novel != null) {
        _novels.add(novel);
        // During import we MUST save immediately to ensure content is written
        await saveNovelsUseCase(_novels);
        await setCurrentNovel(novel);
      }
    } catch (e) {
      debugPrint('Import Error: $e');
    } finally {
      _isImporting = false;
      notifyListeners();
    }
  }

  Future<void> deleteNovel(NovelEntity novel) async {
    _novels.removeWhere((n) => n.id == novel.id);
    if (_currentNovel?.id == novel.id) {
      await setCurrentNovel(null);
    }
    await saveNovelsUseCase(_novels);
    notifyListeners();
  }

  void updatePosition(int position) {
    if (_currentNovel != null) {
      _currentNovel!.lastPosition = position;
      _currentNovel!.lastRead = DateTime.now();

      // Debounce saving to disk (save every 2 seconds after scrolling stops)
      _saveTimer?.cancel();
      _saveTimer = Timer(const Duration(seconds: 2), () async {
        await saveNovelsUseCase(_novels);
      });
    }
  }
}
