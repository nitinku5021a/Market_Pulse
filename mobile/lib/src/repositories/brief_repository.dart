import '../models/brief.dart';
import '../services/api_client.dart';
import '../services/local_store.dart';

class BriefRepository {
  BriefRepository._();

  static final BriefRepository instance = BriefRepository._();

  Future<Brief> fetchLatest() async {
    final res = await ApiClient.instance.dio.get('/latest-brief');
    final brief = Brief.fromJson(Map<String, dynamic>.from(res.data as Map));
    await LocalStore.instance.putBrief(brief);
    return brief;
  }

  Future<List<Brief>> fetchHistory({int limit = 30}) async {
    final res = await ApiClient.instance.dio.get('/brief-history', queryParameters: {'limit': limit});
    final list = (res.data as List)
        .map((e) => Brief.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
    await LocalStore.instance.putBriefs(list);
    return list;
  }

  Future<Brief> fetchByDate(String dateKey) async {
    final res = await ApiClient.instance.dio.get('/brief/$dateKey');
    final brief = Brief.fromJson(Map<String, dynamic>.from(res.data as Map));
    await LocalStore.instance.putBrief(brief);
    return brief;
  }

  Brief? cachedByDateKey(String dateKey) => LocalStore.instance.getBriefByDateKey(dateKey);
  List<Brief> cachedHistory({int limit = 30}) => LocalStore.instance.getBriefHistory(limit: limit);
}
