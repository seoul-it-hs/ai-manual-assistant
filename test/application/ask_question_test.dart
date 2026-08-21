import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';

import 'package:ai_manual_assistant/application/manual_analyzer.dart';
import 'package:ai_manual_assistant/application/use_cases/ask_question_use_case.dart';
import 'package:ai_manual_assistant/domain/message.dart';
import 'package:ai_manual_assistant/domain/message_sender.dart';
import 'package:ai_manual_assistant/domain/manual.dart';

class FakeManualAnalyzer implements ManualAnalyzer {
  String? receivedQuestion;
  Manual? receivedManual;

  @override
  Future<String> analyze(Manual manual, String questionText) async {
    receivedManual = manual;
    receivedQuestion = questionText;
    return 'PDF에서 찾은 답변입니다.';
  }
}

class FailingManualAnalyzer implements ManualAnalyzer {
  @override
  Future<String> analyze(Manual manual, String questionText) {
    throw StateError('분석 실패');
  }
}

class CountingManualAnalyzer implements ManualAnalyzer {
  var callCount = 0;

  @override
  Future<String> analyze(Manual manual, String questionText) async {
    callCount++;
    return '답변';
  }
}

Manual createManual() {
  return Manual(
    fileName: 'manual.pdf',
    pdfBytes: Uint8List.fromList([37, 80, 68, 70]),
  );
}

Message createQuestion(String text) {
  return Message(sender: MessageSender.user, text: text);
}

void main() {
  test('사용자 메시지를 분석하고 assistant 메시지를 반환한다', () async {
    final analyzer = FakeManualAnalyzer();
    final answer = await AskQuestionUseCase(analyzer)
        .askQuestion(createManual(), createQuestion('  블루투스 연결이 안돼요.  '), 0);

    expect(analyzer.receivedQuestion, '블루투스 연결이 안돼요.');
    expect(answer.sender, MessageSender.assistant);
    expect(answer.text, 'PDF에서 찾은 답변입니다.');
  });

  test('assistant 메시지를 질문으로 보낼 수 없다', () async {
    final question = Message(sender: MessageSender.assistant, text: '답변');

    await expectLater(
      AskQuestionUseCase(FakeManualAnalyzer())
          .askQuestion(createManual(), question, 0),
      throwsArgumentError,
    );
  });

  test('분석에 실패하면 오류를 다시 전달한다', () async {
    await expectLater(
      AskQuestionUseCase(FailingManualAnalyzer())
          .askQuestion(createManual(), createQuestion('질문'), 0),
      throwsStateError,
    );
  });

  test('질문 30개를 사용하면 Analyzer를 호출하지 않는다', () async {
    final analyzer = CountingManualAnalyzer();

    await expectLater(
      AskQuestionUseCase(analyzer)
          .askQuestion(createManual(), createQuestion('질문'), 30),
      throwsStateError,
    );
    expect(analyzer.callCount, 0);
  });
}
