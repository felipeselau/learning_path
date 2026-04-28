// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'quiz_store.dart';

// **************************************************************************
// StoreGenerator
// **************************************************************************

// ignore_for_file: non_constant_identifier_names, unnecessary_brace_in_string_interps, unnecessary_lambdas, prefer_expression_function_bodies, lines_longer_than_80_chars, avoid_as, avoid_annotating_with_dynamic, no_leading_underscores_for_local_identifiers

mixin _$QuizStore on _QuizStore, Store {
  Computed<bool>? _$isLastQuestionComputed;

  @override
  bool get isLastQuestion => (_$isLastQuestionComputed ??= Computed<bool>(
    () => super.isLastQuestion,
    name: '_QuizStore.isLastQuestion',
  )).value;
  Computed<bool>? _$allAnsweredComputed;

  @override
  bool get allAnswered => (_$allAnsweredComputed ??= Computed<bool>(
    () => super.allAnswered,
    name: '_QuizStore.allAnswered',
  )).value;

  late final _$quizAtom = Atom(name: '_QuizStore.quiz', context: context);

  @override
  QuizDetail? get quiz {
    _$quizAtom.reportRead();
    return super.quiz;
  }

  @override
  set quiz(QuizDetail? value) {
    _$quizAtom.reportWrite(value, super.quiz, () {
      super.quiz = value;
    });
  }

  late final _$loadingAtom = Atom(name: '_QuizStore.loading', context: context);

  @override
  bool get loading {
    _$loadingAtom.reportRead();
    return super.loading;
  }

  @override
  set loading(bool value) {
    _$loadingAtom.reportWrite(value, super.loading, () {
      super.loading = value;
    });
  }

  late final _$submittingAtom = Atom(
    name: '_QuizStore.submitting',
    context: context,
  );

  @override
  bool get submitting {
    _$submittingAtom.reportRead();
    return super.submitting;
  }

  @override
  set submitting(bool value) {
    _$submittingAtom.reportWrite(value, super.submitting, () {
      super.submitting = value;
    });
  }

  late final _$errorAtom = Atom(name: '_QuizStore.error', context: context);

  @override
  String? get error {
    _$errorAtom.reportRead();
    return super.error;
  }

  @override
  set error(String? value) {
    _$errorAtom.reportWrite(value, super.error, () {
      super.error = value;
    });
  }

  late final _$currentIndexAtom = Atom(
    name: '_QuizStore.currentIndex',
    context: context,
  );

  @override
  int get currentIndex {
    _$currentIndexAtom.reportRead();
    return super.currentIndex;
  }

  @override
  set currentIndex(int value) {
    _$currentIndexAtom.reportWrite(value, super.currentIndex, () {
      super.currentIndex = value;
    });
  }

  late final _$answersAtom = Atom(name: '_QuizStore.answers', context: context);

  @override
  ObservableMap<String, String> get answers {
    _$answersAtom.reportRead();
    return super.answers;
  }

  @override
  set answers(ObservableMap<String, String> value) {
    _$answersAtom.reportWrite(value, super.answers, () {
      super.answers = value;
    });
  }

  late final _$resultAtom = Atom(name: '_QuizStore.result', context: context);

  @override
  QuizResult? get result {
    _$resultAtom.reportRead();
    return super.result;
  }

  @override
  set result(QuizResult? value) {
    _$resultAtom.reportWrite(value, super.result, () {
      super.result = value;
    });
  }

  late final _$loadAsyncAction = AsyncAction(
    '_QuizStore.load',
    context: context,
  );

  @override
  Future<void> load(String quizId) {
    return _$loadAsyncAction.run(() => super.load(quizId));
  }

  late final _$submitAsyncAction = AsyncAction(
    '_QuizStore.submit',
    context: context,
  );

  @override
  Future<void> submit() {
    return _$submitAsyncAction.run(() => super.submit());
  }

  late final _$_QuizStoreActionController = ActionController(
    name: '_QuizStore',
    context: context,
  );

  @override
  void setAnswer(String questionId, String answer) {
    final _$actionInfo = _$_QuizStoreActionController.startAction(
      name: '_QuizStore.setAnswer',
    );
    try {
      return super.setAnswer(questionId, answer);
    } finally {
      _$_QuizStoreActionController.endAction(_$actionInfo);
    }
  }

  @override
  void nextQuestion() {
    final _$actionInfo = _$_QuizStoreActionController.startAction(
      name: '_QuizStore.nextQuestion',
    );
    try {
      return super.nextQuestion();
    } finally {
      _$_QuizStoreActionController.endAction(_$actionInfo);
    }
  }

  @override
  void prevQuestion() {
    final _$actionInfo = _$_QuizStoreActionController.startAction(
      name: '_QuizStore.prevQuestion',
    );
    try {
      return super.prevQuestion();
    } finally {
      _$_QuizStoreActionController.endAction(_$actionInfo);
    }
  }

  @override
  String toString() {
    return '''
quiz: ${quiz},
loading: ${loading},
submitting: ${submitting},
error: ${error},
currentIndex: ${currentIndex},
answers: ${answers},
result: ${result},
isLastQuestion: ${isLastQuestion},
allAnswered: ${allAnswered}
    ''';
  }
}
