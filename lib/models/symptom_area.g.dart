// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'symptom_area.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SymptomArea _$SymptomAreaFromJson(Map<String, dynamic> json) => SymptomArea(
  hand: (json['hand'] as num?)?.toInt() ?? 0,
  painfulPlace: json['painfulPlace'] as String? ?? '',
  symptom: json['symptom'] as String? ?? '',
);

Map<String, dynamic> _$SymptomAreaToJson(SymptomArea instance) =>
    <String, dynamic>{
      'hand': instance.hand,
      'painfulPlace': instance.painfulPlace,
      'symptom': instance.symptom,
    };
