import 'package:file_picker/file_picker.dart';

import 'package:ai_manual_assistant/application/manual_source.dart';
import 'package:ai_manual_assistant/domain/manual.dart';

/// Android 파일 탐색기에서 PDF를 선택하는 어댑터입니다.
class FilePickerManualSource implements ManualSource {
  @override
  Future<Manual?> pickManual() async {
    final file = await FilePicker.pickFile(
      type: FileType.custom,
      allowedExtensions: ['pdf'],
    );

    if (file == null) {
      return null;
    }

    final bytes = await file.readAsBytes();
    if (bytes.isEmpty) {
      throw StateError('PDF 내용을 읽을 수 없습니다.');
    }

    return Manual(fileName: file.name, pdfBytes: bytes);
  }
}
