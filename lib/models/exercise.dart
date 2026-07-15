
import 'package:json_annotation/json_annotation.dart';

part 'exercise.g.dart'; 

@JsonSerializable()
class Exercise {
  @JsonKey(name: 'id', defaultValue: 0)
  final int id;

  @JsonKey(name: 'name', defaultValue: '')
  final String name;

  @JsonKey(name: 'description', defaultValue: '')
  final String description;

  @JsonKey(name: 'link', defaultValue: '')
  final String link;

  @JsonKey(name: 'startSeconds', defaultValue: 0)
  final int startSeconds;

  @JsonKey(name: 'endSeconds', defaultValue: 0)
  final int endSeconds;

  @JsonKey(name: 'frequency', defaultValue: 0)
  final int frequency;

  @JsonKey(name: 'level', defaultValue: '')
  final String level;
  
  Exercise({
    required this.id,
    required this.name,
    required this.description,
    required this.link,
    required this.startSeconds,
    required this.endSeconds,
    required this.frequency,
    required this.level,
  });

  factory Exercise.fromJson(Map<String, dynamic> json) =>
      _$ExerciseFromJson(json);

  Map<String, dynamic> toJson() => _$ExerciseToJson(this);
}