import 'package:shared_preferences/shared_preferences.dart';

/// The addresses of the two backend servers, saved on the phone.
///
/// Backend server 1 runs on the computer in the same Wi-Fi network, so its
/// address is the computer's local IP (192.168.x.x). Backend server 2 runs on
/// the Azure VM. Both can be changed in the app's settings dialog, because
/// the local IP changes when you switch to another Wi-Fi or a hotspot.
///
/// Defaults can also be given at build time:
///   flutter run --dart-define=LOCAL_URL=http://192.168.1.39:5000
class ServerSettings {
  static const defaultLocalUrl = String.fromEnvironment(
    'LOCAL_URL',
    defaultValue: 'http://192.168.1.39:5000',
  );
  static const defaultCloudUrl = String.fromEnvironment(
    'CLOUD_URL',
    defaultValue: 'http://74.152.68.133:8000',
  );

  static const _localKey = 'localUrl';
  static const _cloudKey = 'cloudUrl';

  String localUrl;
  String cloudUrl;

  ServerSettings({required this.localUrl, required this.cloudUrl});

  /// Read the saved addresses (or the defaults on the first start).
  static Future<ServerSettings> load() async {
    final prefs = await SharedPreferences.getInstance();
    return ServerSettings(
      localUrl: prefs.getString(_localKey) ?? defaultLocalUrl,
      cloudUrl: prefs.getString(_cloudKey) ?? defaultCloudUrl,
    );
  }

  Future<void> save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_localKey, localUrl);
    await prefs.setString(_cloudKey, cloudUrl);
  }

  /// "http://1.2.3.4:8000/" -> "http://1.2.3.4:8000"
  static String normalize(String url) {
    var value = url.trim();
    while (value.endsWith('/')) {
      value = value.substring(0, value.length - 1);
    }
    if (!value.startsWith('http://') && !value.startsWith('https://')) {
      value = 'http://$value';
    }
    return value;
  }
}
