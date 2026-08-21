import 'package:ai_manual_assistant/domain/message_sender.dart';

/// 채팅방에 표시할 하나의 메시지입니다.
class Message {
  Message({required this.sender, required String text}) : text = text.trim() {
    if (this.text.isEmpty) {
      throw ArgumentError.value(text, 'text', '메시지 내용이 필요합니다.');
    }
  }

  final MessageSender sender;
  final String text;
}
