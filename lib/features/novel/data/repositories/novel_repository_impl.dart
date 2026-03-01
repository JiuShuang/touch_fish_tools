import 'dart:io';
import 'dart:convert';
import 'package:file_picker/file_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:charset_converter/charset_converter.dart';
import '../../domain/entities/novel.dart';
import '../../domain/repositories/novel_repository.dart';
import '../models/novel_model.dart';

class NovelRepositoryImpl implements NovelRepository {
  static const String _novelsKey = 'novels_metadata';

  Future<String> _getBooksDirectory() async {
    final appDir = await getApplicationDocumentsDirectory();
    final booksDir = Directory(p.join(appDir.path, 'books'));
    if (!await booksDir.exists()) {
      await booksDir.create(recursive: true);
    }
    return booksDir.path;
  }

  @override
  Future<List<NovelEntity>> getNovels() async {
    final prefs = await SharedPreferences.getInstance();
    final novelsJson = prefs.getStringList(_novelsKey) ?? [];

    // Only return metadata, don't read files yet
    return novelsJson.map<NovelEntity>((s) => NovelModel.fromJson(s)).toList();
  }

  @override
  Future<void> saveNovels(List<NovelEntity> novels) async {
    final prefs = await SharedPreferences.getInstance();
    final dirPath = await _getBooksDirectory();

    List<String> metadata = [];
    for (var n in novels) {
      metadata.add(NovelModel.fromEntity(n).toJson());

      // Save content to file only if it's currently loaded/just imported
      if (n.content.isNotEmpty) {
        final file = File(p.join(dirPath, '${n.id}.txt'));
        await file.writeAsString(n.content);
      }
    }
    await prefs.setStringList(_novelsKey, metadata);
  }

  @override
  Future<String> loadContent(String id) async {
    final dirPath = await _getBooksDirectory();
    final file = File(p.join(dirPath, '$id.txt'));
    if (await file.exists()) {
      return await file.readAsString();
    }
    return '';
  }

  @override
  Future<NovelEntity?> importNovel() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['txt'],
    );

    if (result != null) {
      final path = result.files.single.path!;
      final file = File(path);
      final bytes = await file.readAsBytes();

      String content = '';
      try {
        content = utf8.decode(bytes);
      } catch (e) {
        // Use command line OS tools to convert txt to UTF-8
        try {
          if (Platform.isMacOS || Platform.isLinux) {
            final processResult = await Process.run('iconv', [
              '-c',
              '-f',
              'GB18030',
              '-t',
              'UTF-8',
              path,
            ], stdoutEncoding: utf8);
            if (processResult.exitCode == 0) {
              content = processResult.stdout as String;
            } else {
              throw Exception('iconv failed: \${processResult.stderr}');
            }
          } else if (Platform.isWindows) {
            final tempDir = await getTemporaryDirectory();
            final tempPath = p.join(
              tempDir.path,
              'temp_utf8_\${DateTime.now().millisecondsSinceEpoch}.txt',
            );
            final script = '''
try { \$enc = [System.Text.Encoding]::GetEncoding("gb18030") } catch { \$enc = [System.Text.Encoding]::GetEncoding("gbk") }
\$txt = \$enc.GetString([System.IO.File]::ReadAllBytes('\$path'))
[System.IO.File]::WriteAllText('\$tempPath', \$txt, [System.Text.Encoding]::UTF8)
''';
            // Replace paths correctly into powershell string
            final secureScript = script
                .replaceAll('\$path', path)
                .replaceAll('\$tempPath', tempPath);

            final processResult = await Process.run('powershell', [
              '-NoProfile',
              '-Command',
              secureScript,
            ]);
            final tempFile = File(tempPath);
            if (processResult.exitCode == 0 && await tempFile.exists()) {
              content = await tempFile.readAsString(encoding: utf8);
              await tempFile.delete();
            } else {
              if (await tempFile.exists()) await tempFile.delete();
              throw Exception('powershell failed: \${processResult.stderr}');
            }
          } else {
            throw Exception('Unsupported platform');
          }
        } catch (execError) {
          print('Command line conversion failed: \$execError');
          // Fallback to Dart conversion if command fails
          try {
            content = await CharsetConverter.decode("GBK", bytes);
          } catch (e2) {
            content = utf8.decode(bytes, allowMalformed: true);
          }
        }
      }

      return NovelModel(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        title: p.basenameWithoutExtension(path),
        content: content,
        lastRead: DateTime.now(),
      );
    }
    return null;
  }
}
