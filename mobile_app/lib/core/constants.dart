class ApiConstants {
  // Can be updated to the network IP of your machine running the FastAPI backend.
  // E.g. "http://192.168.1.10:8000/api/v1" for mobile/network access.
  static const String defaultBaseUrl = 'http://localhost:8000/api/v1';
  
  // Storage keys
  static const String keyToken = 'jwt_token';
  static const String keyRefreshToken = 'jwt_refresh_token';
  static const String keyBaseUrl = 'api_base_url';
}
