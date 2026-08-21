import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:ai_manual_assistant/application/manual_analyzer.dart';
import 'package:ai_manual_assistant/application/use_cases/ask_question_use_case.dart';
import 'package:ai_manual_assistant/domain/manual.dart';
import 'package:ai_manual_assistant/presentation/chat_page.dart';

class FakeManualAnalyzer implements ManualAnalyzer {
  @override
  Future<String> analyze(Manual manual, String questionText) async {
    return 'answer';
  }
}

class WaitingManualAnalyzer implements ManualAnalyzer {
  final Completer<String> answer = Completer<String>();

  @override
  Future<String> analyze(Manual manual, String questionText) {
    return answer.future;
  }
}

void main() {
  testWidgets('ChatPage sends a question and shows the answer', (tester) async {
    final manual = Manual(
      fileName: 'manual.pdf',
      pdfBytes: Uint8List.fromList([37, 80, 68, 70]),
    );

    await tester.pumpWidget(
      MaterialApp(
        home: ChatPage(
          manual: manual,
          askQuestionUseCase: AskQuestionUseCase(FakeManualAnalyzer()),
        ),
      ),
    );

    final input = find.byKey(const Key('messageInput'));
    expect(tester.widget<TextField>(input).enabled, isTrue);
    expect(
      tester.widget<TextField>(input).decoration?.hintText,
      '매뉴얼에 대해 질문해 주세요.',
    );

    await tester.enterText(input, 'question');
    await tester.tap(find.byKey(const Key('sendButton')));
    await tester.pumpAndSettle();

    expect(find.text('question'), findsOneWidget);
    expect(find.text('answer'), findsOneWidget);
    expect(tester.widget<TextField>(input).controller?.text, isEmpty);
  });

  testWidgets(
    'waiting for an answer does not show the question limit message',
    (tester) async {
      final analyzer = WaitingManualAnalyzer();
      final manual = Manual(
        fileName: 'manual.pdf',
        pdfBytes: Uint8List.fromList([37, 80, 68, 70]),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: ChatPage(
            manual: manual,
            askQuestionUseCase: AskQuestionUseCase(analyzer),
          ),
        ),
      );

      final input = find.byKey(const Key('messageInput'));
      await tester.enterText(input, 'question');
      await tester.tap(find.byKey(const Key('sendButton')));
      await tester.pump();

      final inputWidget = tester.widget<TextField>(input);
      expect(inputWidget.enabled, isFalse);
      expect(inputWidget.decoration?.hintText, isNot('질문 30개를 모두 사용했습니다.'));

      analyzer.answer.complete('answer');
      await tester.pumpAndSettle();
    },
  );
}
