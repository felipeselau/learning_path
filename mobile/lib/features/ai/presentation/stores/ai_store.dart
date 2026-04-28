import 'package:mobx/mobx.dart';
import '../../data/ai_repository.dart';
import '../../domain/entities/ai_session.dart';

part 'ai_store.g.dart';

// ignore: library_private_types_in_public_api
class AiStore = _AiStore with _$AiStore;

abstract class _AiStore with Store {
  final AiRepository _repository;

  _AiStore(this._repository);

  @observable
  String? sessionId;

  @observable
  String state = 'GATHERING';

  @observable
  bool loading = false;

  @observable
  bool generating = false;

  @observable
  String? error;

  @observable
  ObservableList<AiMessage> messages = ObservableList();

  @observable
  AiReadyInfo? readyInfo;

  @observable
  String? generatedTrailId;

  @action
  Future<void> createSession() async {
    loading = true;
    error = null;
    try {
      final session = await _repository.createSession();
      sessionId = session.id;
      state = session.state;
    } catch (e) {
      error = e.toString();
    } finally {
      loading = false;
    }
  }

  @action
  Future<void> sendMessage(String content) async {
    if (sessionId == null) return;
    messages.add(AiMessage(role: 'user', content: content));
    loading = true;
    error = null;
    try {
      final result = await _repository.sendMessage(sessionId!, content);
      state = result.state;
      if (result.state == 'READY' && result.reply is Map) {
        readyInfo = AiReadyInfo.fromJson(
          Map<String, dynamic>.from(result.reply as Map),
        );
        messages.add(AiMessage(
          role: 'assistant',
          content:
              'Entendi! Vou criar uma trilha sobre "${readyInfo!.topic}" no nível ${readyInfo!.level}.',
          isReady: true,
        ));
      } else if (result.reply is String) {
        messages.add(AiMessage(
          role: 'assistant',
          content: result.reply as String,
        ));
      }
    } catch (e) {
      error = e.toString();
    } finally {
      loading = false;
    }
  }

  @action
  Future<void> generateTrail() async {
    if (sessionId == null) return;
    generating = true;
    error = null;
    try {
      final trailId = await _repository.generateTrail(sessionId!);
      generatedTrailId = trailId;
      state = 'DONE';
    } catch (e) {
      error = e.toString();
    } finally {
      generating = false;
    }
  }
}
