import 'package:hive_flutter/hive_flutter.dart';

import '../models/brief.dart';

class LocalStore {
  LocalStore._();

  static final LocalStore instance = LocalStore._();

  static const _briefsBox = 'briefs';

  Future<void> init() async {
    await Hive.initFlutter();
    await Hive.openBox<Map>(_briefsBox);
  }

  Box<Map> get _box => Hive.box<Map>(_briefsBox);

  List<Brief> getBriefHistory({int limit = 30}) {
    final values = _box.values
        .map((v) => Brief.fromJson(Map<String, dynamic>.from(v)))
        .toList()
      ..sort((a, b) => b.date.compareTo(a.date));
    if (values.length <= limit) return values;
    return values.sublist(0, limit);
  }

  Brief? getBriefByDateKey(String dateKey) {
    final v = _box.get(dateKey);
    if (v == null) return null;
    return Brief.fromJson(Map<String, dynamic>.from(v));
  }

  Future<void> putBriefs(List<Brief> briefs, {int keep = 30}) async {
    for (final brief in briefs) {
      await _box.put(brief.dateKey, brief.toJson());
    }
    await _prune(keep: keep);
  }

  Future<void> putBrief(Brief brief, {int keep = 30}) async {
    await _box.put(brief.dateKey, brief.toJson());
    await _prune(keep: keep);
  }

  Future<void> _prune({required int keep}) async {
    final keys = _box.keys.cast<String>().toList()
      ..sort((a, b) => b.compareTo(a)); // YYYY-MM-DD
    if (keys.length <= keep) return;
    final toDelete = keys.sublist(keep);
    await _box.deleteAll(toDelete);
  }
}

