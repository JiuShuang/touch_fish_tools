import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../manager/novel_provider.dart';

class LibraryView extends StatelessWidget {
  const LibraryView({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<NovelProvider>();
    final primaryColor = Theme.of(context).primaryColor;

    return Column(
      children: [
        Container(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
          alignment: Alignment.centerLeft,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                '我的书架',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '共 ${provider.novels.length} 本藏书',
                style: const TextStyle(fontSize: 11, color: Colors.grey),
              ),
            ],
          ),
        ),
        if (provider.isLoading)
          const Expanded(
            child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
          )
        else if (provider.novels.isEmpty)
          Expanded(
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.auto_stories_outlined,
                    size: 64,
                    color: primaryColor.withOpacity(0.1),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    '书架由于空空如也',
                    style: TextStyle(color: Colors.grey, fontSize: 13),
                  ),
                  const SizedBox(height: 4),
                  TextButton(
                    onPressed: provider.importNewNovel,
                    child: Text(
                      '立即开始你的阅读之旅',
                      style: TextStyle(color: primaryColor),
                    ),
                  ),
                ],
              ),
            ),
          )
        else
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              itemCount: provider.novels.length,
              itemBuilder: (context, index) {
                final novel = provider.novels[index];
                return _buildNovelCard(context, novel, provider, primaryColor);
              },
            ),
          ),
        _buildImportAction(provider, primaryColor),
      ],
    );
  }

  Widget _buildNovelCard(
    BuildContext context,
    var novel,
    NovelProvider provider,
    Color primaryColor,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.02),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.black.withOpacity(0.03)),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        title: Text(
          novel.title,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4.0),
          child: Row(
            children: [
              Text(
                '最近阅读: ${novel.lastRead.toString().substring(5, 16)}',
                style: const TextStyle(fontSize: 10, color: Colors.grey),
              ),
              const SizedBox(width: 8),
              if (novel.lastPosition > 0)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 4,
                    vertical: 1,
                  ),
                  decoration: BoxDecoration(
                    color: primaryColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    '已读至续位',
                    style: TextStyle(fontSize: 8, color: primaryColor),
                  ),
                ),
            ],
          ),
        ),
        onTap: () => provider.setCurrentNovel(novel),
        trailing: IconButton(
          icon: const Icon(
            Icons.delete_outline_rounded,
            size: 18,
            color: Colors.redAccent,
          ),
          onPressed: () => provider.deleteNovel(novel),
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints(),
          hoverColor: Colors.red.withOpacity(0.05),
          splashRadius: 18,
        ),
      ),
    );
  }

  Widget _buildImportAction(NovelProvider provider, Color primaryColor) {
    return Padding(
      padding: const EdgeInsets.all(20.0),
      child: provider.isImporting
          ? const Column(
              children: [
                SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
                SizedBox(height: 10),
                Text(
                  '正在接入知识库...',
                  style: TextStyle(fontSize: 11, color: Colors.blue),
                ),
              ],
            )
          : InkWell(
              onTap: provider.importNewNovel,
              borderRadius: BorderRadius.circular(10),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 14),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [primaryColor, primaryColor.withOpacity(0.8)],
                  ),
                  borderRadius: BorderRadius.circular(10),
                  boxShadow: [
                    BoxShadow(
                      color: primaryColor.withOpacity(0.3),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.add_circle_outline_rounded,
                      color: Colors.white,
                      size: 20,
                    ),
                    SizedBox(width: 10),
                    Text(
                      '导入本地书籍文档',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
