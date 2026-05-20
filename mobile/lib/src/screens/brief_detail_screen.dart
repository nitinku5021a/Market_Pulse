import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../repositories/brief_repository.dart';
import '../models/brief.dart';
import '../state/briefs_providers.dart';
import '../widgets/section_card.dart';

class BriefDetailScreen extends ConsumerWidget {
  const BriefDetailScreen({super.key, required this.dateKey});

  final String dateKey; // YYYY-MM-DD

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cached = ref.read(briefRepositoryProvider).cachedByDateKey(dateKey);
    final remote = ref.watch(briefByDateProvider(dateKey));

    return Scaffold(
      appBar: AppBar(
        title: Text(dateKey),
      ),
      body: remote.when(
        data: (brief) => _BriefBody(brief: brief),
        loading: () => cached == null
            ? const Center(child: CircularProgressIndicator())
            : _BriefBody(brief: cached),
        error: (e, _) => cached == null
            ? Center(
                child: Text(
                  'Failed to load brief for $dateKey.\n\n$e',
                  textAlign: TextAlign.center,
                ),
              )
            : _BriefBody(brief: cached),
      ),
    );
  }
}

class _BriefBody extends StatelessWidget {
  const _BriefBody({required this.brief});

  final Brief brief;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          DateFormat('d MMM y, h:mm a').format(brief.generatedAt.toLocal()),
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
  }
}
