import 'package:flutter/foundation.dart';

abstract final class ApiConfig {
  static const _urlDefinida = String.fromEnvironment('API_URL');

  static const tempoLimite = Duration(seconds: 15);

  static String get baseUrl {
    if (_urlDefinida.isNotEmpty) return _urlDefinida;
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:5294';
    }
    return 'http://localhost:5294';
  }
}
