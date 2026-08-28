
import 'package:cts_frontend_user/models/phalen_result.dart';
import 'package:json_annotation/json_annotation.dart';

part 'result.g.dart'; 

@JsonSerializable()
class Result {
  @JsonKey(name: 'totalScore', defaultValue: 0)
  final int totalScore;

  @JsonKey(name: 'level', defaultValue: '')
  final String level;

  @JsonKey(name: 'physicalResults', defaultValue: [])
  final List<PhalenResult> physicalResults;

  Result({
    required this.totalScore,
    required this.level,
    required this.physicalResults});

  factory Result.fromJson(Map<String, dynamic> json) =>
      _$ResultFromJson(json);

  Map<String, dynamic> toJson() => _$ResultToJson(this);
}