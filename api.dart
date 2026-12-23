import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;

class ApiException implements Exception {
  final String message;
  final int? status;
  ApiException(this.message, [this.status]);
  @override
  String toString() => message;
}

class Api {
  // Existing deployed Cloudflare Worker. Change only if the endpoint changes.
  static const String baseUrl = 'https://ef-persian-server.amirefotbal875.workers.dev';
  static String? token;

  static Map<String, String> get headers => {
    'Content-Type': 'application/json',
    if (token != null && token!.isNotEmpty) 'Authorization': 'Bearer $token',
  };

  static Future<dynamic> request(String method, String path,
      {Map<String, dynamic>? body, Map<String, String>? query}) async {
    final uri = Uri.parse('$baseUrl$path').replace(queryParameters: query);
    late http.Response response;
    try {
      switch (method) {
        case 'GET': response = await http.get(uri, headers: headers).timeout(const Duration(seconds: 25)); break;
        case 'POST': response = await http.post(uri, headers: headers, body: jsonEncode(body ?? {})).timeout(const Duration(seconds: 35)); break;
        case 'PATCH': response = await http.patch(uri, headers: headers, body: jsonEncode(body ?? {})).timeout(const Duration(seconds: 25)); break;
        case 'DELETE': response = await http.delete(uri, headers: headers).timeout(const Duration(seconds: 25)); break;
        default: throw ApiException('روش درخواست پشتیبانی نمی‌شود.');
      }
    } on SocketException { throw ApiException('اتصال اینترنت برقرار نیست.'); }
      on http.ClientException { throw ApiException('ارتباط با سرور برقرار نشد.'); }
      on Exception catch (e) { if (e is ApiException) rethrow; throw ApiException('ارتباط با سرور زمان‌بر شد.'); }
    dynamic data;
    try { data = jsonDecode(response.body); } catch (_) { data = {}; }
    if (response.statusCode < 200 || response.statusCode >= 300 || data is Map && data['ok'] == false) {
      throw ApiException(data is Map ? (data['error']?.toString() ?? 'خطای سرور') : 'خطای سرور', response.statusCode);
    }
    return data;
  }

  static Future<Map<String, dynamic>> login(String username, String password) async =>
      Map<String, dynamic>.from(await request('POST', '/api/v1/auth/login', body: {'username': username, 'password': password}));
  static Future<void> register(String username, String displayName, String password) async =>
      await request('POST', '/api/v1/auth/register', body: {'username': username, 'displayName': displayName, 'password': password});
  static Future<Map<String, dynamic>> me() async => Map<String, dynamic>.from(await request('GET', '/api/v1/auth/me'));
  static Future<void> logout() async => await request('POST', '/api/v1/auth/logout');
  static Future<Map<String, dynamic>> feed({bool following = false}) async => Map<String, dynamic>.from(await request('GET', '/api/v1/feed', query: {'following': following ? '1' : '0', 'limit': '25'}));
  static Future<Map<String, dynamic>> socialSearch(String q) async => Map<String, dynamic>.from(await request('GET', '/api/v1/search', query: {'q': q}));
  static Future<Map<String, dynamic>> notifications() async => Map<String, dynamic>.from(await request('GET', '/api/v1/notifications', query: {'limit': '15'}));
  static Future<void> markNotificationsRead() async => await request('POST', '/api/v1/notifications/read');
  static Future<Map<String, dynamic>> profile(String username) async => Map<String, dynamic>.from(await request('GET', '/api/v1/profiles/${Uri.encodeComponent(username)}'));
  static Future<void> updateProfile(String name, String bio, String avatar) async => await request('PATCH', '/api/v1/profile', body: {'displayName': name, 'bio': bio, 'avatarUrl': avatar});
  static Future<void> updateCredentials(String username, String currentPassword, String newPassword) async => await request('PATCH', '/api/v1/account/credentials', body: {'username': username, 'currentPassword': currentPassword, 'newPassword': newPassword});
  static Future<void> reportAccount(String userId, String reason) async => await request('POST', '/api/v1/account-reports', body: {'username': userId.replaceFirst(RegExp(r'^@'), ''), 'reason': reason});
  static Future<void> follow(String id, bool value) async => await request(value ? 'POST' : 'DELETE', '/api/v1/follows/$id');
  static Future<void> like(String id) async => await request('POST', '/api/v1/videos/$id/like');
  static Future<void> view(String id) async => await request('POST', '/api/v1/videos/$id/view');
  static Future<void> deleteVideo(String id) async => await request('DELETE', '/api/v1/videos/$id');
  static Future<void> report(String type, String id, String reason, String details) async => await request('POST', '/api/v1/reports', body: {'targetType': type, 'targetId': id, 'reason': reason, 'details': details});
  static Future<Map<String, dynamic>> uploadAuth() async => Map<String, dynamic>.from(await request('POST', '/api/v1/videos/upload-auth'));
  static Future<Map<String, dynamic>> publishVideo({required String fileId, required String url, required String mime, required int size, required double duration, required String title, required String description}) async => Map<String, dynamic>.from(await request('POST', '/api/v1/videos', body: {'fileId': fileId, 'videoUrl': url, 'mimeType': mime, 'sizeBytes': size, 'durationSeconds': duration, 'title': title, 'description': description}));
  static Future<Map<String, dynamic>> latestAppUpdate({required int build}) async => Map<String, dynamic>.from(await request('GET', '/api/v1/announcements/latest', query: {'build': '$build'}));
  static Future<Map<String, dynamic>> admin(String path, {String method = 'GET', Map<String, dynamic>? body, Map<String, String>? query}) async => Map<String, dynamic>.from(await request(method, '/api/v1/admin/$path', body: body, query: query));
}
