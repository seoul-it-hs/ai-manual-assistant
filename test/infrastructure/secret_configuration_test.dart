import 'package:flutter_test/flutter_test.dart';

import 'package:ai_manual_assistant/infrastructure/secret_configuration.dart';

void main() {
  test('SecretConfiguration stores the model name and API Key', () {
    const configuration = SecretConfiguration(
      modelName: 'gemini-test-model',
      apiKey: 'test-key',
    );

    expect(configuration.modelName, 'gemini-test-model');
    expect(configuration.apiKey, 'test-key');
  });
}
