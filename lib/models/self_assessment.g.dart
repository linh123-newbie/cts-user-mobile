// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'self_assessment.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SelfAssessment _$SelfAssessmentFromJson(Map<String, dynamic> json) =>
    SelfAssessment(
      symptomAreas:
          (json['symptomAreas'] as List<dynamic>?)
              ?.map((e) => SymptomArea.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      bctqAnswerIds:
          (json['bctqAnswerIds'] as List<dynamic>?)
              ?.map((e) => (e as num).toInt())
              .toList() ??
          [],
      physicalDetails:
          (json['physicalDetails'] as List<dynamic>?)
              ?.map((e) => PhysicalTest.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
    );

Map<String, dynamic> _$SelfAssessmentToJson(SelfAssessment instance) =>
    <String, dynamic>{
      'symptomAreas': instance.symptomAreas,
      'bctqAnswerIds': instance.bctqAnswerIds,
      'physicalDetails': instance.physicalDetails,
    };
