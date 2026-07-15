import 'dart:convert';
import 'package:cts_frontend_user/models/exercise.dart';
import 'package:cts_frontend_user/services/get_api.dart';
import 'package:http/http.dart' as http;

class ExerciseService {
  Future<List<Exercise>> getExercises() async{
    final response = await http.get(Uri.parse(getAPI("Exercise")));
    if (response.statusCode == 200){
      final List<dynamic> data = jsonDecode(utf8.decode(response.bodyBytes));
      return data.map((json) => Exercise.fromJson(json)).toList();
    }else{
      throw Exception("Failed to load data");
    }
  }

  Future<List<Exercise>> getRelatedExercises(String level) async{
    final response = await http.get(Uri.parse(getAPI("Exercise/getRelatedExercises?level=$level")));
    if (response.statusCode == 200){
      final List<dynamic> data = jsonDecode(utf8.decode(response.bodyBytes));
      return data.map((json) => Exercise.fromJson(json)).toList();
    }else{
      throw Exception("Failed to load data");
    }
  }
  

}