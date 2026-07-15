
import 'package:json_annotation/json_annotation.dart';

part 'physical_test.g.dart'; 

@JsonSerializable()
class PhysicalTest {

  @JsonKey(name: 'physicalTestId', defaultValue: 0)
  final int physicalTestId;

  @JsonKey(name: 'name', defaultValue: '')
  final String? name;

  @JsonKey(name: 'isPositive', defaultValue: true)
  final bool isPositive;

  PhysicalTest({
    required this.physicalTestId,
    required this.isPositive,
    this.name
   
  });

  factory PhysicalTest.fromJson(Map<String, dynamic> json) =>
      _$PhysicalTestFromJson(json);

  Map<String, dynamic> toJson() => _$PhysicalTestToJson(this);
}