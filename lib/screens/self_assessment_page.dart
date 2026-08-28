import 'package:cts_frontend_user/models/phalen_result.dart';
import 'package:cts_frontend_user/riverpod/result_assessment_riverpod.dart';
import 'package:cts_frontend_user/screens/main_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class SelfAssessmentPage extends ConsumerStatefulWidget {
  final int selfAssessmentId;
  const SelfAssessmentPage({super.key, required this.selfAssessmentId});

  @override
  ConsumerState<SelfAssessmentPage> createState() => _SelfAssessmentPageState();
}

class _SelfAssessmentPageState extends ConsumerState<SelfAssessmentPage> {
  @override
  Widget build(BuildContext context) {
    final resultAsync = ref.watch(fetchFinalResult(widget.selfAssessmentId));

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new),
          onPressed: () {
            Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(
                builder: (_) => const MainPage(initialIndex: 0),
              ),
              (route) => false,
            );
          },
        ),
        title: const Text(
          "Kết quả đánh giá",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: resultAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),

        error: (error, stackTrace) => Center(child: Text("Lỗi: $error")),

        data: (result) {
          return SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                children: [
                  header(result.totalScore),
                  const SizedBox(height: 10),

                  riskScale(result.totalScore),
                  const SizedBox(height: 10),

                  riskAdviceCard(result.level),
                  const SizedBox(height: 10),

                  physicalTestResults(result.physicalResults),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget physicalTestResults(List<PhalenResult> physicalResults) {
    if (physicalResults.isEmpty) {
      return const SizedBox.shrink();
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Kết quả nghiệm pháp",
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
          ),

          const SizedBox(height: 10),

          ...physicalResults.map(
            (item) => physicalTestItem(
              name: item.name,
              result: item.result,
              message: item.message,
            ),
          ),
        ],
      ),
    );
  }

  Widget physicalTestItem({
    required String name,
    required String result,
    required String message,
  }) {
    final bool isPositive = result.toLowerCase().contains("dương");

    // Dương tính = có dấu hiệu bất thường
    final Color mainColor = isPositive
        ? const Color(0xFFE53935)
        : const Color(0xFF22B45B);

    final Color backgroundColor = isPositive
        ? const Color(0xFFFFEEEE)
        : const Color(0xFFEFFAF1);

    final IconData icon = isPositive
        ? Icons.warning_amber_rounded
        : Icons.check_circle;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: mainColor.withOpacity(0.35)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: mainColor, size: 24),

          const SizedBox(width: 10),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "${name}: ${result}",
                  style: TextStyle(
                    color: mainColor,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),

                const SizedBox(height: 6),

                Text(
                  message,
                  style: TextStyle(
                    color: mainColor,
                    fontSize: 12.5,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget header(int totalScore) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: const Color(0xFFDDF1F3),
        borderRadius: BorderRadius.circular(12),
      ),
      padding: EdgeInsets.all(12),
      child: Column(
        children: [
          Text(
            totalScore.toString(),
            textAlign: TextAlign.center,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: Colors.blue.shade600,
              fontSize: 24,
            ),
          ),
          Text(
            "Tổng điểm nguy cơ",
            style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey),
          ),
        ],
      ),
    );
  }

  Widget riskScale(int totalScore) {
    const double maxScore = 95;
    final int score = totalScore.clamp(0, maxScore.toInt());

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        children: [
          const Text(
            "Mức độ nguy cơ",
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
          ),

          const SizedBox(height: 12),

          LayoutBuilder(
            builder: (context, constraints) {
              final double width = constraints.maxWidth;
              const double markerWidth = 34;

              double leftByScore(double value, double itemWidth) {
                return ((width * value / maxScore) - itemWidth / 2)
                    .clamp(0.0, width - itemWidth)
                    .toDouble();
              }

              final markerLeft = leftByScore(score.toDouble(), markerWidth);

              return SizedBox(
                height: 78,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    // Các mốc điểm
                    Positioned(
                      top: 7,
                      left: leftByScore(0, 28),
                      width: 28,
                      child: const Text(
                        "0",
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 10, color: Colors.grey),
                      ),
                    ),

                    Positioned(
                      top: 7,
                      left: leftByScore(19, 30),
                      width: 30,
                      child: const Text(
                        "19",
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 10, color: Colors.grey),
                      ),
                    ),

                    Positioned(
                      top: 7,
                      left: leftByScore(38, 30),
                      width: 30,
                      child: const Text(
                        "38",
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 10, color: Colors.grey),
                      ),
                    ),

                    Positioned(
                      top: 7,
                      left: leftByScore(57, 30),
                      width: 30,
                      child: const Text(
                        "57",
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 10, color: Colors.grey),
                      ),
                    ),

                    Positioned(
                      top: 7,
                      left: leftByScore(76, 30),
                      width: 30,
                      child: const Text(
                        "76",
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 10, color: Colors.grey),
                      ),
                    ),

                    Positioned(
                      top: 7,
                      left: leftByScore(95, 30),
                      width: 30,
                      child: const Text(
                        "95",
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 10, color: Colors.grey),
                      ),
                    ),

                    // Thanh mức độ
                    Positioned(
                      top: 28,
                      left: 0,
                      right: 0,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(99),
                        child: Container(
                          height: 9,
                          decoration: const BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                Color(0xFF65D76E),
                                Color(0xFF65D76E),

                                Color(0xFFFFD447),
                                Color(0xFFFFD447),

                                Color(0xFFFF9A3D),
                                Color(0xFFFF9A3D),

                                Color(0xFFFF5A5A),
                                Color(0xFFFF5A5A),

                                Color(0xFFB71C1C),
                                Color(0xFFB71C1C),
                              ],
                              stops: [
                                0.0,
                                0.2,
                                0.2,
                                0.4,
                                0.4,
                                0.6,
                                0.6,
                                0.8,
                                0.8,
                                1.0,
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),

                    // Điểm hiện tại
                    Positioned(
                      top: 3,
                      left: markerLeft,
                      width: markerWidth,
                      child: Column(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 7,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.blue.shade600,
                              borderRadius: BorderRadius.circular(5),
                            ),
                            child: Text(
                              "$score",
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),

                          const SizedBox(height: 2),

                          Container(
                            width: 14,
                            height: 14,
                            decoration: BoxDecoration(
                              color: Colors.blue.shade600,
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white, width: 3),
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Tên mức độ
                    Positioned(
                      top: 42,
                      left: leftByScore(9.5, 68),
                      width: 68,
                      child: const Text(
                        "Bình thường",
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 9.5, color: Colors.grey),
                      ),
                    ),

                    Positioned(
                      top: 42,
                      left: leftByScore(28.5, 45),
                      width: 45,
                      child: const Text(
                        "Nhẹ",
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 9.5, color: Colors.grey),
                      ),
                    ),

                    Positioned(
                      top: 42,
                      left: leftByScore(47.5, 72),
                      width: 72,
                      child: const Text(
                        "Trung bình",
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 9.5, color: Colors.grey),
                      ),
                    ),

                    Positioned(
                      top: 42,
                      left: leftByScore(66.5, 45),
                      width: 45,
                      child: const Text(
                        "Nặng",
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 9.5, color: Colors.grey),
                      ),
                    ),

                    Positioned(
                      top: 42,
                      left: leftByScore(85.5, 60),
                      width: 60,
                      child: const Text(
                        "Rất nặng",
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 9.5, color: Colors.grey),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget riskAdviceCard(String level) {
    late final Color mainColor;
    late final Color backgroundColor;
    late final Color borderColor;
    late final String title;
    late final String message;

    if (level == "Bình thường") {
      mainColor = const Color(0xFF2EAD4A);
      backgroundColor = const Color(0xFFEFFAF1);
      borderColor = const Color(0xFF8BE39B);
      title = "Nguy cơ bình thường";
      message =
          "Kết quả hiện tại ở mức bình thường. Tiếp tục duy trì thói quen sinh hoạt và theo dõi sức khỏe định kỳ.";
    } else if (level == "Nhẹ") {
      mainColor = const Color(0xFFC99700);
      backgroundColor = const Color(0xFFFFFAE8);
      borderColor = const Color(0xFFFFE680);
      title = "Nguy cơ nhẹ";
      message =
          "Bạn có nguy cơ nhẹ. Nên chú ý tư thế, nghỉ ngơi hợp lý và theo dõi thêm các triệu chứng.";
    } else if (level == "Trung bình") {
      mainColor = const Color(0xFFB36B00);
      backgroundColor = const Color(0xFFFFF8E6);
      borderColor = const Color(0xFFFFD76A);
      title = "Nguy cơ trung bình";
      message =
          "Bạn có nguy cơ trung bình. Nên theo dõi chặt chẽ và tham khảo ý kiến bác sĩ chuyên khoa.";
    } else if (level == "Nặng") {
      mainColor = const Color(0xFFE53935);
      backgroundColor = const Color(0xFFFFEEEE);
      borderColor = const Color(0xFFFF9A9A);
      title = "Nguy cơ nặng";
      message =
          "Bạn có nguy cơ nặng. Nên sắp xếp thăm khám bác sĩ chuyên khoa sớm.";
    } else {
      mainColor = const Color(0xFFB71C1C);
      backgroundColor = const Color(0xFFFFE5E5);
      borderColor = const Color(0xFFEF9A9A);
      title = "Nguy cơ rất nặng";
      message =
          "Kết quả ở mức nguy cơ rất nặng. Bạn nên thăm khám bác sĩ chuyên khoa sớm.";
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor, width: 1),
      ),
      child: Column(
        children: [
          Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: mainColor,
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            message,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: mainColor,
              fontSize: 13,
              fontWeight: FontWeight.w500,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}
