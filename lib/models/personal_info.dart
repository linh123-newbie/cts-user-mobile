import 'package:json_annotation/json_annotation.dart';

part 'personal_info.g.dart'; 

@JsonSerializable()
class PersonalInfo {

  @JsonKey(name: 'id', defaultValue: 0)
  final int id;

  @JsonKey(name: 'name', defaultValue: '')
  final String name;

  @JsonKey(name: 'dateBirth', defaultValue: '')
  final String? dateBirth;

  @JsonKey(name: 'gender', defaultValue: 0)
  final int? gender;

  @JsonKey(name: 'phone', defaultValue: '')
  final String? phone;

  @JsonKey(name: 'address', defaultValue: '')
  final String? address;

  @JsonKey(name: 'weight', defaultValue: 0)
  final int? weight;

  PersonalInfo({
    required this.id,
    this.dateBirth,
    required this.name,
    this.gender,
    this.phone,
    this.weight,
    this.address
  });

  factory PersonalInfo.fromJson(Map<String, dynamic> json) =>
      _$PersonalInfoFromJson(json);

  Map<String, dynamic> toJson() => _$PersonalInfoToJson(this);
}