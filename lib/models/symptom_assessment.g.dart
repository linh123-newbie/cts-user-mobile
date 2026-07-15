// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'symptom_assessment.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SymptomAssessment _$SymptomAssessmentFromJson(Map<String, dynamic> json) =>
    SymptomAssessment(
      score: (json['score'] as num?)?.toInt() ?? 0,
      totalScore: (json['totalScore'] as num?)?.toInt() ?? 0,
      answers:
          (json['answers'] as List<dynamic>?)
              ?.map((e) => Answer.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
    );

Map<String, dynamic> _$SymptomAssessmentToJson(SymptomAssessment instance) =>
    <String, dynamic>{
      'score': instance.score,
      'totalScore': instance.totalScore,
      'answers': instance.answers,
    };
