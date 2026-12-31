import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pdfrx/pdfrx.dart';
import 'package:tts_text_mp3_mobile/services/document_reader.dart';
import 'package:tts_text_mp3_mobile/services/pdf_reader.dart';

void main() {
  test('TXT import retains the source for encoding changes', () async {
    final dir = await Directory.systemTemp.createTemp('yp-txt-');
    addTearDown(() => dir.delete(recursive: true));
    final file = await File('${dir.path}/cache').writeAsBytes([65, 0, 66, 0]);
    final result = await DocumentReader.readFile(
      'book.TXT',
      file.path,
      textEncoding: 'utf-16le',
    );
    expect(result.textBytes, [65, 0, 66, 0]);
    expect(result.chapters.single.text, 'AB');
  });

  group('Direct PDF import', () {
    setUpAll(() => Pdfrx.cacheDirectoryPath = Directory.systemTemp.path);

    for (final name in ['text-pages.pdf', 'empty-password.pdf']) {
      test('preserves page numbers, titles and text for $name', () async {
        final file = File('test/fixtures/pdf/$name');
        final result = await DocumentReader.readFile(
          'book.PDF',
          file.absolute.path,
        );
        final expected = await readPdfSections(await file.readAsBytes());
        expect(result.textBytes, isNull);
        expect(
          result.chapters.map((c) => (c.index, c.title, c.text)),
          expected.map((c) => (c.index, c.title, c.text)),
        );
      });
    }

    for (final entry in {
      'image-only.pdf': 'pdfNoText',
      'password.pdf': 'pdfPassword',
    }.entries) {
      test('preserves ${entry.value} for file input', () async {
        await expectLater(
          DocumentReader.readFile('book.pdf', 'test/fixtures/pdf/${entry.key}'),
          throwsA(
            isA<PdfReadException>().having(
              (e) => e.messageKey,
              'key',
              entry.value,
            ),
          ),
        );
      });
    }

    test('reports malformed files and releases the handle', () async {
      final dir = await Directory.systemTemp.createTemp('yp-pdf-');
      addTearDown(() => dir.delete(recursive: true));
      final file = await File('${dir.path}/壊れた PDF.pdf')
          .writeAsString('%PDF-1.7\ninvalid');
      await expectLater(
        DocumentReader.readFile('book.pdf', file.path),
        throwsA(
          isA<PdfReadException>().having(
            (e) => e.messageKey,
            'key',
            'pdfInvalid',
          ),
        ),
      );
      await file.delete();
    });
  }, skip: Platform.isLinux ? 'PDFium unavailable in Linux test runner' : null);
}
