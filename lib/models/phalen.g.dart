// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'phalen.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Phalen _$PhalenFromJson(Map<String, dynamic> json) => Phalen(
  id: (json['id'] as num?)?.toInt() ?? 0,
  name: json['name'] as String? ?? '',
  imageUrl: json['imageUrl'] as String? ?? '',
  duration: (json['duration'] as num?)?.toInt() ?? 0,
  description:
      (json['description'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList() ??
      [],
);

Map<String, dynamic> _$PhalenToJson(Phalen instance) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'imageUrl': instance.imageUrl,
  'duration': instance.duration,
  'description': instance.description,
};
