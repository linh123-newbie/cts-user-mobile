import 'dart:convert';
import 'package:cts_frontend_user/models/phalen.dart';
import 'package:cts_frontend_user/models/question.dart';
import 'package:cts_frontend_user/services/get_api.dart';
import 'package:http/http.dart' as http;

class QuestionService {
  Future<List<Question>> getSymptomQuestion() async{
    final response = await http.get(Uri.parse(getAPI("Question/symptom")));
    if (response.statusCode == 200){
      final List<dynamic> data = jsonDecode(utf8.decode(response.bodyBytes));
      return data.map((json) => Question.fromJson(json)).toList();
    }else{
      throw Exception("Failed to load questions");
    }
  }
  Future<List<Question>> getFunctionQuestion() async{
    final response = await http.get(Uri.parse(getAPI("Question/function")));
    if (response.statusCode == 200){
      final List<dynamic> data = jsonDecode(utf8.decode(response.bodyBytes));
      return data.map((json) => Question.fromJson(json)).toList();
    }else{
      throw Exception("Failed to load questions");
    }
  }
  Future<List<Phalen>> getPhalenTest() async{
    final response = await http.get(Uri.parse(getAPI("Question/phalen")));
    if (response.statusCode == 200){
      final List<dynamic> data = jsonDecode(utf8.decode(response.bodyBytes));
      return data.map((json) => Phalen.fromJson(json)).toList();
    }else{
      throw Exception("Failed to load questions");
    }
  }

}