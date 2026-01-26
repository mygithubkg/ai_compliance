import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;

import '../models/app_models.dart';

class ApiService {
  ApiService._internal();
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;

  final http.Client _client = http.Client();
  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  static const String _androidBaseUrl = 'http://10.0.2.2:8000';
  static const String _iosBaseUrl = 'http://127.0.0.1:8000';

  String get _baseUrl {
    if (kIsWeb) return _iosBaseUrl;
    try {
      if (Platform.isIOS) return _iosBaseUrl;
    } catch (_) {}
    return _androidBaseUrl;
  }

  Future<String?> _token() => _storage.read(key: 'auth_token');

  Future<void> _saveToken(String token) => _storage.write(key: 'auth_token', value: token);

  Future<Map<String, String>> _authHeaders({Map<String, String>? extra}) async {
    final token = await _token();
    if (token == null) throw Exception('Not authenticated');
    return {
      'Authorization': 'Bearer $token',
      ...?extra,
    };
  }

  Future<User> login(String email, String password) async {
    final uri = Uri.parse('$_baseUrl/api/v1/auth/login');
    final response = await _client.post(
      uri,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'email': email, 'password': password}),
    );

    if (response.statusCode >= 200 && response.statusCode < 300) {
      final Map<String, dynamic> body = jsonDecode(response.body);
      final token = body['access_token'] ?? body['token'];
      if (token is String && token.isNotEmpty) {
        await _saveToken(token);
      }
      final userJson = body['user'] ?? body;
      return User.fromJson(userJson as Map<String, dynamic>);
    }

    throw Exception(_readableError(response));
  }

  Future<List<NewsArticle>> fetchNews(int companyId) async {
    final headers = await _authHeaders();
    final uri = Uri.parse('$_baseUrl/api/v1/fetch-news?company_id=$companyId');
    final response = await _client.get(uri, headers: headers);

    if (response.statusCode >= 200 && response.statusCode < 300) {
      final List<dynamic> jsonList = jsonDecode(response.body);
      return jsonList.map((e) => NewsArticle.fromJson(e as Map<String, dynamic>)).toList();
    }

    throw Exception(_readableError(response));
  }

  Future<ScanLog> uploadMedia(File file, String type) async {
    final headers = await _authHeaders();
    final uri = Uri.parse('$_baseUrl/api/v1/defense/analyze-media');
    final request = http.MultipartRequest('POST', uri)
      ..headers.addAll(headers)
      ..fields['type'] = type
      ..files.add(await http.MultipartFile.fromPath('file', file.path));

    final streamed = await request.send();
    final response = await http.Response.fromStream(streamed);

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return ScanLog.fromJson(jsonDecode(response.body) as Map<String, dynamic>);
    }

    throw Exception(_readableError(response));
  }

  Future<AuditResult> uploadDocument(File file) async {
    final headers = await _authHeaders();
    final uri = Uri.parse('$_baseUrl/api/v1/defense/analyze-document');
    final request = http.MultipartRequest('POST', uri)
      ..headers.addAll(headers)
      ..files.add(await http.MultipartFile.fromPath('file', file.path));

    final streamed = await request.send();
    final response = await http.Response.fromStream(streamed);

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return AuditResult.fromJson(jsonDecode(response.body) as Map<String, dynamic>);
    }

    throw Exception(_readableError(response));
  }

  Future<Uint8List> downloadReport(int userId) async {
    final headers = await _authHeaders();
    final uri = Uri.parse('$_baseUrl/api/v1/reports/weekly-summary?user_id=$userId');
    final response = await _client.get(uri, headers: headers);

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return response.bodyBytes;
    }

    throw Exception(_readableError(response));
  }

  String _readableError(http.Response response) {
    try {
      final Map<String, dynamic> body = jsonDecode(response.body);
      if (body['detail'] != null) return body['detail'].toString();
      if (body['message'] != null) return body['message'].toString();
    } catch (_) {}
    return 'Request failed (${response.statusCode})';
  }
}
