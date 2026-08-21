import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:go_router_modular/go_router_modular.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'package:ai_manual_assistant/application/use_cases/import_manual_use_case.dart';
import 'package:ai_manual_assistant/domain/manual.dart';

class MainPage extends HookWidget {
  const MainPage({super.key, required this.importManualUseCase});

  final ImportManualUseCase importManualUseCase;

  @override
  Widget build(BuildContext context) {
    final selectedManual = useState<Manual?>(null);
    final errorMessage = useState<String?>(null);
    final isImporting = useState(false);

    Future<bool> showReplaceDialog() async {
      final shouldImport = await showDialog<bool>(
        context: context,
        builder: (context) {
          return AlertDialog(
            title: const Text('PDF 가져오기'),
            content: const Text('PDF를 새로 가져오면 현재 채팅 내역이 삭제됩니다.'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('취소'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text('확인'),
              ),
            ],
          );
        },
      );

      return shouldImport == true;
    }

    Future<void> selectManual() async {
      if (selectedManual.value != null) {
        final shouldImport = await showReplaceDialog();
        if (!context.mounted || !shouldImport) {
          return;
        }
      }

      isImporting.value = true;
      errorMessage.value = null;

      try {
        final manual = await importManualUseCase.importManual();
        if (!context.mounted || manual == null) {
          return;
        }

        selectedManual.value = manual;
        try {
          await context.pushNamed('chat', extra: manual);
        } finally {
          if (context.mounted) {
            selectedManual.value = null;
          }
        }
      } catch (error) {
        debugPrint('PDF 가져오기 실패: $error');

        if (context.mounted) {
          errorMessage.value = 'PDF를 가져오지 못했습니다. 다시 시도해 주세요.';
        }
      } finally {
        if (context.mounted) {
          isImporting.value = false;
        }
      }
    }

    return Scaffold(
      appBar: AppBar(title: const Text('AI 매뉴얼 챗봇')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SvgPicture.asset(
                'assets/seoul_it_hs.svg',
                width: 180,
                height: 162,
                fit: BoxFit.contain,
                semanticsLabel: '서울아이티고등학교 로고',
              ),
              const SizedBox(height: 24),
              Text(
                '서울아이티고-스마트웹콘텐츠과',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleLarge
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(
                '(Flutter 기반의 AI 매뉴얼 챗봇 개발)',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              const SizedBox(height: 32),
              const Icon(Icons.picture_as_pdf_outlined, size: 72),
              const SizedBox(height: 24),
              const Text('PDF 매뉴얼을 선택해 주세요.'),
              const SizedBox(height: 16),
              FilledButton.icon(
                key: const Key('manualImportButton'),
                onPressed: isImporting.value ? null : selectManual,
                icon: isImporting.value
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.folder_open),
                label: const Text('PDF 선택'),
              ),
              if (errorMessage.value != null) ...[
                const SizedBox(height: 16),
                Text(
                  errorMessage.value!,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
