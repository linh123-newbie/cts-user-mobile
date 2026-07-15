import 'package:cts_frontend_user/models/physical_test.dart';
import 'package:json_annotation/json_annotation.dart';

part 'latest_assessment.g.dart'; 

@JsonSerializable()
class LatestAssessment {
  
  @JsonKey(name: 'id', defaultValue: 0)
  final int? id;

  @JsonKey(name: 'time', defaultValue: '')
  final String time;

  @JsonKey(name: 'level', defaultValue: '')
  final String level;

  @JsonKey(name: 'score', defaultValue: 0)
  final int? score;

  @JsonKey(name: 'symptomScore', defaultValue: 0)
  final int? symptomScore;

  @JsonKey(name: 'functionScore', defaultValue: 0)
  final int? functionScore;

  @JsonKey(name: 'physicalResults', defaultValue: [])
  final List<PhysicalTest>? physicalResults;

  LatestAssessment({
    this.id,
    required this.time,
    required this.level,
    this.score,
    this.symptomScore,
    this.functionScore,
    this.physicalResults
  });

  factory LatestAssessment.fromJson(Map<String, dynamic> json) =>
      _$LatestAssessmentFromJson(json);

  Map<String, dynamic> toJson() => _$LatestAssessmentToJson(this);
}