import 'package:cts_frontend_user/models/phalen.dart';
import 'package:cts_frontend_user/models/question.dart';
import 'package:cts_frontend_user/services/question_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final questionServiceProvider = Provider<QuestionService>((ref)=>QuestionService());

final fetchSymptomQuestion = FutureProvider<List<Question>>((ref) async{
  return ref.read(questionServiceProvider).getSymptomQuestion();
});
final fetchFunctionQuestion = FutureProvider<List<Question>>((ref) async{
  return ref.read(questionServiceProvider).getFunctionQuestion();
});
final fetchPhalenQuestion = FutureProvider<List<Phalen>>((ref) async{
  return ref.read(questionServiceProvider).getPhalenTest();
});
