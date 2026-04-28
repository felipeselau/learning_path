import 'package:mobx/mobx.dart';
import '../../data/progress_repository.dart';
import '../../domain/entities/progress_summary.dart';

part 'progress_store.g.dart';

// ignore: library_private_types_in_public_api
class ProgressStore = _ProgressStore with _$ProgressStore;

abstract class _ProgressStore with Store {
  final ProgressRepository _repository;

  _ProgressStore(this._repository);

  @observable
  ProgressSummary? summary;

  @observable
  bool loading = false;

  @observable
  String? error;

  @action
  Future<void> load() async {
    loading = true;
    error = null;
    try {
      summary = await _repository.getMe();
    } catch (e) {
      error = e.toString();
    } finally {
      loading = false;
    }
  }
}
