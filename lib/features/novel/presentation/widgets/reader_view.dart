import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:provider/provider.dart';
import '../../../../core/settings/app_settings.dart';
import '../manager/novel_provider.dart';

class ReaderView extends StatefulWidget {
  const ReaderView({super.key});

  @override
  State<ReaderView> createState() => _ReaderViewState();
}

class _ReaderViewState extends State<ReaderView>
    with SingleTickerProviderStateMixin {
  late ScrollController _scrollController;
  late Ticker _ticker;
  double _lastElapsed = 0;

  final Key _centerKey = const ValueKey('center_sliver');
  final GlobalKey _scrollViewKey = GlobalKey();
  final Map<int, GlobalKey> _chunkKeys = {};

  @override
  void initState() {
    super.initState();
    final provider = context.read<NovelProvider>();
    _scrollController = ScrollController(
      initialScrollOffset: provider.currentNovel?.lastPosition.toDouble() ?? 0,
    );
    _scrollController.addListener(_onScroll);

    _ticker = createTicker(_handleTick);
    _updateTickerState();
  }

  void _onScroll() {
    final provider = context.read<NovelProvider>();
    provider.updatePosition(_scrollController.offset.toInt());

    if (_scrollController.hasClients) {
      // Intentionally empty for potential future logic relying on scroll edges
    }

    if (_scrollViewKey.currentContext != null) {
      final scrollBox =
          _scrollViewKey.currentContext!.findRenderObject() as RenderBox?;
      if (scrollBox != null) {
        int? bestChunkIndex;
        for (final entry in _chunkKeys.entries) {
          final key = entry.value;
          final ctx = key.currentContext;
          if (ctx != null) {
            final box = ctx.findRenderObject() as RenderBox?;
            if (box != null && box.hasSize) {
              final position = box.localToGlobal(
                Offset.zero,
                ancestor: scrollBox,
              );
              if (position.dy <= 100 && (position.dy + box.size.height) > 100) {
                bestChunkIndex = entry.key;
                break;
              }
            }
          }
        }
        if (bestChunkIndex != null) {
          final chapterIndex = provider.allChunks[bestChunkIndex].chapterIndex;
          if (provider.currentNovel?.currentChapterIndex != chapterIndex) {
            provider.updateCurrentChapterLocally(chapterIndex);
          }
        }
      }
    }
  }

  void _handleTick(Duration elapsed) {
    if (!mounted) return;
    final settings = context.read<AppSettings>();
    if (!settings.isAutoScrollEnabled) return;

    final double elapsedSeconds =
        (elapsed.inMicroseconds - _lastElapsed) / 1000000.0;
    _lastElapsed = elapsed.inMicroseconds.toDouble();

    if (_scrollController.hasClients) {
      final double currentOffset = _scrollController.offset;
      final double maxScroll = _scrollController.position.maxScrollExtent;

      if (currentOffset < maxScroll) {
        final double delta = settings.autoScrollSpeed * elapsedSeconds;
        _scrollController.jumpTo(currentOffset + delta);
      } else {
        settings.setAutoScrollEnabled(false);
      }
    }
  }

  void _updateTickerState() {
    final settings = context.read<AppSettings>();
    if (settings.isAutoScrollEnabled) {
      if (!_ticker.isActive) {
        _lastElapsed = 0;
        _ticker.start();
      }
    } else {
      if (_ticker.isActive) {
        _ticker.stop();
      }
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _updateTickerState();
  }

  @override
  void dispose() {
    _ticker.dispose();
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<NovelProvider>();
    final settings = context.watch<AppSettings>();
    final novel = provider.currentNovel;

    if (novel == null) return const SizedBox.shrink();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _updateTickerState();
        if (novel.lastPosition == 0 &&
            _scrollController.hasClients &&
            _scrollController.offset > 0) {
          _scrollController.jumpTo(0);
        }
      }
    });

    final isDark = settings.backgroundColor.computeLuminance() < 0.5;
    final textColor = isDark ? Colors.white : Colors.black;

    return Stack(
      children: [
        ScrollConfiguration(
          behavior: ScrollConfiguration.of(context).copyWith(scrollbars: false),
          child: CustomScrollView(
            key: _scrollViewKey,
            controller: _scrollController,
            center: _centerKey,
            slivers: [
              SliverList(
                delegate: SliverChildBuilderDelegate((context, index) {
                  final chunkIndex = provider.centerChunkIndex - 1 - index;
                  if (chunkIndex < 0) return null;
                  return _buildChunk(chunkIndex, provider, settings, textColor);
                }),
              ),
              SliverList(
                key: _centerKey,
                delegate: SliverChildBuilderDelegate((context, index) {
                  final chunkIndex = provider.centerChunkIndex + index;
                  if (chunkIndex >= provider.allChunks.length) return null;
                  return _buildChunk(chunkIndex, provider, settings, textColor);
                }),
              ),
            ],
          ),
        ),
        // Premium Minimal Toolbar
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: Container(
            height: 40,
            padding: const EdgeInsets.symmetric(horizontal: 8),
            decoration: const BoxDecoration(color: Colors.transparent),
            child: Row(
              children: [
                IconButton(
                  icon: Icon(
                    Icons.arrow_back_ios_new_rounded,
                    size: 16,
                    color: textColor.withOpacity(0.4),
                  ),
                  onPressed: () => provider.setCurrentNovel(null),
                  hoverColor: textColor.withOpacity(0.05),
                ),
                IconButton(
                  icon: Icon(
                    Icons.format_list_bulleted_rounded,
                    size: 16,
                    color: textColor.withOpacity(0.4),
                  ),
                  onPressed: () {
                    _showChapterList(context, provider);
                  },
                  hoverColor: textColor.withOpacity(0.05),
                ),
                Expanded(
                  child: Text(
                    novel.currentChapterIndex < provider.chapters.length
                        ? provider.chapters[novel.currentChapterIndex].title
                        : '',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 12,
                      color: textColor.withOpacity(0.4),
                      fontWeight: FontWeight.w500,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (settings.isAutoScrollEnabled)
                  Container(
                    margin: const EdgeInsets.only(right: 12),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.blue.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: const Text(
                      'AUTO-SCROLLING',
                      style: TextStyle(
                        fontSize: 8,
                        color: Colors.blue,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildChunk(
    int chunkIndex,
    NovelProvider provider,
    AppSettings settings,
    Color textColor,
  ) {
    final topPad = (chunkIndex == 0) ? 60.0 : 0.0;
    final botPad = (chunkIndex == provider.allChunks.length - 1) ? 60.0 : 0.0;

    return Container(
      key: _chunkKeys.putIfAbsent(chunkIndex, () => GlobalKey()),
      padding: EdgeInsets.only(
        left: 24,
        right: 24,
        top: topPad,
        bottom: botPad,
      ),
      child: SelectableText(
        provider.allChunks[chunkIndex].text,
        style: TextStyle(
          fontSize: settings.fontSize,
          height: 1.85,
          color: textColor.withOpacity(0.85),
          letterSpacing: 0.2,
          fontFamily: Platform.isMacOS ? 'PingFang SC' : 'Source Han Sans',
        ),
      ),
    );
  }

  void _showChapterList(BuildContext context, NovelProvider provider) {
    final settings = context.read<AppSettings>();
    final isDark = settings.backgroundColor.computeLuminance() < 0.5;
    final textColor = isDark ? Colors.white : Colors.black;

    showModalBottomSheet(
      context: context,
      backgroundColor: settings.backgroundColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) {
        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Text(
                '章节目录',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: textColor,
                ),
              ),
            ),
            Expanded(
              child: ListView.builder(
                itemCount: provider.chapters.length,
                itemBuilder: (context, index) {
                  final isCurrent =
                      index == provider.currentNovel?.currentChapterIndex;
                  return ListTile(
                    title: Text(
                      provider.chapters[index].title,
                      style: TextStyle(
                        color: isCurrent ? Colors.blue : textColor,
                        fontWeight: isCurrent
                            ? FontWeight.bold
                            : FontWeight.normal,
                      ),
                    ),
                    onTap: () {
                      provider.jumpToChapter(index).then((_) {
                        if (mounted && _scrollController.hasClients) {
                          _scrollController.jumpTo(0);
                        }
                      });
                      Navigator.pop(context);
                    },
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }
}
