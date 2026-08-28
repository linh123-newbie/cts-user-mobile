import 'dart:convert';
import 'package:cts_frontend_user/models/clinical_record_result.dart';
import 'package:cts_frontend_user/models/detail_assessment.dart';
import 'package:cts_frontend_user/models/latest_assessment.dart';
import 'package:cts_frontend_user/models/result.dart';
import 'package:cts_frontend_user/services/get_api.dart';
import 'package:http/http.dart' as http;

class ResultAssessmentService {
  Future<LatestAssessment> getlatestAssessment(int userId) async {
    final response = await http.get(
      Uri.parse(getAPI("Result/latest?userId=$userId")),
    );
    if (response.statusCode == 200) {
      final Map<String, dynamic> data = jsonDecode(
        utf8.decode(response.bodyBytes),
      );
      return LatestAssessment.fromJson(data);
    } else {
      throw Exception("Failed to load data");
    }
  }

  Future<List<LatestAssessment>> getlatestAssessments(int userId) async {
    final response = await http.get(
      Uri.parse(getAPI("Result/latestAssessments?userId=$userId")),
    );
    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(utf8.decode(response.bodyBytes));
      return data.map((json) => LatestAssessment.fromJson(json)).toList();
    } else {
      throw Exception("Failed to load data");
    }
  }

  Future<List<LatestAssessment>> getlatestSelfAssessments(int userId) async {
    final response = await http.get(
      Uri.parse(getAPI("Result/latestAssessments?userId=$userId")),
    );
    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(utf8.decode(response.bodyBytes));
      return data.map((json) => LatestAssessment.fromJson(json)).toList();
    } else {
      throw Exception("Failed to load data");
    }
  }

  Future<LatestAssessment> getAssessment(int userId) async {
    final response = await http.get(
      Uri.parse(getAPI("Result/latestAssessment?userId=$userId")),
    );
    if (response.statusCode == 200) {
      final Map<String, dynamic> data = jsonDecode(
        utf8.decode(response.bodyBytes),
      );
      return LatestAssessment.fromJson(data);
    } else {
      throw Exception("Failed to load data");
    }
  }

  Future<List<LatestAssessment>> getAssessments(int userId) async {
    final response = await http.get(
      Uri.parse(getAPI("Result/assessments?userId=$userId")),
    );
    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(utf8.decode(response.bodyBytes));
      return data.map((json) => LatestAssessment.fromJson(json)).toList();
    } else {
      throw Exception("Failed to load data");
    }
  }

  Future<List<LatestAssessment>> getTimeAssessments(int userId) async {
    final response = await http.get(
      Uri.parse(getAPI("Result/assessmentsTime?userId=$userId")),
    );
    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(utf8.decode(response.bodyBytes));
      return data.map((json) => LatestAssessment.fromJson(json)).toList();
    } else {
      throw Exception("Failed to load data");
    }
  }

  Future<DetailAssessment> getDetailAssessment(int userId, int id) async {
    final response = await http.get(
      Uri.parse(
        getAPI("Result/detailAssessment?userId=$userId&SelfAssessmentId=$id"),
      ),
    );
    if (response.statusCode == 200) {
      final Map<String, dynamic> data = jsonDecode(
        utf8.decode(response.bodyBytes),
      );
      return DetailAssessment.fromJson(data);
    } else {
      throw Exception("Failed to load data");
    }
  }

  Future<Result> result({required int selfAssessmentId}) async {
    final uri = Uri.parse(getAPI("SelfAssessment/result")).replace(
      queryParameters: {"selfAssessmentId": selfAssessmentId.toString()},
    );

    final response = await http.get(uri);
    final decodedBody = utf8.decode(response.bodyBytes);

    if (response.statusCode == 200) {
      final Map<String, dynamic> data = jsonDecode(decodedBody);
      return Result.fromJson(data);
    } else {
      throw Exception(decodedBody);
    }
  }

  Future<ClinicalRecordResult> getClinicalRecordResult(int userId) async {
    final uri = Uri.parse(
      getAPI("SelfAssessment/clinical_record_result?userId=$userId"),
    );

    final response = await http.get(uri);
    final decodedBody = utf8.decode(response.bodyBytes);

    if (response.statusCode == 200) {
      final Map<String, dynamic> data = jsonDecode(decodedBody);
      return ClinicalRecordResult.fromJson(data);
    } else {
      throw Exception(decodedBody);
    }
  }
}
