import 'package:cts_frontend_user/models/symptom_area.dart';
import 'package:cts_frontend_user/riverpod/self_assessment_riverpod.dart';
import 'package:cts_frontend_user/screens/symptom_right_self_assessment_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:convert';

class SymptomLeftSelfAssessment extends ConsumerStatefulWidget {
  const SymptomLeftSelfAssessment({super.key});

  @override
  ConsumerState<SymptomLeftSelfAssessment> createState() =>
      _SymptomLeftSelfAssessmentState();
}

class _SymptomLeftSelfAssessmentState
    extends ConsumerState<SymptomLeftSelfAssessment> {
  int? selectedPointIndex;
  int? selectedLevel;

  final List<Map<int, String>> levels = [
    {1: "Nhẹ"},
    {2: "Trung bình"},
    {3: "Nặng"},
  ];

  final List<String> leftPainfulPlaces = [
    "Ngón trỏ",
    "Ngón giữa",
    "Ngón áp út",
    "Ngón út",
    "Ngón cái",
    "Lòng bàn tay trên",
    "Lòng bàn tay - vị trí 1",
    "Lòng bàn tay - vị trí 2",
    "Lòng bàn tay dưới",
    "Cổ tay",
  ];

  String getLevelText(int level) {
    switch (level) {
      case 1:
        return "Nhẹ";
      case 2:
        return "Trung bình";
      case 3:
        return "Nặng";
      default:
        return "";
    }
  }

  List<SymptomArea> buildLeftSymptomAreas() {
    return confirmedLevels.entries.map((entry) {
      final pointIndex = entry.key;
      final level = entry.value;

      return SymptomArea(
        hand: 0,
        painfulPlace: leftPainfulPlaces[pointIndex],
        symptom: getLevelText(level),
      );
    }).toList();
  }

  final List<Offset> leftPoints = [
    Offset(0.39, 0.16), // ngón trỏ
    Offset(0.52, 0.13), // ngón giữa
    Offset(0.63, 0.21), // ngón áp út
    Offset(0.72, 0.28), // ngón út
    Offset(0.28, 0.39), // ngón cái
    Offset(0.55, 0.4), // lòng bàn tay trên
    Offset(0.42, 0.5),
    Offset(0.58, 0.5),
    Offset(0.51, 0.63),
    Offset(0.50, 0.76),
  ];

  final Set<int> confirmedPointIndexes = {};
  final Map<int, int> confirmedLevels = {};

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F8FC),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF6F8FC),
        title: Text(
          "Đánh giá triệu chứng",
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        centerTitle: true,
        leading: Padding(
          padding: const EdgeInsets.only(left: 12),
          child: GestureDetector(
            onTap: () {
              Navigator.pop(context);
            },
            child: Container(
              width: 26,
              height: 26,
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.08),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Icon(Icons.arrow_back),
            ),
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Container(
              decoration: BoxDecoration(
                color: const Color(0xFFDDF1F3),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: Text(
                  "Tay 1/2",
                  style: TextStyle(
                    color: const Color(0xFF068A97),
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              children: [
                header(),
                handPointPicker(leftPoints, selectedPointIndex),
                painLevel(),
                SizedBox(height: 10),
                nextToRightHand(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget nextToRightHand() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF068A97),
        borderRadius: BorderRadius.circular(12),
      ),
      child: InkWell(
        onTap: () {
          final leftAreas = buildLeftSymptomAreas();
          ref.read(selfAssessmentProvider.notifier).saveSymptomAreasByHand(hand: 0, areas: leftAreas);
          final draft = ref.read(selfAssessmentProvider);
          debugPrint(jsonEncode(draft.toJson()));

          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const SymptomRightSelfAssessment(),
            ),
          );

          print("Chuyển sang tay phải");
        },
        child: Text(
          "Tiếp tục",
          textAlign: TextAlign.center,
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
      ),
    );
  }

  Widget painLevel() {
    final isConfirmedPoint = confirmedPointIndexes.contains(selectedPointIndex);
    final canConfirm =
        selectedPointIndex != null && selectedLevel != null ||
        confirmedPointIndexes.contains(confirmedPointIndexes);
    final canCancel = isConfirmedPoint;
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Chọn mức độ đau",
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),

              if (canCancel)
                InkWell(
                  onTap: () {
                    setState(() {
                      confirmedPointIndexes.remove(selectedPointIndex);
                      confirmedLevels.remove(selectedPointIndex);

                      selectedLevel = null;
                      selectedPointIndex = null;
                    });

                    print("Đã huỷ vị trí");
                    print("Danh sách còn lại: $confirmedPointIndexes");
                    print("Mức đau còn lại: $confirmedLevels");
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.red.shade400,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Text(
                      "Huỷ",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                )
              else
                InkWell(
                  onTap: canConfirm
                      ? () {
                          setState(() {
                            confirmedPointIndexes.add(selectedPointIndex!);
                            confirmedLevels[selectedPointIndex!] =
                                selectedLevel!;

                            selectedPointIndex = null;
                            selectedLevel = null;
                          });

                          print("xác nhận");
                          print(
                            "Danh sách điểm đã xác nhận: $confirmedPointIndexes",
                          );
                          print("Mức đau đã lưu: $confirmedLevels");
                        }
                      : null,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: canConfirm
                          ? const Color(0xFF068A97)
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      "Xác nhận",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: canConfirm ? Colors.white : Colors.transparent,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          SizedBox(height: 8),
          Row(
            children: levels.map((item) {
              final entry = item.entries.first;
              final levelValue = entry.key;
              final levelText = entry.value;
              final isSelected =
                  selectedLevel == levelValue && selectedPointIndex != null;

              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 2),
                  child: GestureDetector(
                    onTap: () {
                      setState(() {
                        selectedLevel = levelValue;
                      });
                      print("Chọn mức: $levelValue - $levelText");
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        vertical: 8,
                        horizontal: 3,
                      ),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: isSelected
                            ? Colors.orange.shade100
                            : Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isSelected
                              ? Colors.orange.shade100
                              : const Color(0xFFE5EAF2),
                          width: 1,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.06),
                            blurRadius: 8,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: Text(
                        levelText,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget pointCircle({required bool isSelected, required bool isConfirmed}) {
    Color circleColor;
    if (isSelected) {
      circleColor = const Color(0xFFFF7A00); // cam khi đang chọn
    } else if (isConfirmed) {
      circleColor = Colors.grey.shade500; // xám khi đã xác nhận
    } else {
      circleColor = const Color(0xFF9ECBE3); // xanh mặc định
    }
    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      width: isSelected ? 25 : 22,
      height: isSelected ? 25 : 22,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: circleColor,
        border: Border.all(color: Colors.white, width: 3),
        boxShadow: isSelected
            ? [
                BoxShadow(
                  color: const Color(0xFFFF7A00).withOpacity(0.65),
                  blurRadius: 16,
                  spreadRadius: 4,
                ),
              ]
            : [
                BoxShadow(
                  color: Colors.black.withOpacity(0.12),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
      ),
    );
  }

  Widget handPointPicker(List<Offset> points, int? selectedPointIndex) {
    return AspectRatio(
      aspectRatio: 400 / 530,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;
          final height = constraints.maxHeight;
          return Stack(
            children: [
              Positioned.fill(
                child: Image.asset(
                  "assets/images/left_hand.png",
                  fit: BoxFit.contain,
                ),
              ),
              for (int i = 0; i < points.length; i++)
                Positioned(
                  left: points[i].dx * width - 13,
                  top: points[i].dy * height - 13,
                  child: GestureDetector(
                    onTap: () {
                      setState(() {
                        if (this.selectedPointIndex != i) {
                          selectedLevel = null; // reset mức độ đau khi đổi chấm
                        }

                        this.selectedPointIndex = i;
                      });

                      print("Đã chọn điểm số: $i");
                      print("Tọa độ điểm: ${points[i]}");
                    },
                    child: pointCircle(
                      isSelected: selectedPointIndex == i,
                      isConfirmed: confirmedPointIndexes.contains(i),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  Widget header() {
    return Row(
      children: [
        Container(
          padding: EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: const Color(0xFFDDF1F3),
            shape: BoxShape.circle,
          ),
          child: Image.asset(
            'assets/images/hand_symptom_self_assessment_page.png',
          ),
        ),
        SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Tay trái",
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              SizedBox(height: 2),
              Text(
                "Chạm vào các vị trí đang tê, đau hoặc châm chích. Sau đó chọn mức độ đau",
                style: TextStyle(fontSize: 13),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
