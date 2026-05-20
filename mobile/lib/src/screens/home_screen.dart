import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../state/briefs_providers.dart';
import '../widgets/section_card.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final latest = ref.watch(latestBriefProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Morning Brief'),
        actions: [
          IconButton(
            tooltip: 'History',
            onPressed: () => context.go('/history'),
            icon: const Icon(Icons.history),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(latestBriefProvider);
          ref.invalidate(briefHistoryProvider);
          await ref.read(latestBriefProvider.future);
        },
        child: latest.when(
          data: (brief) {
            final time = DateFormat('d MMM y, h:mm a').format(brief.generatedAt.toLocal());
            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text(
                  time,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.outline,
                      ),
                ),
                const SizedBox(height: 12),
                SectionCard(
                  title: 'Verdict',
                  child: Text(
                    brief.verdict,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                          height: 1.2,
                        ),
                  ),
                ),
                const SizedBox(height: 12),
                SectionCard(
                  title: 'Brief',
                  child: Text(
                    brief.briefText,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(height: 1.35),
                  ),
                ),
              ],
            );
          },
          error: (e, _) {
            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                SectionCard(
                  title: 'Offline / Error',
                  child: Text(
                    'Could not load the latest brief.\n\n$e',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ),
              ],
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
        ),
      ),
    );
  }
}
