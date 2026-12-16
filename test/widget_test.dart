import 'package:digi_vincent/main.dart';
import 'package:digi_vincent/services/server_settings.dart';
import 'package:digi_vincent/state/studio_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// A tall phone screen, so the whole list is built without scrolling.
void usePhoneScreen(WidgetTester tester) {
  tester.view.physicalSize = const Size(1080, 3000);
  tester.view.devicePixelRatio = 2.75;
  addTearDown(tester.view.reset);
}

void main() {
  testWidgets('shows every part of the layout', (tester) async {
    usePhoneScreen(tester);
    final settings = ServerSettings(
      localUrl: 'http://local',
      cloudUrl: 'http://cloud',
    );
    await tester.pumpWidget(
      DigiVincentApp(state: StudioState(settings: settings)),
    );

    expect(find.text('Digi Vincent'), findsOneWidget);
    expect(find.text('Art Studio'), findsOneWidget);
    expect(find.text('Chat Studio'), findsOneWidget);
    expect(find.text('Type your prompt here.'), findsOneWidget);
    expect(find.text('Type your message here.'), findsOneWidget);
    expect(find.byIcon(Icons.brush), findsOneWidget); // Paint button
    expect(find.text('colorize'), findsOneWidget); // colorize button
    expect(find.byIcon(Icons.mic), findsOneWidget); // Voice input button
    expect(find.byIcon(Icons.send), findsOneWidget); // Send message button
  });

  testWidgets('colorize without an image asks to paint first', (tester) async {
    usePhoneScreen(tester);
    final settings = ServerSettings(
      localUrl: 'http://local',
      cloudUrl: 'http://cloud',
    );
    await tester.pumpWidget(
      DigiVincentApp(state: StudioState(settings: settings)),
    );

    await tester.tap(find.text('colorize'));
    await tester.pump();

    expect(find.text('Paint an image first.'), findsOneWidget);
  });
}
