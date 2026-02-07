import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/settings/app_settings.dart';

class SettingsDialog extends StatelessWidget {
  const SettingsDialog({super.key});

  static void show(BuildContext context) {
    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: '',
      pageBuilder: (context, anim1, anim2) => const SettingsDialog(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Material(
        color: Colors.transparent,
        child: Container(
          width: 320,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(16),
            boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 10)],
          ),
          child: Consumer<AppSettings>(
            builder: (context, settings, child) {
              return SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      '个性化设置',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    const Divider(),
                    const SizedBox(height: 10),

                    // Transparency
                    _settingLabel('透明度: ${(settings.opacity * 100).toInt()}%'),
                    Slider(
                      value: settings.opacity,
                      onChanged: (val) => settings.setOpacity(val),
                    ),

                    // Font Size
                    _settingLabel('字号: ${settings.fontSize.toInt()}'),
                    Slider(
                      value: settings.fontSize,
                      min: 10,
                      max: 40,
                      onChanged: (val) => settings.setFontSize(val),
                    ),

                    const Divider(),

                    // Auto Scroll
                    SwitchListTile(
                      title: const Text('自动滚动', style: TextStyle(fontSize: 14)),
                      value: settings.isAutoScrollEnabled,
                      dense: true,
                      onChanged: (val) => settings.setAutoScrollEnabled(val),
                    ),
                    if (settings.isAutoScrollEnabled) ...[
                      _settingLabel(
                        '滚动速度: ${settings.autoScrollSpeed.toInt()}',
                      ),
                      Slider(
                        value: settings.autoScrollSpeed,
                        min: 5,
                        max: 200,
                        onChanged: (val) => settings.setAutoScrollSpeed(val),
                      ),
                    ],

                    const Divider(),

                    // Background Colors
                    const Text(
                      '背景色选择',
                      style: TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _colorOption(context, Colors.white, settings),
                        _colorOption(
                          context,
                          const Color(0xFFFAF9F6),
                          settings,
                        ),
                        _colorOption(
                          context,
                          const Color(0xFFF2EAD3),
                          settings,
                        ),
                        _colorOption(
                          context,
                          const Color(0xFFE3EDCD),
                          settings,
                        ),
                        _colorOption(
                          context,
                          const Color(0xFF232425),
                          settings,
                        ),
                      ],
                    ),

                    SwitchListTile(
                      title: const Text(
                        '深色文字/夜间',
                        style: TextStyle(fontSize: 14),
                      ),
                      value: settings.isDarkMode,
                      dense: true,
                      onChanged: (val) => settings.setDarkMode(val),
                    ),

                    const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        onPressed: () => Navigator.pop(context),
                        child: const Text('完成'),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _settingLabel(String text) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: Text(
          text,
          style: const TextStyle(fontSize: 12, color: Colors.grey),
        ),
      ),
    );
  }

  Widget _colorOption(BuildContext context, Color color, AppSettings settings) {
    final bool isSelected = settings.backgroundColor.value == color.value;
    return GestureDetector(
      onTap: () => settings.setBackgroundColor(color),
      child: Container(
        width: 30,
        height: 30,
        margin: const EdgeInsets.all(5),
        decoration: BoxDecoration(
          color: color,
          border: Border.all(
            color: isSelected ? Colors.blue : Colors.grey.withOpacity(0.3),
            width: isSelected ? 2 : 1,
          ),
          shape: BoxShape.circle,
        ),
      ),
    );
  }
}
