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
  final ValueNotifier<String> _progressNotifier = ValueNotifier('0.0%');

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
    context.read<NovelProvider>().updatePosition(
      _scrollController.offset.toInt(),
    );
    if (_scrollController.hasClients &&
        _scrollController.position.maxScrollExtent > 0) {
      final double progress =
          (_scrollController.offset /
              _scrollController.position.maxScrollExtent) *
          100;
      _progressNotifier.value = '${progress.toStringAsFixed(1)}%';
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
    _progressNotifier.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<NovelProvider>();
    final settings = context.watch<AppSettings>();
    final novel = provider.currentNovel;

    if (novel == null) return const SizedBox.shrink();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _updateTickerState();
    });

    final isDark = settings.backgroundColor.computeLuminance() < 0.5;
    final textColor = isDark ? Colors.white : Colors.black;

    return Stack(
      children: [
        ScrollConfiguration(
          behavior: ScrollConfiguration.of(context).copyWith(scrollbars: false),
          child: ListView.builder(
            controller: _scrollController,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 60),
            itemCount: provider.contentChunks.length,
            itemBuilder: (context, index) {
              return SelectableText(
                provider.contentChunks[index],
                style: TextStyle(
                  fontSize: settings.fontSize,
                  height: 1.85,
                  color: textColor.withOpacity(0.85),
                  letterSpacing: 0.2,
                  fontFamily: Platform.isMacOS
                      ? 'PingFang SC'
                      : 'Source Han Sans',
                ),
              );
            },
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
                const Spacer(),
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
        // Progress Indicator (Bottom Right)
        Positioned(
          bottom: 20,
          right: 20,
          child: ValueListenableBuilder<String>(
            valueListenable: _progressNotifier,
            builder: (context, value, child) {
              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: textColor.withOpacity(0.05),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  value,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w500,
                    color: textColor.withOpacity(0.4),
                    fontFamily: 'SF Pro Display',
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
