/// Gemini 모델명과 API Key처럼 외부에 노출하지 않아야 하는 설정 값입니다.
class SecretConfiguration {
  const SecretConfiguration({required this.modelName, required this.apiKey});

  final String modelName;
  final String apiKey;
}
