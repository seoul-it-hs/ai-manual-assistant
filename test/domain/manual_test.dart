import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';

import 'package:ai_manual_assistant/domain/manual.dart';

void main() {
  test('Manual trims the file name and keeps PDF bytes', () {
    final sourceBytes = Uint8List.fromList([37, 80, 68, 70]);

    final manual = Manual(fileName: '  manual.pdf  ', pdfBytes: sourceBytes);

    expect(manual.fileName, 'manual.pdf');
    expect(manual.pdfBytes, orderedEquals([37, 80, 68, 70]));
  });

  test('Manual copies bytes when it is created and read', () {
    final sourceBytes = Uint8List.fromList([37, 80, 68, 70]);
    final manual = Manual(fileName: 'manual.pdf', pdfBytes: sourceBytes);

    sourceBytes[0] = 0;
    final readBytes = manual.pdfBytes;
    readBytes[0] = 0;

    expect(manual.pdfBytes[0], 37);
  });

  test('Manual rejects an empty file name', () {
    expect(
      () => Manual(fileName: '   ', pdfBytes: Uint8List.fromList([37])),
      throwsArgumentError,
    );
  });

  test('Manual rejects empty PDF bytes', () {
    expect(
      () => Manual(fileName: 'manual.pdf', pdfBytes: Uint8List(0)),
      throwsArgumentError,
    );
  });
}
