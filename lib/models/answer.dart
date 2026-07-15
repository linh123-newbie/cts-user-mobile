
import 'package:json_annotation/json_annotation.dart';

part 'answer.g.dart'; 

@JsonSerializable()
class Answer {
  @JsonKey(name: 'id', defaultValue: 0)
  final int id;

  @JsonKey(name: 'answerContent', defaultValue: '')
  final String answerContent;

  @JsonKey(name: 'question', defaultValue: '')
  final String? question;

  @JsonKey(name: 'rate', defaultValue: 0)
  final int rate;
  
  Answer({
    required this.id,
    this.question,
    required this.answerContent,
    required this.rate,
  });

  factory Answer.fromJson(Map<String, dynamic> json) =>
      _$AnswerFromJson(json);

  Map<String, dynamic> toJson() => _$AnswerToJson(this);
}