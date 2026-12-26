import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

typedef JsonMap = Map<String, dynamic>;
typedef StringMap = Map<String, String>;

class ApiService {
  static String get baseUrl {
    if (kIsWeb || defaultTargetPlatform == TargetPlatform.windows) {
      return 'http://127.0.0.1:8000/api/v1';
    }
    return 'http://10.0.2.2:8000/api/v1';
  }

  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('auth_token');
  }

  static Future<StringMap> _headers() async {
    final token = await getToken();
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  // Ambil Semester & TA milik akun tertentu
  static Future<StringMap> getAcademicPeriod(String userKey) async {
    final prefs = await SharedPreferences.getInstance();
    return {
      'semester': prefs.getString('semester_$userKey') ?? 'Semester 8',
      'ta': prefs.getString('ta_$userKey') ?? 'TA 2026/2027',
    };
  }

  // Simpan perubahan Semester & TA milik akun tertentu
  static Future<void> saveAcademicPeriod(
    String userKey,
    String semester,
    String ta,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('semester_$userKey', semester);
    await prefs.setString('ta_$userKey', ta);
  }

  static Future<JsonMap> login(String email, String password) async {
    final res = await http.post(
      Uri.parse('$baseUrl/auth/login'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'email': email, 'password': password}),
    );
    final body = jsonDecode(res.body) as JsonMap;
    if (res.statusCode == 200 && body['success'] == true) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('auth_token', body['data']['token']);
    }
    return body;
  }

  static Future<JsonMap> register({
    required String name,
    required String nimNidn,
    required String email,
    required String prodi,
    required String role,
    required String password,
  }) async {
    final res = await http.post(
      Uri.parse('$baseUrl/auth/register'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'name': name,
        'nim_nidn': nimNidn,
        'email': email,
        'prodi': prodi,
        'role': role,
        'password': password,
      }),
    );
    final body = jsonDecode(res.body) as JsonMap;
    if ((res.statusCode == 200 || res.statusCode == 201) && body['success'] == true) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('auth_token', body['data']['token']);
    }
    return body;
  }

  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    try {
      await http.post(Uri.parse('$baseUrl/auth/logout'), headers: await _headers());
    } catch (_) {}
    await prefs.remove('auth_token');
  }

  static Future<JsonMap> getDashboard() async {
    final res = await http.get(Uri.parse('$baseUrl/dashboard'), headers: await _headers());
    return jsonDecode(res.body) as JsonMap;
  }

  static Future<JsonMap> getSubmissions() async {
    final res = await http.get(Uri.parse('$baseUrl/submissions'), headers: await _headers());
    return jsonDecode(res.body) as JsonMap;
  }

  static Future<JsonMap> createSubmission({
    required String defenseType,
    String? thesisTitle,
    String? checklistSummary,
    required String notes,
    String? filePath,
    Uint8List? fileBytes,
    String? fileName,
    Map<String, Uint8List>? extraFileBytes,
    StringMap? extraFileNames,
  }) async {
    final token = await getToken();
    final request = http.MultipartRequest('POST', Uri.parse('$baseUrl/submissions'));
    if (token != null) request.headers['Authorization'] = 'Bearer $token';

    request.fields['defense_type'] = defenseType;
    if (thesisTitle != null && thesisTitle.isNotEmpty) {
      request.fields['thesis_title'] = thesisTitle;
    }
    if (checklistSummary != null && checklistSummary.isNotEmpty) {
      request.fields['checklist_summary'] = checklistSummary;
    }
    request.fields['notes'] = notes;

    if (fileBytes != null && fileName != null) {
      request.files.add(http.MultipartFile.fromBytes('document_file', fileBytes, filename: fileName));
    } else if (filePath != null) {
      request.files.add(await http.MultipartFile.fromPath('document_file', filePath));
    }

    if (extraFileBytes != null && extraFileNames != null) {
      for (final entry in extraFileBytes.entries) {
        final name = extraFileNames[entry.key];
        if (name != null) {
          request.files.add(http.MultipartFile.fromBytes(entry.key, entry.value, filename: name));
        }
      }
    }

    final streamed = await request.send();
    final res = await http.Response.fromStream(streamed);
    return jsonDecode(res.body) as JsonMap;
  }

  // GET jika tanpa data, POST jika ada data
  static Future<JsonMap> call(String path, [JsonMap? data]) async {
    final url = Uri.parse('$baseUrl/$path');
    final res = data == null
        ? await http.get(url, headers: await _headers())
        : await http.post(url, headers: await _headers(), body: jsonEncode(data));
    return jsonDecode(res.body) as JsonMap;
  }

  static Future<JsonMap> getSchedules() async {
    final res = await http.get(Uri.parse('$baseUrl/schedules'), headers: await _headers());
    return jsonDecode(res.body) as JsonMap;
  }

  static Future<JsonMap> getGradesAndRevisions() async {
    final res = await http.get(Uri.parse('$baseUrl/grades-revisions'), headers: await _headers());
    return jsonDecode(res.body) as JsonMap;
  }
}