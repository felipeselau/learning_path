// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'trails_store.dart';

// **************************************************************************
// StoreGenerator
// **************************************************************************

// ignore_for_file: non_constant_identifier_names, unnecessary_brace_in_string_interps, unnecessary_lambdas, prefer_expression_function_bodies, lines_longer_than_80_chars, avoid_as, avoid_annotating_with_dynamic, no_leading_underscores_for_local_identifiers

mixin _$TrailsStore on _TrailsStore, Store {
  late final _$trailsAtom = Atom(name: '_TrailsStore.trails', context: context);

  @override
  ObservableList<Trail> get trails {
    _$trailsAtom.reportRead();
    return super.trails;
  }

  @override
  set trails(ObservableList<Trail> value) {
    _$trailsAtom.reportWrite(value, super.trails, () {
      super.trails = value;
    });
  }

  late final _$loadingAtom = Atom(
    name: '_TrailsStore.loading',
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

  late final _$errorAtom = Atom(name: '_TrailsStore.error', context: context);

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

  late final _$loadAsyncAction = AsyncAction(
    '_TrailsStore.load',
    context: context,
  );

  @override
  Future<void> load() {
    return _$loadAsyncAction.run(() => super.load());
  }

  late final _$_TrailsStoreActionController = ActionController(
    name: '_TrailsStore',
    context: context,
  );

  @override
  Future<void> refresh() {
    final _$actionInfo = _$_TrailsStoreActionController.startAction(
      name: '_TrailsStore.refresh',
    );
    try {
      return super.refresh();
    } finally {
      _$_TrailsStoreActionController.endAction(_$actionInfo);
    }
  }

  @override
  String toString() {
    return '''
trails: ${trails},
loading: ${loading},
error: ${error}
    ''';
  }
}
