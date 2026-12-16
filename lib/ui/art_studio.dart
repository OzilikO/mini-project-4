import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../state/studio_state.dart';
import 'theme.dart';

/// Image output box: the painted image (or its grayscale copy) and a status line.
class ImageOutputBox extends StatelessWidget {
  const ImageOutputBox({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<StudioState>();
    final image = state.displayedImage;
    final busy = state.isPainting || state.isColorizing;

    return Column(
      children: [
        Container(
          decoration: studioBox(),
          clipBehavior: Clip.antiAlias,
          child: AspectRatio(
            aspectRatio: 3 / 2,
            child: Stack(
              fit: StackFit.expand,
              children: [
                if (image != null)
                  GestureDetector(
                    onTap: () => showFullImage(context),
                    // gaplessPlayback keeps the old image until the new one is ready.
                    child: Image.memory(
                      image,
                      fit: BoxFit.cover,
                      gaplessPlayback: true,
                    ),
                  )
                else
                  const Center(
                    child: Text(
                      'Your painting appears here',
                      style: TextStyle(
                        color: StudioColors.muted,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ),
                if (busy)
                  const ColoredBox(
                    color: Color(0x88000000),
                    child: Center(
                      child: CircularProgressIndicator(
                        color: StudioColors.sunflower,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Text(
            state.imageStatus,
            textAlign: TextAlign.center,
            style: const TextStyle(color: StudioColors.cream, fontSize: 12.5),
          ),
        ),
      ],
    );
  }

  /// Tap the image to see it full screen, with pinch to zoom.
  void showFullImage(BuildContext context) {
    final image = context.read<StudioState>().displayedImage;
    if (image == null) return;
    showDialog(
      context: context,
      builder: (_) => Dialog.fullscreen(
        backgroundColor: Colors.black,
        child: GestureDetector(
          onTap: () => Navigator.pop(context),
          child: InteractiveViewer(child: Center(child: Image.memory(image))),
        ),
      ),
    );
  }
}

/// Prompt input box with the Paint (brush) button inside it.
class PromptInputBox extends StatelessWidget {
  const PromptInputBox({super.key, required this.controller});

  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<StudioState>();

    void paint() {
      FocusScope.of(context).unfocus(); // hide the keyboard
      state.paint(controller.text);
    }

    return Container(
      decoration: studioBox(),
      padding: const EdgeInsets.fromLTRB(16, 4, 6, 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: TextField(
              controller: controller,
              minLines: 2,
              maxLines: 4,
              maxLength: 500,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => paint(),
              style: const TextStyle(color: StudioColors.cream),
              decoration: const InputDecoration(
                hintText: 'Type your prompt here.',
                counterText: '',
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: IconButton.filled(
              tooltip: 'Paint',
              onPressed: state.isPainting ? null : paint,
              style: IconButton.styleFrom(
                backgroundColor: StudioColors.sunflower,
                foregroundColor: StudioColors.boxBottom,
              ),
              icon: const Icon(Icons.brush),
            ),
          ),
        ],
      ),
    );
  }
}

/// The colorize button: grayscale + resolution from Backend server 2.
class ColorizeButton extends StatelessWidget {
  const ColorizeButton({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<StudioState>();
    final label = state.showingGray ? 'show colors' : 'colorize';

    return SizedBox(
      height: 40,
      child: FilledButton.icon(
        onPressed: state.isColorizing ? null : state.colorize,
        style: FilledButton.styleFrom(
          backgroundColor: StudioColors.boxBottom,
          foregroundColor: StudioColors.cream,
          side: BorderSide(color: Colors.white.withValues(alpha: 0.15)),
        ),
        icon: Icon(state.showingGray ? Icons.palette : Icons.filter_b_and_w),
        label: Text(label, style: const TextStyle(fontSize: 15)),
      ),
    );
  }
}
