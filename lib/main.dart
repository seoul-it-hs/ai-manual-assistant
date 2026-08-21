import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router_modular/go_router_modular.dart';

import 'package:ai_manual_assistant/app_module.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Modular.configure(
    appModule: AppModule(),
    initialRoute: '/',
    debugLogDiagnostics: kDebugMode,
    debugLogDiagnosticsGoRouter: kDebugMode,
  );

  runApp(const ManualAssistantApp());
}

class ManualAssistantApp extends StatelessWidget {
  const ManualAssistantApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ModularApp.router(
      title: 'AI 매뉴얼 챗봇',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        useMaterial3: true,
      ),
    );
  }
}
