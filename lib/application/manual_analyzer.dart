import 'package:ai_manual_assistant/domain/manual.dart';

/// PDF 매뉴얼을 읽고 질문에 답하는 기능의 약속입니다.
///
/// 실제 Gemini 연결 코드는 이 인터페이스를 구현합니다.
abstract interface class ManualAnalyzer {
  Future<String> analyze(Manual manual, String questionText);
}
