
import 'package:cts_frontend_user/models/answer.dart';
import 'package:json_annotation/json_annotation.dart';

part 'symptom_assessment.g.dart'; 

@JsonSerializable()
class SymptomAssessment {
  @JsonKey(name: 'score', defaultValue: 0)
  final int score;

  @JsonKey(name: 'totalScore', defaultValue: 0)
  final int totalScore;

  @JsonKey(name: 'answers', defaultValue: [])
  final List<Answer> answers;

  SymptomAssessment({
    required this.score,
    required this.totalScore,
    required this.answers,
   
  });

  factory SymptomAssessment.fromJson(Map<String, dynamic> json) =>
      _$SymptomAssessmentFromJson(json);

  Map<String, dynamic> toJson() => _$SymptomAssessmentToJson(this);
}