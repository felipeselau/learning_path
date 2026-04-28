import 'package:mobx/mobx.dart';
import '../../data/trails_repository.dart';
import '../../domain/entities/trail.dart';

part 'trails_store.g.dart';

// ignore: library_private_types_in_public_api
class TrailsStore = _TrailsStore with _$TrailsStore;

abstract class _TrailsStore with Store {
  final TrailsRepository _repository;

  _TrailsStore(this._repository);

  @observable
  ObservableList<Trail> trails = ObservableList();

  @observable
  bool loading = false;

  @observable
  String? error;

  @action
  Future<void> load() async {
    loading = true;
    error = null;
    try {
      final result = await _repository.list();
      trails = ObservableList.of(result);
    } catch (e) {
      error = e.toString();
    } finally {
      loading = false;
    }
  }

  @action
  Future<void> refresh() => load();
}
