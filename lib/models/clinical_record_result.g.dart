// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'clinical_record_result.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ClinicalRecordResult _$ClinicalRecordResultFromJson(
  Map<String, dynamic> json,
) => ClinicalRecordResult(
  count: (json['count'] as num?)?.toInt() ?? 0,
  latestTime: json['latestTime'] as String? ?? '',
  doctorName: json['doctorName'] as String? ?? '',
  handResults:
      (json['handResults'] as List<dynamic>?)
          ?.map((e) => HandResult.fromJson(e as Map<String, dynamic>))
          .toList() ??
      [],
);

Map<String, dynamic> _$ClinicalRecordResultToJson(
  ClinicalRecordResult instance,
) => <String, dynamic>{
  'count': instance.count,
  'latestTime': instance.latestTime,
  'doctorName': instance.doctorName,
  'handResults': instance.handResults,
};
