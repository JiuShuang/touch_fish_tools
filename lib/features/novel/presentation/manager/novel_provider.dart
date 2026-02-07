import 'dart:async';
import 'package:flutter/material.dart';
import '../../domain/entities/novel.dart';
import '../../domain/usecases/novel_usecases.dart';
import 'package:shared_preferences/shared_preferences.dart';

class NovelProvider extends ChangeNotifier {
  final GetNovels getNovelsUseCase;
  final SaveNovels saveNovelsUseCase;
  final ImportNovel importNovelUseCase;
  final LoadContent loadContentUseCase;

  List<NovelEntity> _novels = [];
  NovelEntity? _currentNovel;
  bool _isLoading = false;
  bool _isImporting = false;
  List<String> _contentChunks = [];
  Timer? _saveTimer;

  List<NovelEntity> get novels => _novels;
  NovelEntity? get currentNovel => _currentNovel;
  bool get isLoading => _isLoading;
  bool get isImporting => _isImporting;
  List<String> get contentChunks => _contentChunks;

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
      _splitContentIntoChunks(content);

      _isLoading = false;
    } else if (novel != null) {
      _splitContentIntoChunks(novel.content);
    } else {
      _contentChunks = [];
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

  void _splitContentIntoChunks(String content) {
    // Increased chunk size slightly for better desktop performance
    _contentChunks = [];
    const int chunkSize = 8000;
    for (int i = 0; i < content.length; i += chunkSize) {
      int end = (i + chunkSize < content.length)
          ? i + chunkSize
          : content.length;
      _contentChunks.add(content.substring(i, end));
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
