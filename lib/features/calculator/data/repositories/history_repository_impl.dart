import '../../domain/repositories/history_repository.dart';

class HistoryRepositoryImpl implements HistoryRepository {
  List<String> _cache = [];

  @override
  Future<void> saveHistory(List<String> history) async {
    _cache = history;
  }

  @override
  Future<List<String>> getHistory() async {
    return _cache;
  }

  @override
  Future<void> clearHistory() async {
    _cache = [];
  }
}
