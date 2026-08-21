import 'package:flutter/material.dart';
import 'package:go_router_modular/go_router_modular.dart';

import 'package:ai_manual_assistant/application/manual_analyzer.dart';
import 'package:ai_manual_assistant/application/manual_source.dart';
import 'package:ai_manual_assistant/application/use_cases/ask_question_use_case.dart';
import 'package:ai_manual_assistant/application/use_cases/import_manual_use_case.dart';
import 'package:ai_manual_assistant/domain/manual.dart';
import 'package:ai_manual_assistant/infrastructure/file_picker_manual_source.dart';
import 'package:ai_manual_assistant/infrastructure/google_ai_dart_manual_analyzer.dart';
import 'package:ai_manual_assistant/infrastructure/secret_configuration.dart';
import 'package:ai_manual_assistant/presentation/chat_page.dart';
import 'package:ai_manual_assistant/presentation/main_page.dart';

class AppModule extends Module {
  @override
  void binds(Injector i) {
    i.addSingleton<SecretConfiguration>(
      (_) => const SecretConfiguration(
        modelName: String.fromEnvironment('GOOGLE_GENAI_MODEL'),
        apiKey: String.fromEnvironment('GOOGLE_GENAI_API_KEY'),
      ),
    );

    i.addSingleton<ManualSource>((_) => FilePickerManualSource());

    i.addSingleton<ManualAnalyzer>((injector) {
      final configuration = injector.get<SecretConfiguration>();
      return GoogleAiDartManualAnalyzer(configuration);
    });

    i.addSingleton<ImportManualUseCase>((injector) {
      final manualSource = injector.get<ManualSource>();
      return ImportManualUseCase(manualSource);
    });

    i.addSingleton<AskQuestionUseCase>((injector) {
      final manualAnalyzer = injector.get<ManualAnalyzer>();
      return AskQuestionUseCase(manualAnalyzer);
    });
  }

  @override
  List<ModularRoute> get routes => [ModuleRoute('/', module: AppPageModule())];
}

class AppPageModule extends Module {
  @override
  List<ModularRoute> get routes => [
    ChildRoute(
      '/',
      name: 'main',
      child: (context, state) =>
          MainPage(importManualUseCase: Modular.get<ImportManualUseCase>()),
    ),
    ChildRoute(
      '/chat',
      name: 'chat',
      child: (context, state) {
        final manual = Modular.extraOf<Manual>(context);
        if (manual == null) {
          return const Scaffold(body: Center(child: Text('채팅 세션을 찾을 수 없습니다.')));
        }

        return ChatPage(
          manual: manual,
          askQuestionUseCase: Modular.get<AskQuestionUseCase>(),
        );
      },
    ),
  ];
}
