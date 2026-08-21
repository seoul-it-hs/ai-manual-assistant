import 'package:flutter_test/flutter_test.dart';

import 'package:ai_manual_assistant/domain/message.dart';
import 'package:ai_manual_assistant/domain/message_sender.dart';

void main() {
  test('메시지 내용은 공백을 정리해서 저장한다', () {
    final message = Message(
      sender: MessageSender.user,
      text: '  블루투스 연결이 안돼요.  ',
    );

    expect(message.text, '블루투스 연결이 안돼요.');
    expect(message.sender, MessageSender.user);
  });

  test('빈 메시지는 만들 수 없다', () {
    expect(
      () => Message(sender: MessageSender.assistant, text: '   '),
      throwsArgumentError,
    );
  });
}
