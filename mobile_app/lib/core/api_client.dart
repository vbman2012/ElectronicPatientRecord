import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'constants.dart';

class ApiException implements Exception {
  final String message;
  final int statusCode;
  ApiException(this.message, this.statusCode);

  @override
  String toString() => 'ApiException: $message (Status: $statusCode)';
}

class ApiClient {
  static final ApiClient _instance = ApiClient._internal();
  factory ApiClient() => _instance;
  ApiClient._internal();

  String _baseUrl = ApiConstants.defaultBaseUrl;

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    _baseUrl = prefs.getString(ApiConstants.keyBaseUrl) ?? ApiConstants.defaultBaseUrl;
  }

  String get baseUrl => _baseUrl;

  Future<void> setBaseUrl(String newUrl) async {
    _baseUrl = newUrl;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(ApiConstants.keyBaseUrl, newUrl);
  }

  Future<Map<String, String>> _getHeaders({bool isMultipart = false}) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString(ApiConstants.keyToken);
    
    final headers = <String, String>{};
    if (!isMultipart) {
      headers['Content-Type'] = 'application/json';
      headers['Accept'] = 'application/json';
    }
    
    if (token != null && token.isNotEmpty) {
      headers['Authorization'] = 'Bearer $token';
    }
    return headers;
  }

  Future<dynamic> get(String path) async {
    final url = Uri.parse('$_baseUrl$path');
    final headers = await _getHeaders();
    try {
      final response = await http.get(url, headers: headers);
      return _processResponse(response);
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException('Network connection failed: $e', 0);
    }
  }

  Future<dynamic> post(String path, {dynamic body}) async {
    final url = Uri.parse('$_baseUrl$path');
    final headers = await _getHeaders();
    try {
      final response = await http.post(
        url,
        headers: headers,
        body: body != null ? jsonEncode(body) : null,
      );
      return _processResponse(response);
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException('Network connection failed: $e', 0);
    }
  }

  Future<dynamic> put(String path, {dynamic body}) async {
    final url = Uri.parse('$_baseUrl$path');
    final headers = await _getHeaders();
    try {
      final response = await http.put(
        url,
        headers: headers,
        body: body != null ? jsonEncode(body) : null,
      );
      return _processResponse(response);
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException('Network connection failed: $e', 0);
    }
  }

  Future<dynamic> delete(String path) async {
    final url = Uri.parse('$_baseUrl$path');
    final headers = await _getHeaders();
    try {
      final response = await http.delete(url, headers: headers);
      return _processResponse(response);
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException('Network connection failed: $e', 0);
    }
  }

  Future<dynamic> postMultipart(
    String path, {
    required Map<String, String> fields,
    required File file,
    required String fileParamName,
  }) async {
    final url = Uri.parse('$_baseUrl$path');
    final headers = await _getHeaders(isMultipart: true);
    
    try {
      final request = http.MultipartRequest('POST', url);
      request.headers.addAll(headers);
      request.fields.addAll(fields);
      
      final stream = http.ByteStream(file.openRead());
      final length = await file.length();
      final multipartFile = http.MultipartFile(
        fileParamName,
        stream,
        length,
        filename: file.path.split('/').last,
      );
      request.files.add(multipartFile);
      
      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);
      return _processResponse(response);
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException('Network connection failed: $e', 0);
    }
  }

  dynamic _processResponse(http.Response response) {
    final body = response.body;
    dynamic jsonDecoded;
    try {
      if (body.isNotEmpty) {
        jsonDecoded = jsonDecode(body);
      }
    } catch (_) {
      // Body isn't JSON
    }

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return jsonDecoded ?? body;
    } else {
      String errorMessage = 'Something went wrong';
      if (jsonDecoded != null && jsonDecoded is Map) {
        if (jsonDecoded.containsKey('detail')) {
          final detail = jsonDecoded['detail'];
          if (detail is String) {
            errorMessage = detail;
          } else if (detail is List && detail.isNotEmpty) {
            errorMessage = detail.first['msg'] ?? detail.toString();
          } else {
            errorMessage = detail.toString();
          }
        }
      }
      throw ApiException(errorMessage, response.statusCode);
    }
  }
}
