import 'package:mobx/mobx.dart';
import '../../data/lessons_repository.dart';
import '../../domain/entities/lesson_detail.dart';

part 'lesson_store.g.dart';

// ignore: library_private_types_in_public_api
class LessonStore = _LessonStore with _$LessonStore;

abstract class _LessonStore with Store {
  final LessonsRepository _repository;
  String? _lessonId;

  _LessonStore(this._repository);

  @observable
  LessonDetail? lesson;

  @observable
  bool loading = false;

  @observable
  bool completing = false;

  @observable
  String? error;

  @observable
  int? xpGranted;

  @computed
  bool get isCompleted => lesson?.progressStatus == 'COMPLETED';

  @action
  Future<void> load(String id) async {
    _lessonId = id;
    loading = true;
    error = null;
    try {
      lesson = await _repository.getById(id);
    } catch (e) {
      error = e.toString();
    } finally {
      loading = false;
    }
  }

  @action
  Future<bool> start() async {
    if (_lessonId == null) return false;
    try {
      await _repository.start(_lessonId!);
      lesson = await _repository.getById(_lessonId!);
      return true;
    } catch (e) {
      error = e.toString();
      return false;
    }
  }

  @action
  Future<bool> complete({int timeSpentSeconds = 0}) async {
    if (_lessonId == null) return false;
    completing = true;
    try {
      final result = await _repository.complete(
        _lessonId!,
        timeSpentSeconds: timeSpentSeconds,
      );
      xpGranted = result.xpGranted;
      lesson = await _repository.getById(_lessonId!);
      return true;
    } catch (e) {
      error = e.toString();
      return false;
    } finally {
      completing = false;
    }
  }
}
