import '../entities/calculator_state.dart';
import '../repositories/history_repository.dart';

class GetHistoryUseCase {
  final HistoryRepository repository;
  GetHistoryUseCase(this.repository);

  Future<List<String>> call() => repository.getHistory();
}

class SaveHistoryUseCase {
  final HistoryRepository repository;
  SaveHistoryUseCase(this.repository);

  Future<void> call(List<String> history) => repository.saveHistory(history);
}

class ClearHistoryUseCase {
  final HistoryRepository repository;
  ClearHistoryUseCase(this.repository);

  Future<void> call() => repository.clearHistory();
}
