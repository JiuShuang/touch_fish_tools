import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:window_manager/window_manager.dart';
import '../../../../core/settings/app_settings.dart';
import '../manager/novel_provider.dart';
import '../widgets/settings_dialog.dart';
import '../widgets/disguise_view.dart';
import 'novel_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<AppSettings>();
    final novelProvider = context.watch<NovelProvider>();

    // If in boss mode AND the window is somehow visible, show disguise
    if (settings.isBossMode) {
      return const Scaffold(
        backgroundColor: Colors.transparent,
        body: DisguiseView(),
      );
    }

    final displayColor = settings.backgroundColor.withOpacity(settings.opacity);
    final isDarkBackground = settings.backgroundColor.computeLuminance() < 0.5;
    final textColor = isDarkBackground ? Colors.white70 : Colors.black87;
    final primaryColor = Theme.of(context).primaryColor;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Container(
        decoration: BoxDecoration(
          color: displayColor,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            if (settings.opacity > 0.1)
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 10,
                spreadRadius: 1,
              ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Column(
            children: [
              // Custom Modern Title Bar
              // We keep it at the top, spanning full width
              GestureDetector(
                onPanStart: (details) {
                  if (Platform.isMacOS ||
                      Platform.isWindows ||
                      Platform.isLinux) {
                    windowManager.startDragging();
                  }
                },
                onDoubleTap: () => _toggleDisguise(context), // Secret toggle
                child: Container(
                  height: 32,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: const BoxDecoration(color: Colors.transparent),
                  child: Row(
                    children: [
                      Icon(
                        Icons.tsunami, // "Touch Fish" (Wave)
                        size: 14,
                        color: primaryColor.withOpacity(0.8),
                      ),
                      const SizedBox(width: 8),
                      // Title Logic: If Novel tab is active, show novel content title
                      // Otherwise show App Name / Tool Name
                      Expanded(
                        child: Text(
                          _selectedIndex == 0
                              ? (novelProvider.currentNovel?.title ??
                                    'Touch Fish Tools')
                              : 'Touch Fish Tools',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                            color: textColor.withOpacity(0.6),
                            letterSpacing: 0.2,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      _TitleBarButton(
                        icon: Icons.auto_awesome_motion_outlined,
                        color: textColor,
                        onPressed: () => _toggleDisguise(context),
                        tooltip: '伪装模式 (Ctrl+Alt+H)',
                      ),
                      _TitleBarButton(
                        icon: Icons.settings_outlined,
                        color: textColor,
                        onPressed: () => SettingsDialog.show(context),
                      ),
                      _TitleBarButton(
                        icon: Icons.close_rounded,
                        color: textColor,
                        onPressed: () {
                          if (Platform.isMacOS ||
                              Platform.isWindows ||
                              Platform.isLinux) {
                            windowManager.close();
                          }
                        },
                      ),
                    ],
                  ),
                ),
              ),

              // Divider between TitleBar and Content
              Divider(
                height: 1,
                thickness: 1,
                color: textColor.withOpacity(0.05),
              ),

              // Main Content Area (Sidebar + Feature Page)
              Expanded(
                child: Row(
                  children: [
                    // Modern Side Navigation
                    Container(
                      width: 50,
                      decoration: BoxDecoration(
                        border: Border(
                          right: BorderSide(color: textColor.withOpacity(0.05)),
                        ),
                      ),
                      child: Column(
                        children: [
                          const SizedBox(height: 12),
                          _NavButton(
                            icon: Icons.book_outlined,
                            label: '小说',
                            isSelected: _selectedIndex == 0,
                            color: textColor,
                            primaryColor: primaryColor,
                            onTap: () => setState(() => _selectedIndex = 0),
                          ),
                          const SizedBox(height: 12),
                          _NavButton(
                            icon: Icons.construction_outlined,
                            label: '更多',
                            isSelected: _selectedIndex == 1,
                            color: textColor,
                            primaryColor: primaryColor,
                            onTap: () => setState(() => _selectedIndex = 1),
                          ),
                          const Spacer(),
                          // Maybe puts settings here later
                          const SizedBox(height: 12),
                        ],
                      ),
                    ),

                    // Feature Page Content
                    Expanded(
                      child: IndexedStack(
                        index: _selectedIndex,
                        children: [
                          const NovelPage(),
                          const Center(
                            child: Text(
                              '更多功能敬请期待...',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _toggleDisguise(BuildContext context) {
    final settings = context.read<AppSettings>();
    settings.setBossMode(!settings.isBossMode);
  }
}

class _NavButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isSelected;
  final Color color;
  final Color primaryColor;
  final VoidCallback onTap;

  const _NavButton({
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.color,
    required this.primaryColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Tooltip(
        message: label,
        child: Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: isSelected
                ? primaryColor.withOpacity(0.1)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            icon,
            size: 20,
            color: isSelected ? primaryColor : color.withOpacity(0.6),
          ),
        ),
      ),
    );
  }
}

class _TitleBarButton extends StatelessWidget {
  final IconData icon;
  final Color color;
  final VoidCallback onPressed;
  final String? tooltip;

  const _TitleBarButton({
    required this.icon,
    required this.color,
    required this.onPressed,
    this.tooltip,
  });

  @override
  Widget build(BuildContext context) {
    return IconButton(
      icon: Icon(icon, size: 15, color: color.withOpacity(0.5)),
      onPressed: onPressed,
      padding: const EdgeInsets.symmetric(horizontal: 4),
      constraints: const BoxConstraints(),
      hoverColor: color.withOpacity(0.1),
      splashRadius: 16,
      tooltip: tooltip,
    );
  }
}
