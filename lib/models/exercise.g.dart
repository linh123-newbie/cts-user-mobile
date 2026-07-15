// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'exercise.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Exercise _$ExerciseFromJson(Map<String, dynamic> json) => Exercise(
  id: (json['id'] as num?)?.toInt() ?? 0,
  name: json['name'] as String? ?? '',
  description: json['description'] as String? ?? '',
  link: json['link'] as String? ?? '',
  startSeconds: (json['startSeconds'] as num?)?.toInt() ?? 0,
  endSeconds: (json['endSeconds'] as num?)?.toInt() ?? 0,
  frequency: (json['frequency'] as num?)?.toInt() ?? 0,
  level: json['level'] as String? ?? '',
);

Map<String, dynamic> _$ExerciseToJson(Exercise instance) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'description': instance.description,
  'link': instance.link,
  'startSeconds': instance.startSeconds,
  'endSeconds': instance.endSeconds,
  'frequency': instance.frequency,
  'level': instance.level,
};
