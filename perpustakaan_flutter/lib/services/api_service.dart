import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  // Ganti dengan IP backend kamu saat testing di device fisik
  // Emulator Android: 10.0.2.2
  // Device fisik: IP LAN kamu, contoh: 192.168.1.10
  static const String baseUrl = 'http://10.0.2.2:3000/api';

  static String? _token;

  static void setToken(String token) {
    _token = token;
  }

  static void clearToken() {
    _token = null;
  }

  static Map<String, String> get _headers => {
    'Content-Type': 'application/json',
    if (_token != null) 'Authorization': 'Bearer $_token',
  };

  static Future<Map<String, dynamic>> _handleResponse(http.Response response) async {
    final body = jsonDecode(response.body);
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return body;
    } else {
      throw ApiException(
        message: body['message'] ?? 'Terjadi kesalahan',
        statusCode: response.statusCode,
      );
    }
  }

  // AUTH
  static Future<Map<String, dynamic>> login(String email, String password) async {
    final response = await http.post(
      Uri.parse('$baseUrl/auth/login'),
      headers: _headers,
      body: jsonEncode({'email': email, 'password': password}),
    ).timeout(const Duration(seconds: 10));
    return _handleResponse(response);
  }

  static Future<Map<String, dynamic>> register({
    required String name,
    required String email,
    required String password,
    String? phone,
    String? address,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/auth/register'),
      headers: _headers,
      body: jsonEncode({'name': name, 'email': email, 'password': password, 'phone': phone, 'address': address}),
    ).timeout(const Duration(seconds: 10));
    return _handleResponse(response);
  }

  static Future<Map<String, dynamic>> getProfile() async {
    final response = await http.get(
      Uri.parse('$baseUrl/auth/profile'),
      headers: _headers,
    ).timeout(const Duration(seconds: 10));
    return _handleResponse(response);
  }

  // BOOKS
  static Future<Map<String, dynamic>> getBooks({String? search, String? genre, int page = 1}) async {
    final queryParams = {
      'page': page.toString(),
      'limit': '20',
      if (search != null && search.isNotEmpty) 'search': search,
      if (genre != null && genre != 'Semua') 'genre': genre,
    };
    final uri = Uri.parse('$baseUrl/books').replace(queryParameters: queryParams);
    final response = await http.get(uri, headers: _headers).timeout(const Duration(seconds: 10));
    return _handleResponse(response);
  }

  static Future<Map<String, dynamic>> getBookById(int id) async {
    final response = await http.get(Uri.parse('$baseUrl/books/$id'), headers: _headers).timeout(const Duration(seconds: 10));
    return _handleResponse(response);
  }

  static Future<Map<String, dynamic>> getGenres() async {
    final response = await http.get(Uri.parse('$baseUrl/books/genres'), headers: _headers).timeout(const Duration(seconds: 10));
    return _handleResponse(response);
  }

  static Future<Map<String, dynamic>> createBook(Map<String, dynamic> data) async {
    final response = await http.post(
      Uri.parse('$baseUrl/books'),
      headers: _headers,
      body: jsonEncode(data),
    ).timeout(const Duration(seconds: 10));
    return _handleResponse(response);
  }

  static Future<Map<String, dynamic>> updateBook(int id, Map<String, dynamic> data) async {
    final response = await http.put(
      Uri.parse('$baseUrl/books/$id'),
      headers: _headers,
      body: jsonEncode(data),
    ).timeout(const Duration(seconds: 10));
    return _handleResponse(response);
  }

  static Future<Map<String, dynamic>> deleteBook(int id) async {
    final response = await http.delete(Uri.parse('$baseUrl/books/$id'), headers: _headers).timeout(const Duration(seconds: 10));
    return _handleResponse(response);
  }

  // MEMBERS
  static Future<Map<String, dynamic>> getMembers({String? search}) async {
    final queryParams = {if (search != null && search.isNotEmpty) 'search': search};
    final uri = Uri.parse('$baseUrl/members').replace(queryParameters: queryParams);
    final response = await http.get(uri, headers: _headers).timeout(const Duration(seconds: 10));
    return _handleResponse(response);
  }

  // LOANS
  static Future<Map<String, dynamic>> getLoans({String? status}) async {
    final queryParams = {if (status != null) 'status': status};
    final uri = Uri.parse('$baseUrl/loans').replace(queryParameters: queryParams);
    final response = await http.get(uri, headers: _headers).timeout(const Duration(seconds: 10));
    return _handleResponse(response);
  }

  static Future<Map<String, dynamic>> getMyLoans() async {
    final response = await http.get(Uri.parse('$baseUrl/my-loans'), headers: _headers).timeout(const Duration(seconds: 10));
    return _handleResponse(response);
  }

  static Future<Map<String, dynamic>> borrowBook(int bookId) async {
  final response = await http.post(
    Uri.parse('$baseUrl/my-loans'),
    headers: _headers,
    body: jsonEncode({'book_id': bookId}),
  ).timeout(const Duration(seconds: 10));
  return _handleResponse(response);
}

static Future<Map<String, dynamic>> cancelLoan(int loanId) async {
  final response = await http.delete(
    Uri.parse('$baseUrl/my-loans/$loanId'),
    headers: _headers,
  ).timeout(const Duration(seconds: 10));
  return _handleResponse(response);
}

  static Future<Map<String, dynamic>> createLoan(int memberId, int bookId, String dueDate) async {
    final response = await http.post(
      Uri.parse('$baseUrl/loans'),
      headers: _headers,
      body: jsonEncode({'member_id': memberId, 'book_id': bookId, 'due_date': dueDate}),
    ).timeout(const Duration(seconds: 10));
    return _handleResponse(response);
  }

  static Future<Map<String, dynamic>> returnBook(int loanId) async {
    final response = await http.put(Uri.parse('$baseUrl/loans/$loanId/return'), headers: _headers).timeout(const Duration(seconds: 10));
    return _handleResponse(response);
  }

  // DASHBOARD
  static Future<Map<String, dynamic>> getDashboard() async {
    final response = await http.get(Uri.parse('$baseUrl/dashboard'), headers: _headers).timeout(const Duration(seconds: 10));
    return _handleResponse(response);
  }
}

class ApiException implements Exception {
  final String message;
  final int statusCode;
  ApiException({required this.message, required this.statusCode});

  @override
  String toString() => message;
}
