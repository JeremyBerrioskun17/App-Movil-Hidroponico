import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:http/io_client.dart';

import '../models/cosecha.dart';

class CosechaApi {
  /// Backend seguro para DB (HTTPS :7001)
  static const String apiBase = String.fromEnvironment(
    'API_HTTPS_BASE',
    defaultValue: 'https://192.168.0.8:7001',
  );

  // ✅ ESTE es el cambio clave: usar un cliente HTTPS que ignore el cert SOLO en debug
  static final http.Client _client = _createHttpsClient();

  static http.Client _createHttpsClient() {
    if (!kDebugMode) return http.Client(); // en release NO ignores certificados

    final ioc = HttpClient();
    final apiHost = Uri.parse(apiBase).host;

    ioc.badCertificateCallback = (X509Certificate cert, String host, int port) {
      return host == apiHost; // solo ese host
    };

    return IOClient(ioc);
  }

  static Uri _uri(String path) => Uri.parse('$apiBase$path');

  static Uri _uriWithParams(String path, [Map<String, dynamic>? params]) {
    final uri = Uri.parse('$apiBase$path');
    if (params != null && params.isNotEmpty) {
      return uri.replace(queryParameters: params.map((k, v) => MapEntry(k, v.toString())));
    }
    return uri;
  }

  static Future<List<Cosecha>> listCosechas([Map<String, dynamic>? params]) async {
    final uri = _uriWithParams('/api/cosechas', params);

    final res = await _client
        .get(uri, headers: {'Accept': 'application/json'})
        .timeout(const Duration(seconds: 10));

    if (res.statusCode != 200) {
      throw Exception('HTTP ${res.statusCode}: ${res.body}');
    }

    final body = jsonDecode(res.body);

    List<dynamic> arr;
    if (body is Map && body['items'] is List) {
      arr = body['items'] as List<dynamic>;
    } else if (body is List) {
      arr = body;
    } else {
      throw Exception('Formato inesperado en /api/cosechas: ${res.body}');
    }

    return arr.map((e) => Cosecha.fromJson(Map<String, dynamic>.from(e))).toList();
  }

  static Future<Cosecha> getCosecha(int id) async {
    final uri = _uri('/api/cosechas/$id');
    final res = await _client
        .get(uri, headers: {'Accept': 'application/json'})
        .timeout(const Duration(seconds: 10));

    if (res.statusCode != 200) throw Exception('HTTP ${res.statusCode}: ${res.body}');
    return Cosecha.fromJson(Map<String, dynamic>.from(jsonDecode(res.body)));
  }

  static Future<Cosecha> createCosecha(Cosecha c) async {
    final uri = _uri('/api/cosechas');

    final payload = {
      "hidroponicoId": c.hidroponicoId,
      "nombreZafra": c.nombre,
      "fechaInicio": c.fechaInicio.toIso8601String(),
      "fechaEstimulada": c.fechaInicio.toIso8601String(),
      "fechaFin": c.fechaFin.toIso8601String(),
      "observaciones": c.observaciones,
      "estado": c.estado,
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

    return Cosecha.fromJson(Map<String, dynamic>.from(jsonDecode(res.body)));
  }

  static Future<Cosecha> updateCosecha(int id, Cosecha c) async {
    final uri = _uri('/api/cosechas/$id');

    final payload = {
      "hidroponicoId": c.hidroponicoId,
      "nombreZafra": c.nombre,
      "fechaInicio": c.fechaInicio.toIso8601String(),
      "fechaFin": c.fechaFin.toIso8601String(),
      "observaciones": c.observaciones,
      "estado": c.estado,
    };

    final res = await _client
        .put(
          uri,
          headers: {'Content-Type': 'application/json', 'Accept': 'application/json'},
          body: jsonEncode(payload),
        )
        .timeout(const Duration(seconds: 10));

    if (res.statusCode != 200) throw Exception('HTTP ${res.statusCode}: ${res.body}');
    return Cosecha.fromJson(Map<String, dynamic>.from(jsonDecode(res.body)));
  }

  static Future<void> deleteCosecha(int id) async {
    final uri = _uri('/api/cosechas/$id');
    final res = await _client
        .delete(uri, headers: {'Accept': 'application/json'})
        .timeout(const Duration(seconds: 10));

    if (res.statusCode != 200 && res.statusCode != 204) {
      throw Exception('HTTP ${res.statusCode}: ${res.body}');
    }
  }
}
