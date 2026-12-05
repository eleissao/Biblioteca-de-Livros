import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../core/failures.dart';

/// Abre o seletor de PDF e trata o resultado na interface.
///
/// Mostra mensagens claras para cada falha e oferece abrir o livro quando o
/// arquivo já existe na biblioteca.
Future<void> startImport(BuildContext context, WidgetRef ref) async {
  final controller = ref.read(importControllerProvider.notifier);
  final book = await controller.pickAndImport();
  if (!context.mounted) {
    return;
  }
  final state = ref.read(importControllerProvider);
  final messenger = ScaffoldMessenger.of(context);

  if (book != null) {
    messenger.showSnackBar(
      SnackBar(
        content: Text('"${book.title}" entrou na biblioteca.'),
        action: SnackBarAction(
          label: 'Abrir',
          onPressed: () => context.push('/reader/${book.id}'),
        ),
      ),
    );
    return;
  }

  final failure = state.failure;
  if (failure == null) {
    // O usuário cancelou o seletor.
    return;
  }

  controller.clearFailure();
  if (failure.kind == FailureKind.duplicate && failure.bookId != null) {
    final open = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Já está na biblioteca'),
        content: Text(failure.message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Fechar'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Abrir livro'),
          ),
        ],
      ),
    );
    if (open == true && context.mounted) {
      context.push('/reader/${failure.bookId}');
    }
    return;
  }

  messenger.showSnackBar(SnackBar(content: Text(failure.message)));
}
