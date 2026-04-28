import 'package:mobx/mobx.dart';
import '../../data/quizzes_repository.dart';
import '../../domain/entities/quiz_detail.dart';

part 'quiz_store.g.dart';

// ignore: library_private_types_in_public_api
class QuizStore = _QuizStore with _$QuizStore;

abstract class _QuizStore with Store {
  final QuizzesRepository _repository;
  String? _quizId;

  _QuizStore(this._repository);

  @observable
  QuizDetail? quiz;

  @observable
  bool loading = false;

  @observable
  bool submitting = false;

  @observable
  String? error;

  @observable
  int currentIndex = 0;

  @observable
  ObservableMap<String, String> answers = ObservableMap();

  @observable
  QuizResult? result;

  @computed
  bool get isLastQuestion =>
      quiz != null && currentIndex == quiz!.questions.length - 1;

  @computed
  bool get allAnswered =>
      quiz != null && answers.length == quiz!.questions.length;

  @action
  Future<void> load(String quizId) async {
    _quizId = quizId;
    loading = true;
    error = null;
    try {
      quiz = await _repository.getById(quizId);
      currentIndex = 0;
      answers.clear();
      result = null;
    } catch (e) {
      error = e.toString();
    } finally {
      loading = false;
    }
  }

  @action
  void setAnswer(String questionId, String answer) {
    answers[questionId] = answer;
  }

  @action
  void nextQuestion() {
    if (quiz != null && currentIndex < quiz!.questions.length - 1) {
      currentIndex++;
    }
  }

  @action
  void prevQuestion() {
    if (currentIndex > 0) currentIndex--;
  }

  @action
  Future<void> submit() async {
    if (_quizId == null) return;
    submitting = true;
    error = null;
    try {
      result = await _repository.submit(_quizId!, Map.from(answers));
    } catch (e) {
      error = e.toString();
    } finally {
      submitting = false;
    }
  }
}
