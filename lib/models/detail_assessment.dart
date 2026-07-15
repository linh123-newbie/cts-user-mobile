
import 'package:cts_frontend_user/models/physical_test.dart';
import 'package:cts_frontend_user/models/symptom_assessment.dart';
import 'package:json_annotation/json_annotation.dart';

part 'detail_assessment.g.dart'; 

@JsonSerializable()
class DetailAssessment {
  @JsonKey(name: 'symptom', defaultValue: null)
  final SymptomAssessment symptom;

  @JsonKey(name: 'function', defaultValue: null)
  final SymptomAssessment function;

  @JsonKey(name: 'physicalResults', defaultValue: [])
  final List<PhysicalTest> answers;

  DetailAssessment({
    required this.symptom,
    required this.function,
    required this.answers,
   
  });

  factory DetailAssessment.fromJson(Map<String, dynamic> json) =>
      _$DetailAssessmentFromJson(json);

  Map<String, dynamic> toJson() => _$DetailAssessmentToJson(this);
}