abstract class HistoryRepository {
  Future<void> saveHistory(List<String> history);
  Future<List<String>> getHistory();
  Future<void> clearHistory();
}
