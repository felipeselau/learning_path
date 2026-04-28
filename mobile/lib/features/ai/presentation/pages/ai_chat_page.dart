import 'package:flutter/material.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import '../../../../core/api/api_client.dart';
import '../../../../core/theme/app_colors.dart';
import '../../data/ai_repository.dart';
import '../../domain/entities/ai_session.dart';
import '../stores/ai_store.dart';
import '../../../trails/presentation/pages/trail_detail_page.dart';

class AiChatPage extends StatefulWidget {
  final ApiClient apiClient;
  final VoidCallback? onTrailCreated;

  const AiChatPage({
    super.key,
    required this.apiClient,
    this.onTrailCreated,
  });

  @override
  State<AiChatPage> createState() => _AiChatPageState();
}

class _AiChatPageState extends State<AiChatPage> {
  late final AiStore _store;
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  bool _navigated = false;

  @override
  void initState() {
    super.initState();
    _store = AiStore(AiRepository(widget.apiClient));
    _store.createSession();
  }

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _send() async {
    final text = _controller.text.trim();
    if (text.isEmpty || _store.loading || _store.state == 'READY') return;
    _controller.clear();
    await _store.sendMessage(text);
    _scrollToBottom();
    if (_store.error != null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_store.error!),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _generateTrail() async {
    await _store.generateTrail();
    if (_store.error != null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_store.error ?? 'Erro ao gerar trilha'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }
    if (_store.generatedTrailId != null && mounted && !_navigated) {
      _navigated = true;
      widget.onTrailCreated?.call();
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => TrailDetailPage(
            trailId: _store.generatedTrailId!,
            apiClient: widget.apiClient,
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Criar Trilha com IA')),
      body: Observer(builder: (_) {
        _scrollToBottom();
        return Column(
          children: [
            Expanded(
              child: ListView.builder(
                controller: _scrollController,
                padding: const EdgeInsets.all(16),
                itemCount: _store.messages.length +
                    (_store.loading ? 1 : 0) +
                    (_store.state == 'READY' ? 1 : 0),
                itemBuilder: (context, index) {
                  final messagesCount = _store.messages.length;
                  if (index < messagesCount) {
                    return _buildMessageBubble(
                        context, _store.messages[index]);
                  }
                  if (_store.loading && index == messagesCount) {
                    return _buildTypingIndicator(context);
                  }
                  if (_store.state == 'READY' &&
                      _store.readyInfo != null) {
                    return _buildReadyCard(context);
                  }
                  return const SizedBox.shrink();
                },
              ),
            ),
            if (_store.state != 'DONE') _buildInputBar(context),
          ],
        );
      }),
    );
  }

  Widget _buildMessageBubble(BuildContext context, AiMessage message) {
    final isUser = message.role == 'user';
    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.75,
        ),
        decoration: BoxDecoration(
          color: isUser ? AppColors.primary : AppColors.card,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(16),
            topRight: const Radius.circular(16),
            bottomLeft: Radius.circular(isUser ? 16 : 4),
            bottomRight: Radius.circular(isUser ? 4 : 16),
          ),
          border: isUser ? null : Border.all(color: AppColors.border),
        ),
        child: Text(
          message.content,
          style: TextStyle(
            color: isUser ? Colors.white : null,
            fontSize: 14,
          ),
        ),
      ),
    );
  }

  Widget _buildTypingIndicator(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(width: 4),
            _DotIndicator(delay: 0),
            const SizedBox(width: 4),
            _DotIndicator(delay: 200),
            const SizedBox(width: 4),
            _DotIndicator(delay: 400),
            const SizedBox(width: 4),
          ],
        ),
      ),
    );
  }

  Widget _buildReadyCard(BuildContext context) {
    final info = _store.readyInfo!;
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: AppColors.primaryGradient,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Trilha pronta para gerar!',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 12),
          _InfoRow(label: 'Tópico', value: info.topic),
          _InfoRow(label: 'Nível', value: info.level),
          _InfoRow(label: 'Duração', value: '${info.hours}h'),
          if (info.focus != null) _InfoRow(label: 'Foco', value: info.focus!),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _store.generating ? null : _generateTrail,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: AppColors.primary,
              ),
              child: _store.generating
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Gerar Trilha'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInputBar(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      decoration: BoxDecoration(
        color: AppColors.card,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 8,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: Row(
          children: [
            Expanded(
              child: Observer(builder: (_) {
                final blocked = _store.state == 'READY';
                return TextField(
                  controller: _controller,
                  enabled: !blocked,
                  decoration: InputDecoration(
                    hintText: blocked
                        ? 'Toque em "Gerar Trilha" acima'
                        : 'Escreva uma mensagem...',
                    border: const OutlineInputBorder(),
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 10),
                  ),
                  onSubmitted: (_) => _send(),
                  textInputAction: TextInputAction.send,
                );
              }),
            ),
            const SizedBox(width: 8),
            Observer(builder: (_) {
              return IconButton(
                onPressed: (_store.loading || _store.state == 'READY')
                    ? null
                    : _send,
                icon: const Icon(Icons.send_rounded),
                color: AppColors.primary,
                style: IconButton.styleFrom(
                  backgroundColor: AppColors.primary.withValues(alpha: 0.1),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;

  const _InfoRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Text(
            '$label: ',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.8),
              fontSize: 13,
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w600,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}

class _DotIndicator extends StatefulWidget {
  final int delay;

  const _DotIndicator({required this.delay});

  @override
  State<_DotIndicator> createState() => _DotIndicatorState();
}

class _DotIndicatorState extends State<_DotIndicator>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    Future.delayed(Duration(milliseconds: widget.delay), () {
      if (mounted) _controller.repeat(reverse: true);
    });
    _animation = Tween<double>(begin: 0.3, end: 1.0).animate(_controller);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _animation,
      child: const CircleAvatar(
        radius: 4,
        backgroundColor: AppColors.mutedForeground,
      ),
    );
  }
}
