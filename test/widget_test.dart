import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router_modular/go_router_modular.dart';

import 'package:ai_manual_assistant/application/manual_analyzer.dart';
import 'package:ai_manual_assistant/application/manual_source.dart';
import 'package:ai_manual_assistant/application/use_cases/ask_question_use_case.dart';
import 'package:ai_manual_assistant/application/use_cases/import_manual_use_case.dart';
import 'package:ai_manual_assistant/domain/manual.dart';
import 'package:ai_manual_assistant/presentation/chat_page.dart';
import 'package:ai_manual_assistant/presentation/main_page.dart';

class FakeManualSource implements ManualSource {
  var selectedManualCount = 0;

  @override
  Future<Manual?> pickManual() async {
    selectedManualCount++;

    return Manual(
      fileName: selectedManualCount == 1 ? 'manual.pdf' : 'second-manual.pdf',
      pdfBytes: Uint8List.fromList([37, 80, 68, 70]),
    );
  }
}

class FakeManualAnalyzer implements ManualAnalyzer {
  @override
  Future<String> analyze(Manual manual, String questionText) async {
    return 'answer';
  }
}

class TestAppModule extends Module {
  TestAppModule(this.importManualUseCase, this.askQuestionUseCase);

  final ImportManualUseCase importManualUseCase;
  final AskQuestionUseCase askQuestionUseCase;

  @override
  void binds(Injector i) {
    i
      ..addSingleton<ImportManualUseCase>((_) => importManualUseCase)
      ..addSingleton<AskQuestionUseCase>((_) => askQuestionUseCase);
  }

  @override
  List<ModularRoute> get routes => [ModuleRoute('/', module: TestPageModule())];
}

class TestPageModule extends Module {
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
          return const Scaffold(body: Center(child: Text('No manual')));
        }

        return ChatPage(
          manual: manual,
          askQuestionUseCase: Modular.get<AskQuestionUseCase>(),
        );
      },
    ),
  ];
}

void main() {
  testWidgets('back navigation starts a new chat session', (tester) async {
    final manualSource = FakeManualSource();

    await Modular.configure(
      appModule: TestAppModule(
        ImportManualUseCase(manualSource),
        AskQuestionUseCase(FakeManualAnalyzer()),
      ),
      initialRoute: '/',
      debugLogDiagnostics: false,
      debugLogDiagnosticsGoRouter: false,
    );

    await tester.pumpWidget(ModularApp.router(title: 'Test App'));
    await tester.pumpAndSettle();

    expect(find.byType(MainPage), findsOneWidget);

    await tester.tap(find.byKey(const Key('manualImportButton')));
    await tester.pumpAndSettle();

    expect(find.byType(ChatPage), findsOneWidget);
    expect(find.textContaining('manual.pdf'), findsOneWidget);

    final input = find.byKey(const Key('messageInput'));
    await tester.enterText(input, 'question');
    await tester.tap(find.byKey(const Key('sendButton')));
    await tester.pumpAndSettle();

    expect(find.text('question'), findsOneWidget);
    expect(find.text('answer'), findsOneWidget);

    await tester.pageBack();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.byType(MainPage), findsOneWidget);
    expect(find.byType(ChatPage), findsNothing);

    await tester.tap(find.byKey(const Key('manualImportButton')));
    await tester.pumpAndSettle();

    expect(find.byType(ChatPage), findsOneWidget);
    expect(find.textContaining('second-manual.pdf'), findsOneWidget);

    final secondInput = find.byKey(const Key('messageInput'));
    expect(tester.widget<TextField>(secondInput).controller?.text, isEmpty);
  });
}
