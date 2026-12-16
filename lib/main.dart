import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'services/server_settings.dart';
import 'state/studio_state.dart';
import 'ui/studio_page.dart';
import 'ui/theme.dart';

/// Digi Vincent: EE471 Mini Project 4.
///
/// Art Studio:  prompt -> Backend server 1 (Stable Diffusion) -> image,
///              colorize -> Backend server 2 (cloud) -> resolution + grayscale.
/// Chat Studio: voice -> text on the phone -> Backend server 1 (SmolLM2) -> reply.
Future<void> main() async {
  // Needed before reading the saved settings (a plugin call) in main().
  WidgetsFlutterBinding.ensureInitialized();
  final settings = await ServerSettings.load();
  runApp(DigiVincentApp(state: StudioState(settings: settings)));
}

class DigiVincentApp extends StatelessWidget {
  const DigiVincentApp({super.key, required this.state});

  final StudioState state;

  @override
  Widget build(BuildContext context) {
    // Every widget below can read and change the same StudioState.
    return ChangeNotifierProvider.value(
      value: state,
      child: MaterialApp(
        title: 'Digi Vincent',
        debugShowCheckedModeBanner: false,
        theme: buildStudioTheme(),
        home: const StudioPage(),
      ),
    );
  }
}
