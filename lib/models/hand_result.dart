
import 'package:json_annotation/json_annotation.dart';

part 'hand_result.g.dart'; 

@JsonSerializable()
class HandResult {
  
  @JsonKey(name: 'hand', defaultValue: '')
  final String hand;

  @JsonKey(name: 'result', defaultValue: '')
  final String result;
  
  HandResult({
    required this.hand,
    required this.result,
  });

  factory HandResult.fromJson(Map<String, dynamic> json) =>
      _$HandResultFromJson(json);

  Map<String, dynamic> toJson() => _$HandResultToJson(this);
}