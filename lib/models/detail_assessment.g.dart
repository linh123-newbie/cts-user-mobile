// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'detail_assessment.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

DetailAssessment _$DetailAssessmentFromJson(Map<String, dynamic> json) =>
    DetailAssessment(
      symptom: SymptomAssessment.fromJson(
        json['symptom'] as Map<String, dynamic>,
      ),
      function: SymptomAssessment.fromJson(
        json['function'] as Map<String, dynamic>,
      ),
      answers:
          (json['physicalResults'] as List<dynamic>?)
              ?.map((e) => PhysicalTest.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
    );

Map<String, dynamic> _$DetailAssessmentToJson(DetailAssessment instance) =>
    <String, dynamic>{
      'symptom': instance.symptom,
      'function': instance.function,
      'physicalResults': instance.answers,
    };
