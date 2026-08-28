// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'personal_info.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PersonalInfo _$PersonalInfoFromJson(Map<String, dynamic> json) => PersonalInfo(
  id: (json['id'] as num?)?.toInt() ?? 0,
  dateBirth: json['dateBirth'] as String? ?? '',
  name: json['name'] as String? ?? '',
  gender: (json['gender'] as num?)?.toInt() ?? 0,
  phone: json['phone'] as String? ?? '',
  weight: (json['weight'] as num?)?.toInt() ?? 0,
  address: json['address'] as String? ?? '',
);

Map<String, dynamic> _$PersonalInfoToJson(PersonalInfo instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'dateBirth': instance.dateBirth,
      'gender': instance.gender,
      'phone': instance.phone,
      'address': instance.address,
      'weight': instance.weight,
    };
