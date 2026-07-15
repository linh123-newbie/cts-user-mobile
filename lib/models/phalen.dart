import 'package:json_annotation/json_annotation.dart';

part 'phalen.g.dart'; 

@JsonSerializable()
class Phalen {
  @JsonKey(name: 'id', defaultValue: 0)
  final int id;

  @JsonKey(name: 'name', defaultValue: '')
  final String name;

  @JsonKey(name: 'imageUrl', defaultValue: '')
  final String imageUrl;

  @JsonKey(name: 'duration', defaultValue: 0)
  final int duration;

  @JsonKey(name: 'description', defaultValue: [])
  final List<String> description;

  Phalen({
    required this.id,
    required this.name,
    required this.imageUrl,
    required this.duration,
   required this.description
  });

  factory Phalen.fromJson(Map<String, dynamic> json) =>
      _$PhalenFromJson(json);

  Map<String, dynamic> toJson() => _$PhalenToJson(this);
}