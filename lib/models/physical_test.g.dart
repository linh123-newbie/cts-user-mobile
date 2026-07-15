// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'physical_test.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PhysicalTest _$PhysicalTestFromJson(Map<String, dynamic> json) => PhysicalTest(
  physicalTestId: (json['physicalTestId'] as num?)?.toInt() ?? 0,
  isPositive: json['isPositive'] as bool? ?? true,
  name: json['name'] as String? ?? '',
);

Map<String, dynamic> _$PhysicalTestToJson(PhysicalTest instance) =>
    <String, dynamic>{
      'physicalTestId': instance.physicalTestId,
      'name': instance.name,
      'isPositive': instance.isPositive,
    };
