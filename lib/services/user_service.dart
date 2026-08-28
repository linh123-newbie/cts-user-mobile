import 'dart:convert';
import 'package:cts_frontend_user/models/personal_info.dart';
import 'package:cts_frontend_user/services/get_api.dart';
import 'package:http/http.dart' as http;

class UserService {

  Future<PersonalInfo> getPersonalInfo(int userId) async {
    final uri = Uri.parse(
      getAPI("Patient/info_patient?userId=$userId"),
    );

    final response = await http.get(uri);
    final decodedBody = utf8.decode(response.bodyBytes);

    if (response.statusCode == 200) {
      final Map<String, dynamic> data = jsonDecode(decodedBody);
      return PersonalInfo.fromJson(data);
    } else {
      throw Exception(decodedBody);
    }
  }
}
