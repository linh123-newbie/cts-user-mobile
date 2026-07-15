import 'package:cts_frontend_user/models/physical_test.dart';
import 'package:cts_frontend_user/models/symptom_area.dart';
import 'package:json_annotation/json_annotation.dart';

part 'self_assessment.g.dart';

@JsonSerializable()
class SelfAssessment {
  @JsonKey(name: 'symptomAreas', defaultValue: [])
  final List<SymptomArea> symptomAreas;

  @JsonKey(name: 'bctqAnswerIds', defaultValue: [])
  final List<int> bctqAnswerIds;

  @JsonKey(name: 'physicalDetails', defaultValue: [])
  final List<PhysicalTest> physicalDetails;

  SelfAssessment({
    required this.symptomAreas,
    required this.bctqAnswerIds,
    required this.physicalDetails,
  });

  factory SelfAssessment.fromJson(Map<String, dynamic> json) =>
      _$SelfAssessmentFromJson(json);

  Map<String, dynamic> toJson() => _$SelfAssessmentToJson(this);
}
