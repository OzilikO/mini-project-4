import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../services/server_settings.dart';
import '../state/studio_state.dart';
import 'theme.dart';

/// Title bar: app name, a settings button and the round logo.
class StudioHeader extends StatelessWidget {
  const StudioHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 12, 8),
      child: Row(
        children: [
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Digi Vincent',
                  style: TextStyle(
                    color: StudioColors.cream,
                    fontSize: 26,
                    fontStyle: FontStyle.italic,
                  ),
                ),
                Text(
                  'Your famous artist: Vincent van Gogh',
                  style: TextStyle(color: StudioColors.muted, fontSize: 13),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Server addresses',
            icon: const Icon(Icons.settings, color: StudioColors.muted),
            onPressed: () => showDialog(
              context: context,
              builder: (_) => const ServerSettingsDialog(),
            ),
          ),
          const SizedBox(width: 4),
          // The logo: a sunflower, Van Gogh's best-known subject.
          Container(
            width: 54,
            height: 54,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: StudioColors.cream,
              shape: BoxShape.circle,
              border: Border.all(color: StudioColors.sunflower, width: 3),
            ),
            child: const Text('🌻', style: TextStyle(fontSize: 28)),
          ),
        ],
      ),
    );
  }
}

/// Change the addresses of Backend server 1 (computer) and 2 (cloud VM).
class ServerSettingsDialog extends StatefulWidget {
  const ServerSettingsDialog({super.key});

  @override
  State<ServerSettingsDialog> createState() => _ServerSettingsDialogState();
}

class _ServerSettingsDialogState extends State<ServerSettingsDialog> {
  late final TextEditingController local;
  late final TextEditingController cloud;

  @override
  void initState() {
    super.initState();
    final settings = context.read<StudioState>().settings;
    local = TextEditingController(text: settings.localUrl);
    cloud = TextEditingController(text: settings.cloudUrl);
  }

  @override
  void dispose() {
    local.dispose();
    cloud.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Server addresses'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: local,
            keyboardType: TextInputType.url,
            decoration: const InputDecoration(
              labelText: 'Backend server 1 (your computer)',
              helperText: 'e.g. http://192.168.1.39:5000',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: cloud,
            keyboardType: TextInputType.url,
            decoration: const InputDecoration(
              labelText: 'Backend server 2 (cloud VM)',
              helperText: 'e.g. http://20.1.2.3:8000',
              border: OutlineInputBorder(),
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () {
            local.text = ServerSettings.defaultLocalUrl;
            cloud.text = ServerSettings.defaultCloudUrl;
          },
          child: const Text('Defaults'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () async {
            await context.read<StudioState>().updateServers(
              localUrl: local.text,
              cloudUrl: cloud.text,
            );
            if (context.mounted) Navigator.pop(context);
          },
          child: const Text('Save'),
        ),
      ],
    );
  }
}
