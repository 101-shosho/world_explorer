import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/chat_provider.dart';

class ModelPicker extends ConsumerWidget {
  const ModelPicker({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final models = ref.watch(freeModelsProvider);
    final activeId = ref.watch(activeModelIdProvider);

    return models.when(
      loading: () => const Padding(
        padding: EdgeInsets.all(14),
        child: SizedBox.square(
          dimension: 20,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
      ),
      error: (error, _) => IconButton(
        tooltip: 'Could not load models. Tap to retry',
        icon: const Icon(Icons.error_outline),
        onPressed: () => ref.invalidate(freeModelsProvider),
      ),
      data: (list) => PopupMenuButton<String>(
        tooltip: 'Choose a model',
        icon: const Icon(Icons.tune),
        initialValue: activeId,
        onSelected: ref.read(selectedModelProvider.notifier).select,
        itemBuilder: (context) => [
          for (final model in list)
            PopupMenuItem(
              value: model.id,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 260),
                child: Text(model.name, overflow: TextOverflow.ellipsis),
              ),
            ),
        ],
      ),
    );
  }
}
