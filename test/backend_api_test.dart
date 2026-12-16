import 'dart:convert';
import 'dart:typed_data';

import 'package:digi_vincent/services/backend_api.dart';
import 'package:digi_vincent/services/server_settings.dart';
import 'package:digi_vincent/state/studio_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

/// MockClient answers the requests instead of a real server.
void main() {
  final png = Uint8List.fromList([137, 80, 78, 71, 13, 10, 26, 10]);

  group('LocalBackend', () {
    test('chat sends the message and history, returns the reply', () async {
      late Map body;
      final backend = LocalBackend(
        'http://pc:5000',
        client: MockClient((request) async {
          expect(request.url.toString(), 'http://pc:5000/api/chat');
          body = jsonDecode(request.body);
          return http.Response(jsonEncode({'reply': 'Bonjour!'}), 200);
        }),
      );

      final reply = await backend.chat('Hello', [
        ChatMessage.user('Hi'),
        ChatMessage.error('network error'), // errors are not sent to the model
      ]);

      expect(reply, 'Bonjour!');
      expect(body['message'], 'Hello');
      expect(body['history'], [
        {'role': 'user', 'content': 'Hi'},
      ]);
    });

    test('paint returns the PNG and its headers', () async {
      final backend = LocalBackend(
        'http://pc:5000',
        client: MockClient(
          (_) async => http.Response.bytes(
            png,
            200,
            headers: {
              'x-image-resolution': '768x512',
              'x-generation-seconds': '4.2',
            },
          ),
        ),
      );

      final painting = await backend.paint('Sunflowers');

      expect(painting.png, png);
      expect(painting.resolution, '768x512');
      expect(painting.seconds, '4.2');
    });

    test('server error message becomes an ApiException', () async {
      final backend = LocalBackend(
        'http://pc:5000',
        client: MockClient(
          (_) async =>
              http.Response(jsonEncode({'error': 'Send a prompt'}), 400),
        ),
      );

      expect(
        () => backend.paint(''),
        throwsA(
          isA<ApiException>().having(
            (e) => e.message,
            'message',
            'Send a prompt',
          ),
        ),
      );
    });
  });

  group('CloudBackend', () {
    test('getResolution uploads the image as the "image" field', () async {
      final backend = CloudBackend(
        'http://vm:8000',
        client: MockClient((request) async {
          expect(request.url.path, '/get/resolution');
          expect(
            request.headers['content-type'],
            startsWith('multipart/form-data'),
          );
          expect(latin1.decode(request.bodyBytes), contains('name="image"'));
          return http.Response(jsonEncode({'width': 768, 'height': 512}), 200);
        }),
      );

      final resolution = await backend.getResolution(png);

      expect(resolution.width, 768);
      expect(resolution.height, 512);
    });

    test('convertGrayscale returns the image bytes', () async {
      final backend = CloudBackend(
        'http://vm:8000',
        client: MockClient((request) async {
          expect(request.url.path, '/convert/grayscale');
          return http.Response.bytes(png, 200);
        }),
      );

      expect(await backend.convertGrayscale(png), png);
    });
  });

  test('promptFrom finds the prompt in a reply', () {
    final reply = ChatMessage.assistant(
      'Here is the prompt: A wheat field at dusk.',
    );
    expect(StudioState.promptFrom(reply), 'A wheat field at dusk.');
    expect(StudioState.promptFrom(ChatMessage.assistant('Hello!')), isNull);
    expect(
      StudioState.promptFrom(ChatMessage.user('Here is the prompt: x')),
      isNull,
    );
  });

  test('server addresses are cleaned up', () {
    expect(
      ServerSettings.normalize(' 192.168.1.39:5000/ '),
      'http://192.168.1.39:5000',
    );
    expect(
      ServerSettings.normalize('http://20.1.2.3:8000'),
      'http://20.1.2.3:8000',
    );
  });
}
