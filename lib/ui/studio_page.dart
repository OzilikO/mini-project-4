import 'package:material_ui/material_ui.dart';

import 'art_studio.dart';
import 'chat_studio.dart';
import 'header.dart';
import 'theme.dart';

/// The only screen of the app. It owns the two text boxes (prompt and chat
/// message) so that other parts can fill them: the microphone writes into
/// the message box, and "Use as prompt" writes into the prompt box.
class StudioPage extends StatefulWidget {
  const StudioPage({super.key});

  @override
  State<StudioPage> createState() => _StudioPageState();
}

class _StudioPageState extends State<StudioPage> {
  final promptController = TextEditingController();
  final messageController = TextEditingController();

  @override
  void dispose() {
    promptController.dispose();
    messageController.dispose();
    super.dispose();
  }

  void usePrompt(String prompt) {
    promptController.text = prompt;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Prompt copied. Press the brush to paint it.'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: studioBackground),
        child: SafeArea(
          child: Column(
            children: [
              const StudioHeader(),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                  children: [
                    const SectionTitle('Art Studio'),
                    const ImageOutputBox(),
                    const SizedBox(height: 10),
                    PromptInputBox(controller: promptController),
                    const SizedBox(height: 8),
                    const ColorizeButton(),
                    const SizedBox(height: 14),
                    const SectionTitle('Chat Studio'),
                    ChatOutputBox(onUsePrompt: usePrompt),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                child: MessageComposer(controller: messageController),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// "Art Studio" / "Chat Studio" headings.
class SectionTitle extends StatelessWidget {
  const SectionTitle(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: const TextStyle(
          color: StudioColors.cream,
          fontSize: 20,
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}
