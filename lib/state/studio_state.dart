import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:speech_to_text/speech_to_text.dart';

import '../services/backend_api.dart';
import '../services/server_settings.dart';

/// Everything the app shows, in one ChangeNotifier (like MyAppState in the
/// Week 10 Flutter codelab). Widgets read it with context.watch and call its
/// methods; notifyListeners() redraws them.
class StudioState extends ChangeNotifier {
  StudioState({required this.settings, SpeechToText? speech})
    : _speech = speech ?? SpeechToText();

  final ServerSettings settings;
  final SpeechToText _speech;

  LocalBackend get _local => LocalBackend(settings.localUrl);
  CloudBackend get _cloud => CloudBackend(settings.cloudUrl);

  // ---------- Chat Studio ----------

  final List<ChatMessage> messages = [];
  bool isReplying = false;

  /// Send the text to Backend server 1. Both messages appear in the chat box.
  Future<void> sendMessage(String text) async {
    final message = text.trim();
    if (message.isEmpty || isReplying) return;

    final history = List<ChatMessage>.of(messages);
    messages.add(ChatMessage.user(message));
    isReplying = true;
    notifyListeners();
    try {
      final reply = await _local.chat(message, history);
      messages.add(ChatMessage.assistant(reply));
    } on ApiException catch (error) {
      messages.add(ChatMessage.error('Digi Vincent did not answer: $error'));
    } finally {
      isReplying = false;
      notifyListeners();
    }
  }

  /// "Here is the prompt: A starry night..." -> "A starry night..."
  static String? promptFrom(ChatMessage message) {
    if (message.isUser || message.isError) return null;
    final match = RegExp(
      r'here is the prompt:\s*(.+)',
      caseSensitive: false,
      dotAll: true,
    ).firstMatch(message.text);
    return match?.group(1)?.trim();
  }

  // ---------- Voice input (speech-to-text on the phone) ----------

  bool isListening = false;

  /// Start or stop listening. The recognized words are passed to onText
  /// while the user speaks, so they appear in the chat input box live.
  Future<String?> toggleListening(void Function(String text) onText) async {
    if (isListening) {
      await _speech.stop();
      isListening = false;
      notifyListeners();
      return null;
    }

    // Asks for the microphone permission the first time.
    final available = await _speech.initialize(
      onStatus: (status) {
        if (status == 'done' || status == 'notListening') {
          isListening = false;
          notifyListeners();
        }
      },
      onError: (_) {
        isListening = false;
        notifyListeners();
      },
    );
    if (!available) {
      return 'Speech recognition is not available. Allow the microphone, '
          'and check that the Google app is installed.';
    }

    isListening = true;
    notifyListeners();
    await _speech.listen(
      onResult: (result) => onText(result.recognizedWords),
      listenOptions: SpeechListenOptions(
        partialResults: true,
        localeId: 'en_US',
      ),
    );
    return null;
  }

  // ---------- Art Studio ----------

  Uint8List? colorImage; // painted by Stable Diffusion (Backend server 1)
  Uint8List? grayImage; // converted by Backend server 2
  bool showingGray = false;
  bool isPainting = false;
  bool isColorizing = false;
  String imageStatus = 'Write a prompt and press the brush to paint.';

  /// The image in the Image output box.
  Uint8List? get displayedImage => showingGray ? grayImage : colorImage;

  /// Send the prompt to Backend server 1 and show the painted image.
  Future<void> paint(String text) async {
    final prompt = text.trim();
    if (prompt.isEmpty || isPainting) return;

    isPainting = true;
    imageStatus = 'Digi Vincent is painting...';
    notifyListeners();
    try {
      final painting = await _local.paint(prompt);
      colorImage = painting.png;
      grayImage = null;
      showingGray = false;
      imageStatus = 'Painted ${painting.resolution} in ${painting.seconds} s';
    } on ApiException catch (error) {
      imageStatus = 'Painting failed: $error';
    } finally {
      isPainting = false;
      notifyListeners();
    }
  }

  /// The colorize button: send the painted image to Backend server 2, which
  /// returns its resolution and a grayscale copy. Pressing it again shows
  /// the colors again.
  Future<void> colorize() async {
    final image = colorImage;
    if (image == null) {
      imageStatus = 'Paint an image first.';
      notifyListeners();
      return;
    }
    if (showingGray) {
      showingGray = false;
      imageStatus = 'Showing the original colors.';
      notifyListeners();
      return;
    }
    if (isColorizing) return;

    isColorizing = true;
    imageStatus = 'Sending the image to the cloud...';
    notifyListeners();
    try {
      // The two requests run at the same time.
      final results = await Future.wait([
        _cloud.getResolution(image),
        _cloud.convertGrayscale(image),
      ]);
      final resolution = results[0] as Resolution;
      grayImage = results[1] as Uint8List;
      showingGray = true;
      imageStatus = 'Cloud: resolution $resolution, converted to grayscale';
    } on ApiException catch (error) {
      imageStatus = 'Cloud request failed: $error';
    } finally {
      isColorizing = false;
      notifyListeners();
    }
  }

  // ---------- Settings ----------

  Future<void> updateServers({
    required String localUrl,
    required String cloudUrl,
  }) async {
    settings
      ..localUrl = ServerSettings.normalize(localUrl)
      ..cloudUrl = ServerSettings.normalize(cloudUrl);
    await settings.save();
    notifyListeners();
  }
}
