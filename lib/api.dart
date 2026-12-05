// Konfigurasi API — base URL server.
// UBAH URL SERVER DI SINI SAJA (1 tempat untuk semua fitur).
const String appBaseUrl = 'http://lann-china.pteroq.biz.id:2996';

class ApiConfig {
  static String? _cachedBaseUrl;

  /// Base URL server (synchronous, mengikuti [appBaseUrl]).
  static String get baseUrl => _cachedBaseUrl ?? appBaseUrl;

  /// Base URL server (async, untuk kompatibilitas).
  static Future<String> get baseUrlAsync async => baseUrl;

  /// Override base URL (misalnya dari pengaturan server).
  static void setBaseUrl(String url) {
    _cachedBaseUrl = url.endsWith('/') ? url.substring(0, url.length - 1) : url;
  }
}
