import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../state/briefs_providers.dart';

class HistoryScreen extends ConsumerWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final history = ref.watch(briefHistoryProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('History')),
      body: history.when(
        data: (briefs) {
          return ListView.separated(
            padding: const EdgeInsets.all(8),
            itemCount: briefs.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (context, index) {
              final b = briefs[index];
              final title = DateFormat('d MMM').format(b.date.toLocal());
              return ListTile(
                title: Text(title),
                subtitle: Text(
                  b.verdict,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                onTap: () => context.go('/brief/${b.dateKey}'),
              );
            },
          );
        },
        error: (e, _) => Center(child: Text('Failed to load history: $e')),
        loading: () => const Center(child: CircularProgressIndicator()),
      ),
    );
  }
}
