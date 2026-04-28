// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'leaderboard_store.dart';

// **************************************************************************
// StoreGenerator
// **************************************************************************

// ignore_for_file: non_constant_identifier_names, unnecessary_brace_in_string_interps, unnecessary_lambdas, prefer_expression_function_bodies, lines_longer_than_80_chars, avoid_as, avoid_annotating_with_dynamic, no_leading_underscores_for_local_identifiers

mixin _$LeaderboardStore on _LeaderboardStore, Store {
  late final _$entriesAtom = Atom(
    name: '_LeaderboardStore.entries',
    context: context,
  );

  @override
  ObservableList<LeaderboardEntry> get entries {
    _$entriesAtom.reportRead();
    return super.entries;
  }

  @override
  set entries(ObservableList<LeaderboardEntry> value) {
    _$entriesAtom.reportWrite(value, super.entries, () {
      super.entries = value;
    });
  }

  late final _$loadingAtom = Atom(
    name: '_LeaderboardStore.loading',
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

  late final _$errorAtom = Atom(
    name: '_LeaderboardStore.error',
    context: context,
  );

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

  late final _$currentTrailIdAtom = Atom(
    name: '_LeaderboardStore.currentTrailId',
    context: context,
  );

  @override
  String? get currentTrailId {
    _$currentTrailIdAtom.reportRead();
    return super.currentTrailId;
  }

  @override
  set currentTrailId(String? value) {
    _$currentTrailIdAtom.reportWrite(value, super.currentTrailId, () {
      super.currentTrailId = value;
    });
  }

  late final _$loadAsyncAction = AsyncAction(
    '_LeaderboardStore.load',
    context: context,
  );

  @override
  Future<void> load(String trailId) {
    return _$loadAsyncAction.run(() => super.load(trailId));
  }

  @override
  String toString() {
    return '''
entries: ${entries},
loading: ${loading},
error: ${error},
currentTrailId: ${currentTrailId}
    ''';
  }
}
