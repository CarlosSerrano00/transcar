import 'package:material_ui/material_ui.dart';

import 'chat_view_model.dart';
import 'transcar_theme.dart';

class ChatPanel extends StatefulWidget {
  const ChatPanel({
    super.key,
    required this.model,
    this.scrollController,
    this.draggable = false,
    this.onHeaderDrag,
  });

  final ChatViewModel model;
  final ScrollController? scrollController;
  final bool draggable;
  final ValueChanged<double>? onHeaderDrag;

  @override
  State<ChatPanel> createState() => _ChatPanelState();
}

class _ChatPanelState extends State<ChatPanel> {
  final textController = TextEditingController();
  final ownScrollController = ScrollController();
  int? lastCount;

  ScrollController get scrollController => widget.scrollController ?? ownScrollController;

  @override
  void dispose() {
    textController.dispose();
    ownScrollController.dispose();
    super.dispose();
  }

  Future<void> send() async {
    final text = textController.text;
    final sent = await widget.model.send(text);
    if (mounted && sent && textController.text == text) textController.clear();
  }

  void scrollForNewMessages(int count) {
    if (lastCount == count) return;
    final shouldScroll = lastCount == null ||
        !scrollController.hasClients ||
        scrollController.position.extentBefore < 100;
    lastCount = count;
    if (!shouldScroll) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && scrollController.hasClients) {
        scrollController.jumpTo(scrollController.position.minScrollExtent);
      }
    });
  }

  @override
  Widget build(BuildContext context) => Column(
    children: [
      GestureDetector(
        behavior: HitTestBehavior.opaque,
        onVerticalDragUpdate: widget.onHeaderDrag == null
            ? null
            : (details) => widget.onHeaderDrag!(details.delta.dy),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (widget.draggable)
                Center(
                  child: Container(
                    width: 42,
                    height: 4,
                    margin: const EdgeInsets.only(top: 10, bottom: 12),
                    decoration: BoxDecoration(
                      color: TranscarColors.muted,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Row(
                  children: [
                    Text(
                      'Chat',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      Expanded(
        child: StreamBuilder<List<Map<String, dynamic>>>(
          stream: widget.model.messages,
          builder: (context, snapshot) {
            final messages = snapshot.data ?? [];
            if (snapshot.hasData) scrollForNewMessages(messages.length);
            return ListView.builder(
              controller: scrollController,
              reverse: true,
              padding: const EdgeInsets.symmetric(horizontal: 18),
              itemCount: messages.length + 1,
              itemBuilder: (context, index) {
                if (index == messages.length) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (snapshot.hasError)
                        Text('No se pudo cargar el chat: ${snapshot.error}', style: const TextStyle(color: TranscarColors.muted))
                      else if (!snapshot.hasData)
                        const Center(child: CircularProgressIndicator())
                      else if (messages.isEmpty)
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 16),
                          child: Text('Aún no hay mensajes.', style: TextStyle(color: TranscarColors.muted)),
                        ),
                    ],
                  );
                }
                final messageIndex = messages.length - index - 1;
                final message = messages[messageIndex];
                final timestamp = DateTime.parse(message['created_at'] as String).toLocal();
                final previous = messageIndex > 0
                    ? DateTime.parse(messages[messageIndex - 1]['created_at'] as String).toLocal()
                    : null;
                final showTime = previous == null ||
                    previous.year != timestamp.year ||
                    previous.month != timestamp.month ||
                    previous.day != timestamp.day ||
                    previous.hour != timestamp.hour ||
                    previous.minute != timestamp.minute;
                return Column(
                  children: [
                    if (showTime)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        child: Text(
                          '${timestamp.hour.toString().padLeft(2, '0')}:${timestamp.minute.toString().padLeft(2, '0')}',
                          style: const TextStyle(color: TranscarColors.muted, fontSize: 11),
                        ),
                      ),
                    MessageBubble(
                      sender: message['sender'] as String,
                      body: message['body'] as String,
                      own: message['sender'] == widget.model.role,
                    ),
                  ],
                );
              },
            );
          },
        ),
      ),
      ListenableBuilder(
        listenable: widget.model,
        builder: (context, _) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (widget.model.error != null)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18),
                child: Text(widget.model.error!, style: const TextStyle(color: TranscarColors.text)),
              ),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 8, 14, 12),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: textController,
                      minLines: 1,
                      maxLines: 3,
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) => send(),
                      decoration: InputDecoration(
                        hintText: 'Escribe un mensaje',
                        hintStyle: const TextStyle(color: TranscarColors.muted),
                        filled: true,
                        fillColor: TranscarColors.surface,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(30),
                          borderSide: const BorderSide(color: TranscarColors.border),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(30),
                          borderSide: const BorderSide(color: TranscarColors.border),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filled(
                    tooltip: 'Enviar',
                    onPressed: widget.model.sending ? null : send,
                    style: IconButton.styleFrom(
                      backgroundColor: TranscarColors.text,
                      foregroundColor: TranscarColors.background,
                      fixedSize: const Size(48, 48),
                    ),
                    icon: const Icon(Icons.arrow_upward),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ],
  );
}

class MessageBubble extends StatelessWidget {
  const MessageBubble({
    super.key,
    required this.sender,
    required this.body,
    required this.own,
  });

  final String sender;
  final String body;
  final bool own;

  @override
  Widget build(BuildContext context) {
    final system = sender == 'sistema';
    return Align(
      alignment: system ? Alignment.center : (own ? Alignment.centerRight : Alignment.centerLeft),
      child: Container(
        constraints: const BoxConstraints(maxWidth: 300),
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: system
              ? TranscarColors.alertBackground
              : (own ? const Color(0xff171211) : const Color(0xff42312e)),
          borderRadius: BorderRadius.circular(system ? 24 : 20),
          border: Border.all(color: system ? TranscarColors.alert : TranscarColors.border),
        ),
        child: system
            ? Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.warning_amber_rounded, color: TranscarColors.alert, size: 19),
                  const SizedBox(width: 8),
                  Flexible(child: Text(body, textAlign: TextAlign.center)),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (!own)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 3),
                      child: Text(
                        sender == 'conductor' ? 'Conductor' : 'Supervisor',
                        style: const TextStyle(color: TranscarColors.muted, fontSize: 11, fontWeight: FontWeight.w700),
                      ),
                    ),
                  Text(body),
                ],
              ),
      ),
    );
  }
}
