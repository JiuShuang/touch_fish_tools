import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../manager/novel_provider.dart';
import '../widgets/library_view.dart';
import '../widgets/reader_view.dart';

class NovelPage extends StatelessWidget {
  const NovelPage({super.key});

  @override
  Widget build(BuildContext context) {
    // Only watch what we strictly need or the whole page rebuilds
    final novelProvider = context.watch<NovelProvider>();

    // This logic was previously in HomePage
    return novelProvider.currentNovel == null
        ? const LibraryView()
        : const ReaderView();
  }
}
