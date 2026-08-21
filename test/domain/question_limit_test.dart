import 'package:flutter_test/flutter_test.dart';

import 'package:ai_manual_assistant/domain/question_limit.dart';

void main() {
  test('질문은 30개까지 허용한다', () {
    expect(QuestionLimit(29).canAsk, isTrue);
    expect(QuestionLimit(30).canAsk, isFalse);
  });
}
