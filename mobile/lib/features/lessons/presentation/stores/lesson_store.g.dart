// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'lesson_store.dart';

// **************************************************************************
// StoreGenerator
// **************************************************************************

// ignore_for_file: non_constant_identifier_names, unnecessary_brace_in_string_interps, unnecessary_lambdas, prefer_expression_function_bodies, lines_longer_than_80_chars, avoid_as, avoid_annotating_with_dynamic, no_leading_underscores_for_local_identifiers

mixin _$LessonStore on _LessonStore, Store {
  Computed<bool>? _$isCompletedComputed;

  @override
  bool get isCompleted => (_$isCompletedComputed ??= Computed<bool>(
    () => super.isCompleted,
    name: '_LessonStore.isCompleted',
  )).value;

  late final _$lessonAtom = Atom(name: '_LessonStore.lesson', context: context);

  @override
  LessonDetail? get lesson {
    _$lessonAtom.reportRead();
    return super.lesson;
  }

  @override
  set lesson(LessonDetail? value) {
    _$lessonAtom.reportWrite(value, super.lesson, () {
      super.lesson = value;
    });
  }

  late final _$loadingAtom = Atom(
    name: '_LessonStore.loading',
    context: context,
  );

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

  late final _$completingAtom = Atom(
    name: '_LessonStore.completing',
    context: context,
  );

  @override
  bool get completing {
    _$completingAtom.reportRead();
    return super.completing;
  }

  @override
  set completing(bool value) {
    _$completingAtom.reportWrite(value, super.completing, () {
      super.completing = value;
    });
  }

  late final _$errorAtom = Atom(name: '_LessonStore.error', context: context);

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

  late final _$xpGrantedAtom = Atom(
    name: '_LessonStore.xpGranted',
    context: context,
  );

  @override
  int? get xpGranted {
    _$xpGrantedAtom.reportRead();
    return super.xpGranted;
  }

  @override
  set xpGranted(int? value) {
    _$xpGrantedAtom.reportWrite(value, super.xpGranted, () {
      super.xpGranted = value;
    });
  }

  late final _$loadAsyncAction = AsyncAction(
    '_LessonStore.load',
    context: context,
  );

  @override
  Future<void> load(String id) {
    return _$loadAsyncAction.run(() => super.load(id));
  }

  late final _$startAsyncAction = AsyncAction(
    '_LessonStore.start',
    context: context,
  );

  @override
  Future<bool> start() {
    return _$startAsyncAction.run(() => super.start());
  }

  late final _$completeAsyncAction = AsyncAction(
    '_LessonStore.complete',
    context: context,
  );

  @override
  Future<bool> complete({int timeSpentSeconds = 0}) {
    return _$completeAsyncAction.run(
      () => super.complete(timeSpentSeconds: timeSpentSeconds),
    );
  }

  @override
  String toString() {
    return '''
lesson: ${lesson},
loading: ${loading},
completing: ${completing},
error: ${error},
xpGranted: ${xpGranted},
isCompleted: ${isCompleted}
    ''';
  }
}
