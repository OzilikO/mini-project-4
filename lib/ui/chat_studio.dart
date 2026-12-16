import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../services/backend_api.dart';
import '../state/studio_state.dart';
import 'theme.dart';

/// Chat output box: "YOU:" and "VINCENT:" messages, newest at the bottom.
class ChatOutputBox extends StatelessWidget {
  const ChatOutputBox({super.key, required this.onUsePrompt});

  /// Called with the prompt when "Use as prompt" is pressed.
  final void Function(String prompt) onUsePrompt;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<StudioState>();
    final messages = state.messages;

    return Container(
      height: 280,
      decoration: studioBox(),
      child: messages.isEmpty && !state.isReplying
          ? const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'Say hello to Vincent, or ask him for a painting prompt.\n'
                  'Tap the mic, speak, then press send.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: StudioColors.muted,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ),
            )
          : ListView.builder(
              // reverse: the list starts at the bottom, like a chat app.
              reverse: true,
              padding: const EdgeInsets.all(14),
              itemCount: messages.length + (state.isReplying ? 1 : 0),
              itemBuilder: (context, index) {
                if (state.isReplying && index == 0) {
                  return const _TypingLine();
                }
                final i =
                    messages.length - 1 - (index - (state.isReplying ? 1 : 0));
                return _MessageLine(
                  message: messages[i],
                  onUsePrompt: onUsePrompt,
                );
              },
            ),
    );
  }
}

class _MessageLine extends StatelessWidget {
  const _MessageLine({required this.message, required this.onUsePrompt});

  final ChatMessage message;
  final void Function(String prompt) onUsePrompt;

  @override
  Widget build(BuildContext context) {
    final prompt = StudioState.promptFrom(message);
    final name = message.isUser ? 'YOU' : 'VINCENT';
    final nameColor = message.isUser
        ? StudioColors.muted
        : StudioColors.sunflower;

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: '$name: ',
                  style: TextStyle(
                    color: nameColor,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                TextSpan(
                  text: message.text,
                  style: TextStyle(
                    color: message.isError
                        ? StudioColors.error
                        : StudioColors.cream,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ],
            ),
            style: const TextStyle(fontSize: 14, height: 1.35),
          ),
          // A reply with a painting prompt can be sent to the prompt box.
          if (prompt != null)
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: () => onUsePrompt(prompt),
                icon: const Icon(Icons.arrow_upward, size: 16),
                label: const Text('Use as prompt'),
              ),
            ),
        ],
      ),
    );
  }
}

class _TypingLine extends StatelessWidget {
  const _TypingLine();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.only(bottom: 10),
      child: Text(
        'VINCENT is thinking...',
        style: TextStyle(
          color: StudioColors.muted,
          fontStyle: FontStyle.italic,
        ),
      ),
    );
  }
}

/// Voice input button, chat input box and send message button.
class MessageComposer extends StatelessWidget {
  const MessageComposer({super.key, required this.controller});

  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<StudioState>();

    void send() {
      final text = controller.text;
      if (text.trim().isEmpty) return;
      controller.clear();
      state.sendMessage(text);
    }

    Future<void> toggleMic() async {
      final problem = await state.toggleListening((text) {
        // Show the recognized words in the chat input box while speaking.
        controller.text = text;
        controller.selection = TextSelection.collapsed(offset: text.length);
      });
      if (problem != null && context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(problem)));
      }
    }

    return Row(
      children: [
        // Voice input button: red while listening.
        IconButton.filled(
          tooltip: state.isListening ? 'Stop listening' : 'Voice input',
          onPressed: toggleMic,
          style: IconButton.styleFrom(
            backgroundColor: state.isListening
                ? Colors.redAccent
                : StudioColors.boxBottom,
            foregroundColor: StudioColors.cream,
          ),
          icon: Icon(state.isListening ? Icons.stop : Icons.mic),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Container(
            decoration: studioBox(radius: 26),
            padding: const EdgeInsets.only(left: 16, right: 4),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: controller,
                    maxLength: 500,
                    textInputAction: TextInputAction.send,
                    onSubmitted: (_) => send(),
                    style: const TextStyle(color: StudioColors.cream),
                    decoration: InputDecoration(
                      hintText: state.isListening
                          ? 'Listening...'
                          : 'Type your message here.',
                      counterText: '',
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'Send message',
                  onPressed: state.isReplying ? null : send,
                  color: StudioColors.sunflower,
                  icon: const Icon(Icons.send),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
