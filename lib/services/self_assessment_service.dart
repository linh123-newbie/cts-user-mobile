import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:cts_frontend_user/models/self_assessment.dart';
import 'package:cts_frontend_user/services/get_api.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

class SelfAssessmentService {
  Future<Map<String, dynamic>> createSelfAssessment({
    required int userId,
    required SelfAssessment selfAssessment,
  }) async {
    final uri = Uri.parse(
      getAPI("SelfAssessment/create_self_assessment"),
    ).replace(queryParameters: {"userId": userId.toString()});

    final response = await http.post(
      uri,
      headers: {"Content-Type": "application/json"},
      body: jsonEncode(selfAssessment.toJson()),
    );
    final decodedBody = utf8.decode(response.bodyBytes);

    debugPrint("STATUS: ${response.statusCode}");
    debugPrint("BODY: ${utf8.decode(response.bodyBytes)}");

    if (response.statusCode == 200) {
      return Map<String, dynamic>.from(jsonDecode(decodedBody));
    } else {
      throw Exception(decodedBody);
    }
  }
}

final selfAssessmentServiceProvider = Provider<SelfAssessmentService>((ref) {
  return SelfAssessmentService();
});
