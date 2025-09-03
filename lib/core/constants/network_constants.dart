class NetworkConstants {
  static const String baseUrl = 'https://rest.coincap.io/v3';

  // Endpoints
  static const String assetsEndpoint = '/assets';

  // Timeouts
  static const int connectTimeoutMs = 30000;
  static const int receiveTimeoutMs = 30000;
  static const int sendTimeoutMs = 30000;

  // Headers
  static final Map<String, String> defaultHeaders = {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };

  // Query Parameters
  static const String limitParam = 'limit';
  static const String offsetParam = 'offset';
}
