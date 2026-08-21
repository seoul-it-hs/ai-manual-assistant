import 'dart:typed_data';

import 'package:cross_file/cross_file.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:ai_manual_assistant/infrastructure/file_picker_manual_source.dart';

base class FakePlatformFile extends PlatformFile {
  FakePlatformFile(this.fileName, this.bytes);

  final String fileName;
  final Uint8List bytes;

  @override
  String get name => fileName;

  @override
  Uri get uri => Uri.parse('memory:///$fileName');

  @override
  XFile get xFile => XFile.fromData(bytes, name: fileName);

  @override
  Future<int> length() async => bytes.length;

  @override
  Future<Uint8List> readAsBytes() async => bytes;

  @override
  Stream<Uint8List> readAsByteStream() {
    return Stream<Uint8List>.value(bytes);
  }
}

class FakeFilePickerPlatform extends FilePickerPlatform {
  FakeFilePickerPlatform(this.file);

  final PlatformFile? file;
  FileType? receivedType;
  List<String>? receivedAllowedExtensions;

  @override
  Future<PlatformFile?> pickFile({
    String? dialogTitle,
    String? initialDirectory,
    FileType type = FileType.any,
    List<String>? allowedExtensions,
    Function(FilePickerStatus)? onFileLoading,
    int compressionQuality = 0,
    AndroidOptions androidOptions = const AndroidOptions(),
    WindowsOptions windowsOptions = const WindowsOptions(),
    LinuxOptions linuxOptions = const LinuxOptions(),
    WebOptions webOptions = const WebOptions(),
  }) async {
    receivedType = type;
    receivedAllowedExtensions = allowedExtensions;
    return file;
  }
}

void main() {
  late FilePickerPlatform originalPlatform;

  setUp(() {
    originalPlatform = FilePickerPlatform.instance;
  });

  tearDown(() {
    FilePickerPlatform.instance = originalPlatform;
  });

  test('FilePickerManualSource imports a selected PDF', () async {
    final platform = FakeFilePickerPlatform(
      FakePlatformFile('manual.pdf', Uint8List.fromList([37, 80, 68, 70])),
    );
    FilePickerPlatform.instance = platform;

    final manual = await FilePickerManualSource().pickManual();

    expect(manual, isNotNull);
    expect(manual!.fileName, 'manual.pdf');
    expect(manual.pdfBytes, orderedEquals([37, 80, 68, 70]));
    expect(platform.receivedType, FileType.custom);
    expect(platform.receivedAllowedExtensions, ['pdf']);
  });

  test('FilePickerManualSource returns null when the user cancels', () async {
    final platform = FakeFilePickerPlatform(null);
    FilePickerPlatform.instance = platform;

    final manual = await FilePickerManualSource().pickManual();

    expect(manual, isNull);
  });

  test('FilePickerManualSource rejects an empty selected PDF', () async {
    FilePickerPlatform.instance = FakeFilePickerPlatform(
      FakePlatformFile('empty.pdf', Uint8List(0)),
    );

    await expectLater(FilePickerManualSource().pickManual(), throwsStateError);
  });
}
