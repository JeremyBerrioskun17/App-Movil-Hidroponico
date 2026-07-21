import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:http/io_client.dart';

import '../models/horario_riego.dart';

class HorarioRiegoService {
  static const String _apiBase = String.fromEnvironment(
    'API_HTTPS_BASE',
    defaultValue: 'https://192.168.0.8:7001',
  );

  final String baseUrl;
  late final http.Client _client;

  HorarioRiegoService({String? baseUrl}) : baseUrl = baseUrl ?? _apiBase {
    _client = _createHttpsClient(this.baseUrl);
  }

  http.Client _createHttpsClient(String baseUrl) {
    if (!kDebugMode) return http.Client();

    final ioc = HttpClient();
    final apiHost = Uri.parse(baseUrl).host;

    ioc.badCertificateCallback = (X509Certificate cert, String host, int port) {
      return host == apiHost;
    };

    return IOClient(ioc);
  }

  Uri _uri(String path) => Uri.parse('$baseUrl$path');

  Future<List<HorarioRiego>> getAll() async {
    final uri = _uri('/api/horarios-riego');

    final res = await _client
        .get(uri, headers: {'Accept': 'application/json'})
        .timeout(const Duration(seconds: 10));

    if (res.statusCode != 200) {
      throw Exception('HTTP ${res.statusCode}: ${res.body}');
    }

    final List<dynamic> body = jsonDecode(res.body) as List<dynamic>;
    return body.map((e) => HorarioRiego.fromJson(Map<String, dynamic>.from(e))).toList();
  }

  Future<HorarioRiego> create(HorarioRiego h) async {
    final uri = _uri('/api/horarios-riego');

    String unidad = h.duracionUnidad.toUpperCase();
    if (unidad != 'M' && unidad != 'S') unidad = 'M';

    final hora = (h.horaInicio.length == 5) ? '${h.horaInicio}:00' : h.horaInicio;

    final payload = {
      'diaSemana': h.diaSemana,
      'nombreDia': h.nombreDia,
      'horaInicio': hora,
      'duracionValor': h.duracionValor,
      'duracionUnidad': unidad,
      'activo': h.activo,
    };

    final res = await _client
        .post(
          uri,
          headers: {'Content-Type': 'application/json', 'Accept': 'application/json'},
          body: jsonEncode(payload),
        )
        .timeout(const Duration(seconds: 10));

    if (res.statusCode != 200 && res.statusCode != 201) {
      throw Exception('HTTP ${res.statusCode}: ${res.body}');
    }

    return HorarioRiego.fromJson(jsonDecode(res.body) as Map<String, dynamic>);
  }

  Future<void> update(int id, HorarioRiego h) async {
    final uri = _uri('/api/horarios-riego/$id');

    final res = await _client
        .put(
          uri,
          headers: {'Content-Type': 'application/json', 'Accept': 'application/json'},
          body: jsonEncode(h.toJson()),
        )
        .timeout(const Duration(seconds: 10));

    if (res.statusCode != 204 && res.statusCode != 200) {
      throw Exception('HTTP ${res.statusCode}: ${res.body}');
    }
  }

  Future<void> delete(int id) async {
    final uri = _uri('/api/horarios-riego/$id');

    final res = await _client
        .delete(uri, headers: {'Accept': 'application/json'})
        .timeout(const Duration(seconds: 10));

    if (res.statusCode != 204 && res.statusCode != 200) {
      throw Exception('HTTP ${res.statusCode}: ${res.body}');
    }
  }
}
