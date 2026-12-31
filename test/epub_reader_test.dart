import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tts_text_mp3_mobile/services/document_reader.dart';

void main() {
  final cases =
      jsonDecode(File('test/fixtures/epub_cases.json').readAsStringSync())
          as List;
  for (final fixture in cases) {
    test('EPUB ${fixture['name']}', () async {
      final archive = Archive();
      for (final entry in (fixture['resources'] as Map).entries) {
        final encoding = (fixture['encodings'] as Map?)?[entry.key] ?? 'utf-8';
        final text = entry.value as String;
        final bytes = encoding == 'utf-8'
            ? utf8.encode(text)
            : <int>[
                if (encoding == 'utf-16') ...[0xff, 0xfe],
                for (final unit in text.codeUnits)
                  ...encoding == 'utf-16-be'
                      ? [unit >> 8, unit & 255]
                      : [unit & 255, unit >> 8],
              ];
        archive.addFile(ArchiveFile(entry.key as String, bytes.length, bytes));
      }
      final bytes = Uint8List.fromList(ZipEncoder().encode(archive));
      final chapters = await DocumentReader.read('fixture.epub', bytes);
      final dir = await Directory.systemTemp.createTemp('yp-epub-');
      addTearDown(() => dir.delete(recursive: true));
      final file = await File('${dir.path}/日本語 book').writeAsBytes(bytes);
      final direct = await DocumentReader.readFile('fixture.EPUB', file.path);
      expect(direct.textBytes, isNull);
      expect(direct.chapters.map((c) => (c.index, c.title, c.text)),
          chapters.map((c) => (c.index, c.title, c.text)));
      await file.delete();
      expect(chapters.map((c) => {'title': c.title, 'text': c.text}).toList(),
          fixture['expected']);
      expect(chapters.map((c) => c.index).toList(),
          List.generate(chapters.length, (i) => i + 1));
    });
  }

  test('missing EPUB container reports an error and releases the file', () async {
    final dir = await Directory.systemTemp.createTemp('yp-invalid-epub-');
    addTearDown(() => dir.delete(recursive: true));
    final archive = Archive()..addFile(ArchiveFile('other', 1, [1]));
    final file = await File('${dir.path}/broken.epub')
        .writeAsBytes(ZipEncoder().encode(archive));
    await expectLater(DocumentReader.readFile('broken.epub', file.path),
        throwsFormatException);
    await file.delete();
  });
}
