// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'answer.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Answer _$AnswerFromJson(Map<String, dynamic> json) => Answer(
  id: (json['id'] as num?)?.toInt() ?? 0,
  question: json['question'] as String? ?? '',
  answerContent: json['answerContent'] as String? ?? '',
  rate: (json['rate'] as num?)?.toInt() ?? 0,
);

Map<String, dynamic> _$AnswerToJson(Answer instance) => <String, dynamic>{
  'id': instance.id,
  'answerContent': instance.answerContent,
  'question': instance.question,
  'rate': instance.rate,
};
