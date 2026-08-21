import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';

import 'package:ai_manual_assistant/application/manual_source.dart';
import 'package:ai_manual_assistant/application/use_cases/import_manual_use_case.dart';
import 'package:ai_manual_assistant/domain/manual.dart';

Manual createManual(String fileName) {
  return Manual(
    fileName: fileName,
    pdfBytes: Uint8List.fromList([37, 80, 68, 70]),
  );
}

class FakeManualSource implements ManualSource {
  FakeManualSource(this.manual);

  final Manual? manual;

  @override
  Future<Manual?> pickManual() async => manual;
}

void main() {
  test('선택한 매뉴얼을 반환한다', () async {
    final useCase = ImportManualUseCase(
      FakeManualSource(createManual('manual.pdf')),
    );

    final manual = await useCase.importManual();

    expect(manual!.fileName, 'manual.pdf');
  });

  test('파일 선택을 취소하면 null을 반환한다', () async {
    final useCase = ImportManualUseCase(FakeManualSource(null));

    final manual = await useCase.importManual();

    expect(manual, isNull);
  });
}
