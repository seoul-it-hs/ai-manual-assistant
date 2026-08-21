import 'package:ai_manual_assistant/application/manual_source.dart';
import 'package:ai_manual_assistant/domain/manual.dart';

/// 확인된 PDF를 현재 채팅 세션의 매뉴얼로 등록하는 Use Case입니다.
class ImportManualUseCase {
  ImportManualUseCase(this._manualSource);

  final ManualSource _manualSource;

  Future<Manual?> importManual() {
    return _manualSource.pickManual();
  }
}
