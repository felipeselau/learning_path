import 'package:mobx/mobx.dart';
import '../../data/leaderboard_repository.dart';
import '../../domain/entities/leaderboard_entry.dart';

part 'leaderboard_store.g.dart';

// ignore: library_private_types_in_public_api
class LeaderboardStore = _LeaderboardStore with _$LeaderboardStore;

abstract class _LeaderboardStore with Store {
  final LeaderboardRepository _repository;

  _LeaderboardStore(this._repository);

  @observable
  ObservableList<LeaderboardEntry> entries = ObservableList();

  @observable
  bool loading = false;

  @observable
  String? error;

  @observable
  String? currentTrailId;

  @action
  Future<void> load(String trailId) async {
    currentTrailId = trailId;
    loading = true;
    error = null;
    try {
      final result = await _repository.getByTrail(trailId);
      entries = ObservableList.of(result);
    } catch (e) {
      error = e.toString();
    } finally {
      loading = false;
    }
  }
}
