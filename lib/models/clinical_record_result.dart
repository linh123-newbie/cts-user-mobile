
import 'package:cts_frontend_user/models/hand_result.dart';
import 'package:json_annotation/json_annotation.dart';

part 'clinical_record_result.g.dart'; 

@JsonSerializable()
class ClinicalRecordResult {
  @JsonKey(name: 'count', defaultValue: 0)
  final int count;

  @JsonKey(name: 'latestTime', defaultValue: '')
  final String latestTime;

  @JsonKey(name: 'doctorName', defaultValue: '')
  final String doctorName;

  @JsonKey(name: 'handResults', defaultValue: [])
  final List<HandResult> handResults;
  
  ClinicalRecordResult({
    required this.count,
    required this.latestTime,
    required this.doctorName,
    required this.handResults,
  });

  factory ClinicalRecordResult.fromJson(Map<String, dynamic> json) =>
      _$ClinicalRecordResultFromJson(json);

  Map<String, dynamic> toJson() => _$ClinicalRecordResultToJson(this);
}