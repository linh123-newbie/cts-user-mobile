// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'result.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Result _$ResultFromJson(Map<String, dynamic> json) => Result(
  totalScore: (json['totalScore'] as num?)?.toInt() ?? 0,
  level: json['level'] as String? ?? '',
  physicalResults:
      (json['physicalResults'] as List<dynamic>?)
          ?.map((e) => PhalenResult.fromJson(e as Map<String, dynamic>))
          .toList() ??
      [],
);

Map<String, dynamic> _$ResultToJson(Result instance) => <String, dynamic>{
  'totalScore': instance.totalScore,
  'level': instance.level,
  'physicalResults': instance.physicalResults,
};
