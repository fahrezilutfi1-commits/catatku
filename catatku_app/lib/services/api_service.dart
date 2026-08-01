import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/transaction.dart';
import '../models/user.dart';
import 'api_exception.dart';

/// Semua panggilan ke backend Laravel dilakukan lewat class ini.
///
/// PENTING: sesuaikan [baseUrl] dengan environment testing kamu:
/// - Emulator Android  -> http://10.0.2.2:8000/api
/// - HP fisik (1 WiFi)  -> http://<IP-lokal-laptop>:8000/api  (cth. http://192.168.1.5:8000/api)
/// - iOS simulator      -> http://127.0.0.1:8000/api
class ApiService {
 static const String baseUrl = 'http://192.168.11.181:8000/api';

  static const _tokenKey = 'catatku_token';

  Future<String?> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }

  Future<void> _saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);
  }

  Future<void> _clearToken() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
  }

  Future<bool> isLoggedIn() async => (await _getToken()) != null;

  Future<Map<String, String>> _headers({bool auth = true}) async {
    final headers = {
      'Accept': 'application/json',
      'Content-Type': 'application/json',
    };
    if (auth) {
      final token = await _getToken();
      if (token != null) headers['Authorization'] = 'Bearer $token';
    }
    return headers;
  }

  /// Melempar [ApiException] dengan pesan yang enak dibaca kalau request gagal.
  void _throwIfError(http.Response res) {
    if (res.statusCode >= 200 && res.statusCode < 300) return;
    try {
      final body = jsonDecode(res.body);
      if (body['errors'] != null) {
        final firstError = (body['errors'] as Map<String, dynamic>).values.first;
        throw ApiException(firstError is List ? firstError.first.toString() : firstError.toString());
      }
      throw ApiException(body['message']?.toString() ?? 'Terjadi kesalahan (${res.statusCode})');
    } on ApiException {
      rethrow;
    } catch (_) {
      throw ApiException('Terjadi kesalahan (${res.statusCode})');
    }
  }

  // ---------- AUTH ----------

  Future<AppUser> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final res = await http.post(
      Uri.parse('$baseUrl/register'),
      headers: await _headers(auth: false),
      body: jsonEncode({
        'name': name,
        'email': email,
        'password': password,
        'password_confirmation': password,
      }),
    );
    _throwIfError(res);
    final data = jsonDecode(res.body);
    await _saveToken(data['token'] as String);
    return AppUser.fromJson(data['user']);
  }

  Future<AppUser> login({required String email, required String password}) async {
    final res = await http.post(
      Uri.parse('$baseUrl/login'),
      headers: await _headers(auth: false),
      body: jsonEncode({'email': email, 'password': password}),
    );
    _throwIfError(res);
    final data = jsonDecode(res.body);
    await _saveToken(data['token'] as String);
    return AppUser.fromJson(data['user']);
  }

  Future<void> logout() async {
    try {
      final res = await http.post(Uri.parse('$baseUrl/logout'), headers: await _headers());
      _throwIfError(res);
    } catch (_) {
      // tetap hapus token lokal walau request logout ke server gagal
    } finally {
      await _clearToken();
    }
  }

  // ---------- TRANSACTIONS ----------

  Future<List<AppTransaction>> fetchTransactions() async {
    final res = await http.get(Uri.parse('$baseUrl/transactions'), headers: await _headers());
    _throwIfError(res);
    final List<dynamic> data = jsonDecode(res.body);
    return data.map((e) => AppTransaction.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<AppTransaction> createTransaction(AppTransaction tx) async {
    final res = await http.post(
      Uri.parse('$baseUrl/transactions'),
      headers: await _headers(),
      body: jsonEncode(tx.toCreateJson()),
    );
    _throwIfError(res);
    return AppTransaction.fromJson(jsonDecode(res.body));
  }

  Future<void> deleteTransaction(int id) async {
    final res = await http.delete(Uri.parse('$baseUrl/transactions/$id'), headers: await _headers());
    _throwIfError(res);
  }

  Future<Map<String, dynamic>> fetchSummary() async {
    final res = await http.get(Uri.parse('$baseUrl/summary'), headers: await _headers());
    _throwIfError(res);
    return jsonDecode(res.body) as Map<String, dynamic>;
  }

  // ---------- SAVINGS GOAL ----------

  Future<Map<String, dynamic>> fetchSavingsGoal() async {
    final res = await http.get(Uri.parse('$baseUrl/savings-goal'), headers: await _headers());
    _throwIfError(res);
    return jsonDecode(res.body) as Map<String, dynamic>;
  }

  Future<void> updateSavingsGoal({required String name, required double target}) async {
    final res = await http.put(
      Uri.parse('$baseUrl/savings-goal'),
      headers: await _headers(),
      body: jsonEncode({'name': name, 'target': target}),
    );
    _throwIfError(res);
  }
}
