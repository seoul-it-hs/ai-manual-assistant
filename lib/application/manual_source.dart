import 'package:ai_manual_assistant/domain/manual.dart';

/// 외부에서 PDF 매뉴얼을 가져오는 기능의 약속입니다.
abstract interface class ManualSource {
  Future<Manual?> pickManual();
}
