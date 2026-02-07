import 'package:flutter/material.dart';

class DisguiseView extends StatelessWidget {
  const DisguiseView({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFF1E1E1E), // VS Code Dark background
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // "Editor Tabs"
          Container(
            height: 35,
            color: const Color(0xFF252526),
            child: Row(
              children: [
                _buildTab('main.dart', true),
                _buildTab('app_settings.dart', false),
                _buildTab('novel_provider.dart', false),
              ],
            ),
          ),
          // "Code Context"
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(12.0),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _codeLine(
                      1,
                      'import \'package:flutter/material.dart\';',
                      Colors.purpleAccent,
                    ),
                    _codeLine(
                      2,
                      'import \'package:provider/provider.dart\';',
                      Colors.purpleAccent,
                    ),
                    _codeLine(3, '', Colors.white),
                    _codeLine(4, 'void main() {', Colors.blueAccent),
                    _codeLine(5, '  runApp(const MyApp());', Colors.white),
                    _codeLine(6, '}', Colors.blueAccent),
                    _codeLine(7, '', Colors.white),
                    _codeLine(
                      8,
                      'class MyApp extends StatelessWidget {',
                      Colors.blueAccent,
                    ),
                    _codeLine(9, '  const MyApp({super.key});', Colors.green),
                    _codeLine(10, '', Colors.white),
                    _codeLine(11, '  @override', Colors.yellow),
                    _codeLine(
                      12,
                      '  Widget build(BuildContext context) {',
                      Colors.blueAccent,
                    ),
                    _codeLine(13, '    return MaterialApp(', Colors.white),
                    _codeLine(
                      14,
                      '      title: \'System Analysis Tool\',',
                      Colors.orange,
                    ),
                    _codeLine(
                      15,
                      '      theme: ThemeData.dark(),',
                      Colors.white,
                    ),
                    _codeLine(
                      16,
                      '      home: const Dashboard(),',
                      Colors.white,
                    ),
                    _codeLine(17, '    );', Colors.white),
                    _codeLine(18, '  }', Colors.blueAccent),
                    _codeLine(19, '}', Colors.blueAccent),
                    _codeLine(20, '', Colors.white),
                    _codeLine(
                      21,
                      '// Analyzing system performance...',
                      Colors.grey,
                    ),
                    _codeLine(
                      22,
                      '// Stack trace: 0x0045A 0x112B 0x992C',
                      Colors.grey,
                    ),
                    _codeLine(
                      23,
                      'Future<void> syncData() async {',
                      Colors.blueAccent,
                    ),
                    _codeLine(
                      24,
                      '  await db.transaction((txn) async {',
                      Colors.white,
                    ),
                    _codeLine(
                      25,
                      '    await txn.execute(\'UPDATE stats SET val=1\');',
                      Colors.orange,
                    ),
                    _codeLine(26, '  });', Colors.white),
                    _codeLine(27, '}', Colors.blueAccent),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTab(String title, bool active) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: active ? const Color(0xFF1E1E1E) : Colors.transparent,
        border: active
            ? const Border(top: BorderSide(color: Colors.blueAccent, width: 2))
            : null,
      ),
      child: Text(
        title,
        style: TextStyle(
          color: active ? Colors.white : Colors.grey,
          fontSize: 11,
          fontFamily: 'monospace',
        ),
      ),
    );
  }

  Widget _codeLine(int num, String text, Color textColor) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 30,
            child: Text(
              num.toString(),
              style: const TextStyle(
                color: Color(0xFF858585),
                fontSize: 11,
                fontFamily: 'monospace',
              ),
              textAlign: TextAlign.right,
            ),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                color: textColor,
                fontSize: 11,
                fontFamily: 'monospace',
              ),
            ),
          ),
        ],
      ),
    );
  }
}
