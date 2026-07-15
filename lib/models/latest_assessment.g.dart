// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'latest_assessment.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

LatestAssessment _$LatestAssessmentFromJson(Map<String, dynamic> json) =>
    LatestAssessment(
      id: (json['id'] as num?)?.toInt() ?? 0,
      time: json['time'] as String? ?? '',
      level: json['level'] as String? ?? '',
      score: (json['score'] as num?)?.toInt() ?? 0,
      symptomScore: (json['symptomScore'] as num?)?.toInt() ?? 0,
      functionScore: (json['functionScore'] as num?)?.toInt() ?? 0,
      physicalResults:
          (json['physicalResults'] as List<dynamic>?)
              ?.map((e) => PhysicalTest.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
    );

Map<String, dynamic> _$LatestAssessmentToJson(LatestAssessment instance) =>
    <String, dynamic>{
      'id': instance.id,
      'time': instance.time,
      'level': instance.level,
      'score': instance.score,
      'symptomScore': instance.symptomScore,
      'functionScore': instance.functionScore,
      'physicalResults': instance.physicalResults,
    };
