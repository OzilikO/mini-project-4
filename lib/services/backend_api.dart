import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;

/// An error from a backend server, with a message that can be shown to the user.
class ApiException implements Exception {
  final String message;
  ApiException(this.message);

  @override
  String toString() => message;
}

/// One message in the chat. role is "user" or "assistant", like the
/// chat format of the language model on Backend server 1.
class ChatMessage {
  final String role;
  final String text;
  final bool isError;

  ChatMessage.user(this.text) : role = 'user', isError = false;
  ChatMessage.assistant(this.text) : role = 'assistant', isError = false;
  ChatMessage.error(this.text) : role = 'assistant', isError = true;

  bool get isUser => role == 'user';

  Map<String, String> toJson() => {'role': role, 'content': text};
}

/// The result of POST /api/paint.
class Painting {
  final Uint8List png;
  final String resolution;
  final String seconds;

  Painting({
    required this.png,
    required this.resolution,
    required this.seconds,
  });
}

/// The result of POST /get/resolution.
class Resolution {
  final int width;
  final int height;

  Resolution(this.width, this.height);

  @override
  String toString() => '$width × $height px';
}

/// Shared helpers of both servers.
abstract class _Backend {
  final String baseUrl;
  final http.Client client;

  _Backend(this.baseUrl, http.Client? client)
    : client = client ?? http.Client();

  Uri url(String path) => Uri.parse('$baseUrl$path');

  /// Throw an ApiException with the server's {"error": ...} text, if any.
  void check(http.Response response) {
    if (response.statusCode == 200) return;
    var message = 'HTTP ${response.statusCode}';
    try {
      final body = jsonDecode(response.body);
      if (body is Map && body['error'] is String) message = body['error'];
    } catch (_) {
      // The body was not JSON (e.g. an HTML error page): keep the status code.
    }
    throw ApiException(message);
  }

  /// Run a request and turn network problems into readable errors.
  Future<http.Response> send(
    Future<http.Response> request,
    Duration timeout,
  ) async {
    try {
      return await request.timeout(timeout);
    } on ApiException {
      rethrow;
    } catch (error) {
      throw ApiException('Cannot reach $baseUrl ($error)');
    }
  }
}

/// Backend server 1: Flask on the local computer (chatbot + Stable Diffusion).
class LocalBackend extends _Backend {
  LocalBackend(String baseUrl, {http.Client? client}) : super(baseUrl, client);

  /// Send the message (and the earlier messages) and return Digi Vincent's reply.
  Future<String> chat(String message, List<ChatMessage> history) async {
    final response = await send(
      client.post(
        url('/api/chat'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'message': message,
          'history': [
            for (final m in history)
              if (!m.isError) m.toJson(),
          ],
        }),
      ),
      const Duration(seconds: 90),
    );
    check(response);
    return (jsonDecode(response.body) as Map)['reply'] as String;
  }

  /// Ask Stable Diffusion to paint the prompt. The answer is a PNG file.
  Future<Painting> paint(String prompt) async {
    final response = await send(
      client.post(
        url('/api/paint'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'prompt': prompt}),
      ),
      // The first image after the server starts can take a while on the GPU.
      const Duration(minutes: 3),
    );
    check(response);
    return Painting(
      png: response.bodyBytes,
      resolution: response.headers['x-image-resolution'] ?? '',
      seconds: response.headers['x-generation-seconds'] ?? '',
    );
  }
}

/// Backend server 2: Django in a Docker container on the Azure VM.
class CloudBackend extends _Backend {
  CloudBackend(String baseUrl, {http.Client? client}) : super(baseUrl, client);

  /// Upload the image as the multipart file field "image".
  Future<http.Response> _upload(String path, Uint8List png) {
    final request = http.MultipartRequest('POST', url(path))
      ..files.add(
        http.MultipartFile.fromBytes('image', png, filename: 'painting.png'),
      );
    return send(
      client.send(request).then(http.Response.fromStream),
      const Duration(seconds: 30),
    );
  }

  /// POST /get/resolution -> width and height of the image.
  Future<Resolution> getResolution(Uint8List png) async {
    final response = await _upload('/get/resolution', png);
    check(response);
    final body = jsonDecode(response.body) as Map;
    return Resolution(body['width'] as int, body['height'] as int);
  }

  /// POST /convert/grayscale -> the image in grayscale (PNG).
  Future<Uint8List> convertGrayscale(Uint8List png) async {
    final response = await _upload('/convert/grayscale', png);
    check(response);
    return response.bodyBytes;
  }
}
