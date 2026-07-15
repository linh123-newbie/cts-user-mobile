
import 'package:cts_frontend_user/models/answer.dart';
import 'package:json_annotation/json_annotation.dart';

part 'question.g.dart'; 

@JsonSerializable()
class Question {
  @JsonKey(name: 'id', defaultValue: 0)
  final int id;

  @JsonKey(name: 'content', defaultValue: '')
  final String content;

  @JsonKey(name: 'answers', defaultValue: [])
  final List<Answer> answers;

  Question({
    required this.id,
    required this.content,
    required this.answers,
   
  });

  factory Question.fromJson(Map<String, dynamic> json) =>
      _$QuestionFromJson(json);

  Map<String, dynamic> toJson() => _$QuestionToJson(this);
}