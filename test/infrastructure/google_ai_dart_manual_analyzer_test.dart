import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';

import 'package:ai_manual_assistant/domain/manual.dart';
import 'package:ai_manual_assistant/infrastructure/google_ai_dart_manual_analyzer.dart';
import 'package:ai_manual_assistant/infrastructure/secret_configuration.dart';

Manual createManual() {
  return Manual(
    fileName: 'manual.pdf',
    pdfBytes: Uint8List.fromList([37, 80, 68, 70]),
  );
}

void main() {
  test('Google analyzer rejects an empty API Key before a request', () async {
    final analyzer = GoogleAiDartManualAnalyzer(
      const SecretConfiguration(modelName: 'gemini-test-model', apiKey: ''),
    );

    await expectLater(
      analyzer.analyze(createManual(), 'question'),
      throwsStateError,
    );
  });

  test(
    'Google analyzer rejects an empty model name before a request',
    () async {
      final analyzer = GoogleAiDartManualAnalyzer(
        const SecretConfiguration(modelName: '', apiKey: 'test-key'),
      );

      await expectLater(
        analyzer.analyze(createManual(), 'question'),
        throwsStateError,
      );
    },
  );
}
