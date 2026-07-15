
import 'package:json_annotation/json_annotation.dart';

part 'symptom_area.g.dart'; 

@JsonSerializable()
class SymptomArea {
  // @JsonKey(name: 'id', defaultValue: 0)
  // final int id;

  @JsonKey(name: 'hand', defaultValue: 0)
  final int hand;

  @JsonKey(name: 'painfulPlace', defaultValue: '')
  final String painfulPlace;

  @JsonKey(name: 'symptom', defaultValue: '')
  final String symptom;

  SymptomArea({
    required this.hand,
    required this.painfulPlace,
    required this.symptom,
   
  });

  factory SymptomArea.fromJson(Map<String, dynamic> json) =>
      _$SymptomAreaFromJson(json);

  Map<String, dynamic> toJson() => _$SymptomAreaToJson(this);
}