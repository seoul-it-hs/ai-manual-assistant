import 'package:ai_manual_assistant/application/manual_analyzer.dart';
import 'package:ai_manual_assistant/domain/message.dart';
import 'package:ai_manual_assistant/domain/message_sender.dart';
import 'package:ai_manual_assistant/domain/manual.dart';
import 'package:ai_manual_assistant/domain/question_limit.dart';

/// 사용자의 질문을 보내고 AI 답변을 채팅 세션에 추가하는 Use Case입니다.
class AskQuestionUseCase {
  AskQuestionUseCase(this.manualAnalyzer);

  final ManualAnalyzer manualAnalyzer;

  Future<Message> askQuestion(
    Manual manual,
    Message question,
    int currentQuestionCount,
  ) async {
    if (question.sender != MessageSender.user) {
      throw ArgumentError.value(
        question.sender,
        'question.sender',
        '사용자 메시지만 질문으로 보낼 수 있습니다.',
      );
    }

    final questionLimit = QuestionLimit(currentQuestionCount);
    if (!questionLimit.canAsk) {
      throw StateError(
        '질문은 최대 ${QuestionLimit.maximumQuestionCount}개까지만 보낼 수 있습니다.',
      );
    }

    final answerText = await manualAnalyzer.analyze(manual, question.text);

    return Message(sender: MessageSender.assistant, text: answerText);
  }
}
