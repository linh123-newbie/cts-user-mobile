
import 'package:json_annotation/json_annotation.dart';

part 'phalen_result.g.dart'; 

@JsonSerializable()
class PhalenResult {
  @JsonKey(name: 'physicalTestId', defaultValue: 0)
  final int physicalTestId;

  @JsonKey(name: 'name', defaultValue: '')
  final String name;

  @JsonKey(name: 'result', defaultValue: '')
  final String result;

  @JsonKey(name: 'message', defaultValue: '')
  final String message;

  
  PhalenResult({
    required this.physicalTestId,
    required this.name,
    required this.result,
    required this.message});

  factory PhalenResult.fromJson(Map<String, dynamic> json) =>
      _$PhalenResultFromJson(json);

  Map<String, dynamic> toJson() => _$PhalenResultToJson(this);
}