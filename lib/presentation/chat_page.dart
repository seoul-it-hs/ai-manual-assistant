import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

import 'package:ai_manual_assistant/application/use_cases/ask_question_use_case.dart';
import 'package:ai_manual_assistant/domain/message.dart';
import 'package:ai_manual_assistant/domain/message_sender.dart';
import 'package:ai_manual_assistant/domain/manual.dart';
import 'package:ai_manual_assistant/domain/question_limit.dart';

/// PDF를 기준으로 질문하고 답변을 확인하는 채팅방입니다.
class ChatPage extends HookWidget {
  const ChatPage({
    super.key,
    required this.manual,
    required this.askQuestionUseCase,
  });

  final Manual manual;
  final AskQuestionUseCase askQuestionUseCase;

  @override
  Widget build(BuildContext context) {
    final questionController = useTextEditingController();
    final messages = useState<List<Message>>([]);
    final errorMessage = useState<String?>(null);
    final isWaiting = useState(false);

    int getQuestionCount() {
      return messages.value
          .where((message) => message.sender == MessageSender.user)
          .length;
    }

    Future<void> sendQuestion() async {
      if (isWaiting.value) {
        return;
      }

      final questionText = questionController.text.trim();
      if (questionText.isEmpty) {
        return;
      }

      final questionCount = getQuestionCount();
      if (!QuestionLimit(questionCount).canAsk) {
        errorMessage.value =
            '질문은 최대 ${QuestionLimit.maximumQuestionCount}개까지만 보낼 수 있습니다.';
        return;
      }

      final question = Message(sender: MessageSender.user, text: questionText);
      questionController.clear();
      errorMessage.value = null;
      messages.value = [...messages.value, question];
      isWaiting.value = true;

      try {
        final answer = await askQuestionUseCase.askQuestion(
          manual,
          question,
          questionCount,
        );

        if (!context.mounted) {
          return;
        }

        messages.value = [...messages.value, answer];
      } catch (error) {
        debugPrint('질문 처리 실패: $error');

        if (!context.mounted) {
          return;
        }

        errorMessage.value = '답변을 만들지 못했습니다. 다시 시도해 주세요.';
      } finally {
        if (context.mounted) {
          isWaiting.value = false;
        }
      }
    }

    Widget buildMessages() {
      if (messages.value.isEmpty && !isWaiting.value) {
        return const Center(child: Text('매뉴얼에 대해 질문해 주세요.'));
      }

      final messageWidgets = <Widget>[];
      for (final message in messages.value) {
        messageWidgets.add(_MessageBubble(message: message));
      }

      if (isWaiting.value) {
        messageWidgets.add(const _LoadingBubble());
      }

      return ListView(
        padding: const EdgeInsets.all(16),
        children: messageWidgets,
      );
    }

    Widget buildInput({
      required bool enabled,
      required bool questionLimitReached,
    }) {
      final hintText = questionLimitReached
          ? '질문 ${QuestionLimit.maximumQuestionCount}개를 모두 사용했습니다.'
          : '매뉴얼에 대해 질문해 주세요.';

      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: TextField(
                  key: const Key('messageInput'),
                  controller: questionController,
                  enabled: enabled,
                  minLines: 1,
                  maxLines: 4,
                  textInputAction: TextInputAction.newline,
                  decoration: InputDecoration(
                    hintText: hintText,
                    border: const OutlineInputBorder(),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              IconButton.filled(
                key: const Key('sendButton'),
                onPressed: enabled ? sendQuestion : null,
                tooltip: '질문 보내기',
                icon: const Icon(Icons.send),
              ),
            ],
          ),
        ),
      );
    }

    final questionCount = getQuestionCount();
    final questionLimitReached = !QuestionLimit(questionCount).canAsk;
    final inputEnabled = !isWaiting.value && !questionLimitReached;

    return Scaffold(
      appBar: AppBar(title: const Text('AI 매뉴얼 챗봇')),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            color: Theme.of(context).colorScheme.surfaceContainerHighest,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Text('현재 매뉴얼: ${manual.fileName}'),
          ),
          Expanded(child: buildMessages()),
          if (errorMessage.value != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Text(
                errorMessage.value!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ),
          buildInput(
            enabled: inputEnabled,
            questionLimitReached: questionLimitReached,
          ),
        ],
      ),
    );
  }
}

class _MessageBubble extends StatelessWidget {
  const _MessageBubble({required this.message});

  final Message message;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final isUserMessage = message.sender == MessageSender.user;

    return Align(
      alignment: isUserMessage ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 360),
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: isUserMessage
              ? colors.primaryContainer
              : colors.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Text(message.text),
      ),
    );
  }
}

class _LoadingBubble extends StatelessWidget {
  const _LoadingBubble();

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(18),
        ),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            SizedBox(width: 10),
            Text('매뉴얼을 확인하고 있습니다...'),
          ],
        ),
      ),
    );
  }
}
