import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/brief.dart';
import '../repositories/brief_repository.dart';

final briefRepositoryProvider = Provider<BriefRepository>((ref) => BriefRepository.instance);

final latestBriefProvider = FutureProvider<Brief>((ref) async {
  return ref.read(briefRepositoryProvider).fetchLatest();
});

final briefHistoryProvider = FutureProvider<List<Brief>>((ref) async {
  return ref.read(briefRepositoryProvider).fetchHistory(limit: 30);
});

final briefByDateProvider = FutureProvider.family<Brief, String>((ref, dateKey) async {
  return ref.read(briefRepositoryProvider).fetchByDate(dateKey);
});
