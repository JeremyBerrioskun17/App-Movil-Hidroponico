import 'dart:convert';
import 'package:http/http.dart' as http;

/// HTTP para ESP32 / comandos (5000)
/// Puedes sobreescribir: --dart-define=ESP_HTTP_BASE=http://IP:5000
class LedsApi {
  static const String apiBase = String.fromEnvironment(
    'ESP_HTTP_BASE',
    defaultValue: 'http://192.168.0.8:5000',
  );

  static Future<LedState> getState(int id) async {
    final uri = Uri.parse('$apiBase/api/leds/$id/state');
    final res = await http.get(uri).timeout(const Duration(seconds: 5));
    if (res.statusCode != 200) {
      throw Exception('HTTP ${res.statusCode}: ${res.body}');
    }
    final map = jsonDecode(res.body) as Map<String, dynamic>;
    return LedState(id: id, on: map['on'] == true);
  }

  static Future<LedState> setState(int id, bool on) async {
    final uri = Uri.parse('$apiBase/api/leds/$id/state');
    final res = await http
        .put(
          uri,
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({'on': on}),
        )
        .timeout(const Duration(seconds: 5));

    if (res.statusCode != 200) {
      throw Exception('HTTP ${res.statusCode}: ${res.body}');
    }
    final map = jsonDecode(res.body) as Map<String, dynamic>;
    return LedState(id: id, on: map['on'] == true);
  }
}

class LedState {
  final int id;
  final bool on;
  const LedState({required this.id, required this.on});
}
