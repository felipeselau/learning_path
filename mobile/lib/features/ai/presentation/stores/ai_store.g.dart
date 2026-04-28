// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'ai_store.dart';

// **************************************************************************
// StoreGenerator
// **************************************************************************

// ignore_for_file: non_constant_identifier_names, unnecessary_brace_in_string_interps, unnecessary_lambdas, prefer_expression_function_bodies, lines_longer_than_80_chars, avoid_as, avoid_annotating_with_dynamic, no_leading_underscores_for_local_identifiers

mixin _$AiStore on _AiStore, Store {
  late final _$sessionIdAtom = Atom(
    name: '_AiStore.sessionId',
    context: context,
  );

  @override
  String? get sessionId {
    _$sessionIdAtom.reportRead();
    return super.sessionId;
  }

  @override
  set sessionId(String? value) {
    _$sessionIdAtom.reportWrite(value, super.sessionId, () {
      super.sessionId = value;
    });
  }

  late final _$stateAtom = Atom(name: '_AiStore.state', context: context);

  @override
  String get state {
    _$stateAtom.reportRead();
    return super.state;
  }

  @override
  set state(String value) {
    _$stateAtom.reportWrite(value, super.state, () {
      super.state = value;
    });
  }

  late final _$loadingAtom = Atom(name: '_AiStore.loading', context: context);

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

  late final _$generatingAtom = Atom(
    name: '_AiStore.generating',
    context: context,
  );

  @override
  bool get generating {
    _$generatingAtom.reportRead();
    return super.generating;
  }

  @override
  set generating(bool value) {
    _$generatingAtom.reportWrite(value, super.generating, () {
      super.generating = value;
    });
  }

  late final _$errorAtom = Atom(name: '_AiStore.error', context: context);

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

  late final _$messagesAtom = Atom(name: '_AiStore.messages', context: context);

  @override
  ObservableList<AiMessage> get messages {
    _$messagesAtom.reportRead();
    return super.messages;
  }

  @override
  set messages(ObservableList<AiMessage> value) {
    _$messagesAtom.reportWrite(value, super.messages, () {
      super.messages = value;
    });
  }

  late final _$readyInfoAtom = Atom(
    name: '_AiStore.readyInfo',
    context: context,
  );

  @override
  AiReadyInfo? get readyInfo {
    _$readyInfoAtom.reportRead();
    return super.readyInfo;
  }

  @override
  set readyInfo(AiReadyInfo? value) {
    _$readyInfoAtom.reportWrite(value, super.readyInfo, () {
      super.readyInfo = value;
    });
  }

  late final _$generatedTrailIdAtom = Atom(
    name: '_AiStore.generatedTrailId',
    context: context,
  );

  @override
  String? get generatedTrailId {
    _$generatedTrailIdAtom.reportRead();
    return super.generatedTrailId;
  }

  @override
  set generatedTrailId(String? value) {
    _$generatedTrailIdAtom.reportWrite(value, super.generatedTrailId, () {
      super.generatedTrailId = value;
    });
  }

  late final _$createSessionAsyncAction = AsyncAction(
    '_AiStore.createSession',
    context: context,
  );

  @override
  Future<void> createSession() {
    return _$createSessionAsyncAction.run(() => super.createSession());
  }

  late final _$sendMessageAsyncAction = AsyncAction(
    '_AiStore.sendMessage',
    context: context,
  );

  @override
  Future<void> sendMessage(String content) {
    return _$sendMessageAsyncAction.run(() => super.sendMessage(content));
  }

  late final _$generateTrailAsyncAction = AsyncAction(
    '_AiStore.generateTrail',
    context: context,
  );

  @override
  Future<void> generateTrail() {
    return _$generateTrailAsyncAction.run(() => super.generateTrail());
  }

  @override
  String toString() {
    return '''
sessionId: ${sessionId},
state: ${state},
loading: ${loading},
generating: ${generating},
error: ${error},
messages: ${messages},
readyInfo: ${readyInfo},
generatedTrailId: ${generatedTrailId}
    ''';
  }
}
