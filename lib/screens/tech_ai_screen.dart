
import 'package:material_ui/material_ui.dart';
import '../services/tech_ai_service.dart';

class TechAIMessage {
  final String text;
  final bool isUser;

  const TechAIMessage({
    required this.text,
    required this.isUser,
  });
}

class TechAIScreen extends StatefulWidget {
  const TechAIScreen({super.key});

  @override
  State<TechAIScreen> createState() => _TechAIScreenState();
}

class _TechAIScreenState extends State<TechAIScreen> {
  final TechAIService _ai = TechAIService();
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  final List<TechAIMessage> _messages = [
    const TechAIMessage(
      text: 'Привет! Я TechAI — твой помощник по электронике. '
          'Помогу выбрать смартфон, ноутбук, компьютер или аксессуары. '
          'Что тебя интересует?',
      isUser: false,
    ),
  ];

  bool _loading = false;

  Future<void> _sendMessage() async {
    final text = _controller.text.trim();

    if (text.isEmpty || _loading) return;

    setState(() {
      _messages.add(
        TechAIMessage(text: text, isUser: true),
      );
      _loading = true;
      _controller.clear();
    });

    _scrollToBottom();

    try {
      final answer = await _ai.sendMessage(text);

      if (!mounted) return;

      setState(() {
        _messages.add(
          TechAIMessage(text: answer, isUser: false),
        );
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _messages.add(
          const TechAIMessage(
            text: 'Не удалось получить ответ. Проверь подключение '
                'к интернету и настройки Firebase AI Logic.',
            isUser: false,
          ),
        );
      });

      debugPrint('TechAI error: $e');
    } finally {
      if (mounted) {
        setState(() {
          _loading = false;
        });
        _scrollToBottom();
      }
    }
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

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(Icons.smart_toy_outlined),
            SizedBox(width: 10),
            Text('TechAI'),
          ],
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.all(16),
              itemCount: _messages.length + (_loading ? 1 : 0),
              itemBuilder: (context, index) {
                if (_loading && index == _messages.length) {
                  return const Align(
                    alignment: Alignment.centerLeft,
                    child: Padding(
                      padding: EdgeInsets.all(12),
                      child: CircularProgressIndicator(),
                    ),
                  );
                }

                final message = _messages[index];

                return Align(
                  alignment: message.isUser
                      ? Alignment.centerRight
                      : Alignment.centerLeft,
                  child: Container(
                    constraints: BoxConstraints(
                      maxWidth:
                          MediaQuery.of(context).size.width * 0.82,
                    ),
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: message.isUser
                          ? Theme.of(context).colorScheme.primary
                          : Theme.of(context)
                              .colorScheme
                              .surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Text(
                      message.text,
                      style: TextStyle(
                        color: message.isUser
                            ? Theme.of(context).colorScheme.onPrimary
                            : Theme.of(context).colorScheme.onSurface,
                        fontSize: 15,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      minLines: 1,
                      maxLines: 4,
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) => _sendMessage(),
                      decoration: InputDecoration(
                        hintText: 'Спроси TechAI...',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 12,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filled(
                    onPressed: _loading ? null : _sendMessage,
                    icon: const Icon(Icons.send),
                    tooltip: 'Отправить',
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
