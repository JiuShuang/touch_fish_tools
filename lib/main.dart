import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hotkey_manager/hotkey_manager.dart';
import 'package:provider/provider.dart';
import 'package:window_manager/window_manager.dart';

import 'core/settings/app_settings.dart';
import 'features/novel/presentation/manager/novel_provider.dart';
import 'features/novel/presentation/pages/home_page.dart';
import 'injection_container.dart' as di;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize hotkey manager
  await hotKeyManager.unregisterAll();

  // Initialize dependency injection
  await di.init();

  if (Platform.isMacOS || Platform.isWindows || Platform.isLinux) {
    await windowManager.ensureInitialized();

    WindowOptions windowOptions = const WindowOptions(
      size: Size(400, 600),
      center: true,
      backgroundColor: Colors.transparent,
      skipTaskbar: false,
      titleBarStyle: TitleBarStyle.hidden,
    );

    windowManager.waitUntilReadyToShow(windowOptions, () async {
      await windowManager.setAsFrameless();
      await windowManager.setHasShadow(false);
      await windowManager.setBackgroundColor(Colors.transparent);
      await windowManager.show();
      await windowManager.focus();
    });
  }

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => di.sl<AppSettings>()),
        ChangeNotifierProvider(
          create: (_) => NovelProvider(
            getNovelsUseCase: di.sl(),
            saveNovelsUseCase: di.sl(),
            importNovelUseCase: di.sl(),
            loadContentUseCase: di.sl(),
          ),
        ),
      ],
      child: const TouchFishApp(),
    ),
  );
}

class TouchFishApp extends StatefulWidget {
  const TouchFishApp({super.key});

  @override
  State<TouchFishApp> createState() => _TouchFishAppState();
}

class _TouchFishAppState extends State<TouchFishApp> {
  @override
  void initState() {
    super.initState();
    _initBossKey();
  }

  void _initBossKey() async {
    // Cmd+Opt+H on Mac, Ctrl+Alt+H on Windows/Linux
    HotKey bossKey = HotKey(
      key: LogicalKeyboardKey.keyH,
      modifiers: [
        HotKeyModifier.alt,
        Platform.isMacOS ? HotKeyModifier.meta : HotKeyModifier.control,
      ],
      scope: HotKeyScope.system,
    );

    await hotKeyManager.register(
      bossKey,
      keyDownHandler: (hotKey) async {
        final settings = context.read<AppSettings>();
        bool nextState = !settings.isBossMode;
        settings.setBossMode(nextState);

        if (nextState) {
          // Boss Mode ON: Hide and show taskbar maybe?
          // User asked for "disappear" AND "disguise".
          // Let's hide the window for the "Disappear" part.
          // Note: If we hide, they can't see the disguise.
          // So let's provide a "Soft Boss Mode" (Disguise) and "Hard Boss Mode" (Hide).
          // For now, let's implement the "Disappear" as requested.
          await windowManager.hide();
          await windowManager.setSkipTaskbar(true);
        } else {
          // Boss Mode OFF: Restore
          await windowManager.show();
          await windowManager.setSkipTaskbar(false);
          await windowManager.focus();
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Touch Fish Tools',
      debugShowCheckedModeBanner: false,
      themeMode: ThemeMode.light,
      theme: ThemeData(
        brightness: Brightness.light,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF6366F1), // Modern Indigo
          primary: const Color(0xFF6366F1),
        ),
        useMaterial3: true,
        scaffoldBackgroundColor: Colors.transparent,
        dialogBackgroundColor: Colors.white.withOpacity(0.9),
        fontFamily: Platform.isMacOS ? 'SF Pro Display' : 'Inter',
      ),
      builder: (context, child) {
        return Container(color: Colors.transparent, child: child);
      },
      home: const HomePage(),
    );
  }
}
