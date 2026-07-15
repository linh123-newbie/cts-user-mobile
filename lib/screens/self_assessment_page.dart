import 'package:cts_frontend_user/screens/main_page.dart';
import 'package:flutter/material.dart';

class SelfAssessmentPage extends StatefulWidget {
  final int totalScore;
  final String level;
  final List<Map<String, dynamic>> physicalResults;
  const SelfAssessmentPage({
    super.key,
    required this.totalScore,
    required this.level,
    required this.physicalResults,
  });

  @override
  State<SelfAssessmentPage> createState() => _SelfAssessmentPageState();
}

class _SelfAssessmentPageState extends State<SelfAssessmentPage> {
  String getAdviceByTestName(String name) {
    final lowerName = name.toLowerCase();

    if (lowerName.contains("phalen")) {
      return "Kết quả $name chưa ổn. Bạn nên hạn chế gập cổ tay lâu, nghỉ tay thường xuyên và theo dõi cảm giác tê hoặc châm chích.";
    }

    if (lowerName.contains("tinel")) {
      return "Kết quả $name chưa ổn. Nên tránh tì đè mạnh vùng cổ tay, giữ cổ tay ở tư thế trung tính và theo dõi triệu chứng lan xuống các ngón tay.";
    }

    if (lowerName.contains("durkan")) {
      return "Kết quả $name chưa ổn. Bạn nên giảm các hoạt động gây áp lực lên cổ tay, nghỉ ngơi hợp lý và cân nhắc tham khảo bác sĩ nếu triệu chứng kéo dài.";
    }

    return "Kết quả $name chưa ổn. Bạn nên theo dõi triệu chứng, nghỉ ngơi hợp lý và tham khảo ý kiến bác sĩ nếu tình trạng không cải thiện.";
  }

  String getRiskLevel(int totalScore) {
    if (totalScore <= 34) {
      return "Bình thường";
    } else if (totalScore <= 54) {
      return "Nhẹ";
    } else if (totalScore <= 74) {
      return "Trung bình";
    } else {
      return "Nặng";
    }
  }

  @override
  Widget build(BuildContext context) {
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
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            children: [
              header(),
              SizedBox(height: 10),
              riskScale(),
              SizedBox(height: 10),
              riskAdviceCard(),
              SizedBox(height: 10),
              physicalTestResults(),
            ],
          ),
        ),
      ),
    );
  }

  Widget physicalTestResults() {
    if (widget.physicalResults.isEmpty) {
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

          ...widget.physicalResults.map((item) {
            final String name = item["name"]?.toString() ?? "Nghiệm pháp";
            final bool isPositive = item["isPositive"] == true;

            return physicalTestItem(name: name, isPositive: isPositive);
          }),
        ],
      ),
    );
  }

  Widget physicalTestItem({required String name, required bool isPositive}) {
    final Color mainColor = isPositive
        ? const Color(0xFF2EAD4A)
        : const Color(0xFFE68A00);

    final Color backgroundColor = isPositive
        ? const Color(0xFFEFFAF1)
        : const Color(0xFFFFF6E8);

    final IconData icon = isPositive
        ? Icons.check_circle
        : Icons.warning_amber_rounded;

    final String message = isPositive
        ? "Kết quả $name hiện tại ổn. Tiếp tục theo dõi và duy trì thói quen sinh hoạt tốt."
        : getAdviceByTestName(name);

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
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        name,
                        style: TextStyle(
                          color: mainColor,
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 6),

                Text(
                  message,
                  style: TextStyle(
                    color: mainColor,
                    fontSize: 12.5,
                    height: 1.35,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget header() {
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
            widget.totalScore.toString(),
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

  Widget riskScale() {
    const double maxScore = 100;
    final int score = widget.totalScore.clamp(0, maxScore.toInt());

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
        crossAxisAlignment: CrossAxisAlignment.center,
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

              final double markerLeft = leftByScore(
                score.toDouble(),
                markerWidth,
              );

              return SizedBox(
                height: 72,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Positioned(
                      top: 7,
                      left: leftByScore(0, 28),
                      width: 28,
                      child: const Text(
                        "0",
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 11, color: Colors.grey),
                      ),
                    ),
                    Positioned(
                      top: 7,
                      left: leftByScore(35, 35),
                      width: 35,
                      child: const Text(
                        "35",
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 11, color: Colors.grey),
                      ),
                    ),
                    Positioned(
                      top: 7,
                      left: leftByScore(55, 35),
                      width: 35,
                      child: const Text(
                        "55",
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 11, color: Colors.grey),
                      ),
                    ),
                    Positioned(
                      top: 7,
                      left: leftByScore(75, 35),
                      width: 35,
                      child: const Text(
                        "75",
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 11, color: Colors.grey),
                      ),
                    ),
                    Positioned(
                      top: 7,
                      left: leftByScore(100, 35),
                      width: 35,
                      child: const Text(
                        "100",
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 11, color: Colors.grey),
                      ),
                    ),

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
                                Color(0xFFFFD447),
                                Color(0xFFFF9A3D),
                                Color(0xFFFF5A5A),
                              ],
                              stops: [0.35, 0.55, 0.75, 1],
                            ),
                          ),
                        ),
                      ),
                    ),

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

                    Positioned(
                      top: 40,
                      left: leftByScore(17, 80),
                      width: 80,
                      child: const Text(
                        "Bình thường",
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 11, color: Colors.grey),
                      ),
                    ),
                    Positioned(
                      top: 40,
                      left: leftByScore(44, 50),
                      width: 50,
                      child: const Text(
                        "Nhẹ",
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 11, color: Colors.grey),
                      ),
                    ),
                    Positioned(
                      top: 40,
                      left: leftByScore(64, 80),
                      width: 80,
                      child: const Text(
                        "Trung bình",
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 11, color: Colors.grey),
                      ),
                    ),
                    Positioned(
                      top: 40,
                      left: leftByScore(87, 50),
                      width: 50,
                      child: const Text(
                        "Nặng",
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 11, color: Colors.grey),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),

          const SizedBox(height: 8),
        ],
      ),
    );
  }

  Widget riskAdviceCard() {
    final String level = getRiskLevel(widget.totalScore);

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
    } else {
      mainColor = const Color(0xFFE53935);
      backgroundColor = const Color(0xFFFFEEEE);
      borderColor = const Color(0xFFFF9A9A);
      title = "Nguy cơ nặng";
      message =
          "Bạn có nguy cơ nặng. Nên sắp xếp thăm khám bác sĩ chuyên khoa sớm để được tư vấn và xử lý kịp thời.";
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
