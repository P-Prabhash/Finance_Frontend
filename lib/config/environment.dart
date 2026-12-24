import 'package:flutter/foundation.dart';

enum EnvironmentType { dev, staging, prod }

class Environment {
  static const _origin = 'https://personal-expences-backend.onrender.com';
  static const _api = '$_origin/api/v1';

  static EnvironmentType get current {
    if (kReleaseMode) return EnvironmentType.prod;
    return switch (const String.fromEnvironment('ENV')) {
      'prod' => EnvironmentType.prod,
      'staging' => EnvironmentType.staging,
      _ => EnvironmentType.dev,
    };
  }

  static String get baseUrl {
    if (current == EnvironmentType.prod) return _api;
    const url = String.fromEnvironment('BASE_URL');
    return url.isEmpty ? _api : url.replaceFirst(RegExp(r'/+$'), '');
  }

  static String get socketUrl {
    if (current == EnvironmentType.prod) return _origin;
    const socket = String.fromEnvironment('SOCKET_URL');
    return socket.isEmpty ? Uri.parse(baseUrl).origin : socket;
  }
}
