import 'package:http/http.dart' as http;
import 'dart:convert';

void main() async {
  try {
    print("Testing check_google_email...");
    var res = await http.post(
      Uri.parse('http://34.128.88.89/momaid_api/api.php?action=check_google_email'),
      body: jsonEncode({"email": "test@test.com"})
    );
    print("Status: " + res.statusCode.toString());
    print("Body: " + res.body);
  } catch (e) {
    print("Error: " + e.toString());
  }
}
