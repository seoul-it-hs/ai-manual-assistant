import 'dart:typed_data';

/// 현재 채팅방에서 사용하는 제품 매뉴얼 PDF입니다.
class Manual {
  Manual({required String fileName, required Uint8List pdfBytes})
    : fileName = fileName.trim(),
      _pdfBytes = Uint8List.fromList(pdfBytes) {
    if (this.fileName.isEmpty) {
      throw ArgumentError.value(fileName, 'fileName', 'PDF 파일 이름이 필요합니다.');
    }

    if (_pdfBytes.isEmpty) {
      throw ArgumentError.value(pdfBytes, 'pdfBytes', 'PDF 내용이 비어 있습니다.');
    }
  }

  final String fileName;
  final Uint8List _pdfBytes;

  Uint8List get pdfBytes => Uint8List.fromList(_pdfBytes);
}
