// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'phalen_result.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PhalenResult _$PhalenResultFromJson(Map<String, dynamic> json) => PhalenResult(
  physicalTestId: (json['physicalTestId'] as num?)?.toInt() ?? 0,
  name: json['name'] as String? ?? '',
  result: json['result'] as String? ?? '',
  message: json['message'] as String? ?? '',
);

Map<String, dynamic> _$PhalenResultToJson(PhalenResult instance) =>
    <String, dynamic>{
      'physicalTestId': instance.physicalTestId,
      'name': instance.name,
      'result': instance.result,
      'message': instance.message,
    };
