import 'package:googleai_dart/googleai_dart.dart';

import 'package:ai_manual_assistant/application/manual_analyzer.dart';
import 'package:ai_manual_assistant/domain/manual.dart';
import 'package:ai_manual_assistant/infrastructure/secret_configuration.dart';

/// Gemini Developer API로 PDF 매뉴얼을 분석하는 어댑터입니다.
class GoogleAiDartManualAnalyzer implements ManualAnalyzer {
  GoogleAiDartManualAnalyzer(this.configuration);

  final SecretConfiguration configuration;

  @override
  Future<String> analyze(Manual manual, String questionText) async {
    final apiKey = configuration.apiKey;
    if (apiKey.isEmpty) {
      throw StateError('GOOGLE_GENAI_API_KEY가 없습니다. --dart-define으로 전달해 주세요.');
    }

    if (configuration.modelName.isEmpty) {
      throw StateError('GOOGLE_GENAI_MODEL이 없습니다. --dart-define으로 전달해 주세요.');
    }

    final client = GoogleAIClient(
      config: GoogleAIConfig.googleAI(
        authProvider: ApiKeyProvider(apiKey, placement: AuthPlacement.header),
      ),
    );
    try {
      final response = await client.models.generateContent(
        model: configuration.modelName,
        request: GenerateContentRequest(
          contents: [
            Content(
              role: 'user',
              parts: [
                Part.bytes(manual.pdfBytes, 'application/pdf'),
                Part.text(
                  '이 PDF는 제품 공식 사용 설명서입니다. '
                  'PDF 내용만 근거로 질문에 답하고, 근거가 없으면 모른다고 말해 주세요.\n'
                  '질문: $questionText',
                ),
              ],
            ),
          ],
        ),
      );

      final answer = response.text?.trim();
      if (answer == null || answer.isEmpty) {
        throw StateError('AI 답변이 비어 있습니다.');
      }

      return answer;
    } finally {
      client.close();
    }
  }
}
