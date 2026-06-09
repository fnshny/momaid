import 'package:http/http.dart' as http;
import 'dart:convert';

void main() async {
  try {
    print("Testing register_token with user_id in URL...");
    var res = await http.post(
      Uri.parse('http://34.128.88.89/momaid_api/api.php?action=register_token&user_id=1'),
      body: jsonEncode({"user_id": "1", "fcm_token": "TEST_TOKEN_123"})
    );
    print("Reg Token Body: " + res.body);

    print("Testing add_reminder...");
    var res2 = await http.post(
      Uri.parse('http://34.128.88.89/momaid_api/api.php?action=add_reminder&user_id=1'),
      body: jsonEncode({"title": "Test Reminder", "time": "10:00 AM", "category": "Medical"})
    );
    print("Add Rem Body: " + res2.body);

  } catch (e) {
    print("Error: " + e.toString());
  }
}
