import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiClient {
  final Map<String, String> defaultHeaders = {
    'Content-Type': 'application/json',
  };

  Future<Map<String, dynamic>> getJson(String url) async {
    final res = await http.get(Uri.parse(url), headers: defaultHeaders);
    if (res.statusCode == 200) {
      return jsonDecode(res.body) as Map<String, dynamic>;
    } else {
      throw Exception('Failed GET $url (${res.statusCode})');
    }
  }
}
