/// 한 채팅방에서 사용자가 보낼 수 있는 질문 수를 관리합니다.
class QuestionLimit {
  static const maximumQuestionCount = 30;

  const QuestionLimit(this.currentQuestionCount);

  final int currentQuestionCount;

  bool get canAsk {
    return currentQuestionCount < maximumQuestionCount;
  }
}
