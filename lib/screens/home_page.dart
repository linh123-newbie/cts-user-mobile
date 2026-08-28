import 'package:cts_frontend_user/models/latest_assessment.dart';
import 'package:cts_frontend_user/riverpod/result_assessment_riverpod.dart';
import 'package:cts_frontend_user/screens/symptom_left_self_assessment_page.dart';
import 'package:cts_frontend_user/services/session_service.dart';
import 'package:cts_frontend_user/widgets/line_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  final sessionService = SessionService();
  int? userId;

  @override
  void initState() {
    super.initState();
    getUserId();
  }

  Future<void> getUserId() async {
    final user = await sessionService.getUser();
    if (user == null) return;
    setState(() {
      userId = user["id"];
    });
  }

  DateTime? parseLatestDate(String? value) {
    if (value == null || value.trim().isEmpty) return null;

    final clean = value.trim().replaceAll('/', '-');
    final parts = clean.split('-');

    final now = DateTime.now();

    if (parts.length == 3) {
      final day = int.tryParse(parts[0]);
      final month = int.tryParse(parts[1]);
      final year = int.tryParse(parts[2]);

      if (day == null || month == null || year == null) return null;

      return DateTime(year, month, day);
    }

    if (parts.length == 2) {
      final day = int.tryParse(parts[0]);
      final month = int.tryParse(parts[1]);

      if (day == null || month == null) return null;

      return DateTime(now.year, month, day);
    }

    return null;
  }

  @override
  Widget build(BuildContext context) {
    if (userId == null) {
      return const Scaffold(
        backgroundColor: Color(0xFFF6F8FC),
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final latestAsync = ref.watch(fetchResultAssessment(userId!));
    final latestAssessmentsAsync = ref.watch(fetchResultAssessments(userId!));

    final LatestAssessment? latest = latestAsync.valueOrNull;
    final List<LatestAssessment> latestAssessments =
        latestAssessmentsAsync.valueOrNull ?? [];

    final chartResults = latestAssessments.reversed
        .toList()
        .asMap()
        .entries
        .map((entry) {
          final index = entry.key + 1;
          final item = entry.value;

          return {
            index: {'time': item.time, 'score': item.score},
          };
        })
        .toList();

    return Scaffold(
      backgroundColor: const Color(0xFFF6F8FC),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
            child: Column(
              children: [
                header(),
                const SizedBox(height: 10),
                assessment(latest),
                const SizedBox(height: 10),
                recentResults(chartResults),
                // const SizedBox(height: 10),
                // recentResult(assessResults),
                // const SizedBox(height: 10),
                // learnQuickly(latest != null),
                if (latest != null) ...[
                  const SizedBox(height: 10),
                  nextFollowUp(latest.time),
                ],
                const SizedBox(height: 10),
                note(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget nextFollowUp(String? latestTime) {
    final date = parseLatestDate(latestTime);

    if (date == null) {
      return const SizedBox.shrink();
    }

    final todayRaw = DateTime.now();
    final today = DateTime(todayRaw.year, todayRaw.month, todayRaw.day);

    final latestDate = DateTime(date.year, date.month, date.day);
    final followDate = latestDate.add(const Duration(days: 7));

    final daysLeft = followDate.difference(today).inDays;

    String followText;

    if (daysLeft > 0) {
      followText = "Khuyến nghị thực hiện lại sàng lọc sau $daysLeft ngày.";
    } else if (daysLeft == 0) {
      followText = "Hôm nay là ngày nên thực hiện lại sàng lọc.";
    } else {
      followText =
          "Đã quá ${daysLeft.abs()} ngày. Bạn nên thực hiện lại sàng lọc.";
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFEAF7FF),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(7),
            decoration: const BoxDecoration(
              color: Color(0xFFDDEEFF),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.access_time_rounded,
              color: Color(0xFF1976D2),
              size: 22,
            ),
          ),

          const SizedBox(width: 10),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "Theo dõi tiếp theo",
                  style: TextStyle(
                    color: Color(0xFF163B72),
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),

                const SizedBox(height: 5),

                Text(
                  followText,
                  style: const TextStyle(
                    color: Color(0xFF163B72),
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),

                const SizedBox(height: 3),

                const Text(
                  "Nếu triệu chứng tăng nhanh, hãy đi khám chuyên khoa.",
                  style: TextStyle(color: Color(0xFF5F6F89), fontSize: 11.5),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget note() {
    return Container(
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFDDF1F3),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: const Color(0xFF068A97),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.verified_user_rounded,
              color: Colors.white,
              size: 30,
            ),
          ),
          SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Lưu ý quan trọng",
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 3),
                Text(
                  "Ứng dụng chỉ hỗ trợ sàng lọc, không thay thế chẩn đoán của bác sĩ. Hãy theo dõi và cân nhắc đi khám nếu triệu chứng kéo dài.",
                  style: TextStyle(fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget learnQuickly(bool isAssessed) {
    if (isAssessed) {
      return const SizedBox.shrink();
    }
    return Container(
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Icon(Icons.school_outlined, color: Color(0xFF068A97)),
              SizedBox(width: 5),
              Text(
                "Tìm hiểu nhanh",
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
              ),
            ],
          ),
          SizedBox(height: 9),
          Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              Image.asset(
                'assets/images/phalen_home_page.png',
                width: 50,
                height: 50,
              ),
              SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Phalen test là gì ?",
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    SizedBox(height: 2),
                    Text(
                      "Tìm hiểu ý nghĩa và cách thực hiện Phalen test.",
                      style: TextStyle(fontSize: 13),
                    ),
                  ],
                ),
              ),
            ],
          ),
          Container(
            margin: EdgeInsets.symmetric(vertical: 7),
            width: double.infinity,
            height: 1,
            decoration: BoxDecoration(color: Colors.grey.shade300),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              Image.asset(
                'assets/images/check_home_page.png',
                width: 50,
                height: 50,
              ),
              SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Khi nào cần đi khám ?",
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    SizedBox(height: 2),
                    Text(
                      "Những dấu hiệu cảnh báo bạn nên gặp bác sĩ.",
                      style: TextStyle(fontSize: 13),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget recentResult(Map<String, Map<String, dynamic>>? accessResult) {
    if (accessResult == null || accessResult.isEmpty) {
      return const SizedBox.shrink();
    }

    return Container(
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Icon(Icons.assignment_outlined, color: Color(0xFF068A97)),
              SizedBox(width: 5),
              Text(
                "Chi tiết kết quả gần nhất",
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
              ),
            ],
          ),
          SizedBox(height: 9),
          Row(
            children: [
              Expanded(
                child: Column(
                  children: [
                    Text(
                      "Phalen",
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 6),
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                      decoration: BoxDecoration(
                        color: const Color.fromARGB(255, 255, 235, 238),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        accessResult["phalen"]!["score"] == 1
                            ? "Dương tính"
                            : "Âm tính",
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: accessResult["phalen"]?["score"] == 1
                              ? const Color(0xFFE53935)
                              : const Color(0xFF22B45B),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Container(width: 1, height: 48, color: const Color(0xFFE5E7EB)),
              Expanded(
                child: Column(
                  children: [
                    const Text(
                      "Điểm triệu chứng",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 6),
                    RichText(
                      text: TextSpan(
                        children: [
                          TextSpan(
                            text: "${accessResult["symptoms"]?["score"] ?? 0}",
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF163B72),
                            ),
                          ),
                          TextSpan(
                            text:
                                "/${accessResult["symptoms"]?["totalScore"] ?? 0}",
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: Colors.grey,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      accessResult["symptoms"]?["rate"],
                      style: TextStyle(fontSize: 12.5),
                    ),
                  ],
                ),
              ),
              Container(width: 1, height: 48, color: const Color(0xFFE5E7EB)),
              Expanded(
                child: Column(
                  children: [
                    const Text(
                      "Điểm chức năng",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 6),
                    RichText(
                      text: TextSpan(
                        children: [
                          TextSpan(
                            text: "${accessResult["function"]?["score"] ?? 0}",
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF163B72),
                            ),
                          ),
                          TextSpan(
                            text:
                                "/${accessResult["function"]?["totalScore"] ?? 0}",
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: Colors.grey,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      accessResult["function"]?["rate"],
                      style: TextStyle(fontSize: 12.5),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget recentResults(List<Map<int, Map<String, dynamic>>>? results) {
    return Container(
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Icon(Icons.access_alarm, color: Color(0xFF068A97)),
              SizedBox(width: 5),
              Text(
                "Kết quả gần đây",
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
              ),
            ],
          ),
          SizedBox(height: 9),
          if (results == null || results.isEmpty)
            Row(
              children: [
                Image.asset('assets/images/result.png'),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Chưa có kết quả đánh giá",
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14.5,
                        ),
                      ),
                      SizedBox(height: 10),
                      Text(
                        "Hãy thực hiện bài đánh giá đầu tiên để theo dõi tình trạng cổ tay",
                        style: TextStyle(fontSize: 12.5),
                      ),
                    ],
                  ),
                ),
              ],
            )
          else
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: SizedBox(
                height: 140,
                width: double.infinity,
                child: ResultLineChart(results: results),
              ),
            ),
        ],
      ),
    );
  }

  Widget assessment(LatestAssessment? latest) {
    final bool isAssessed = latest != null;
    final String level = latest?.level ?? "";
    final String date = latest?.time ?? "";

    final String normalizedLevel = level.trim().toLowerCase();

    Color cardColor;
    Color iconColor;
    Color iconBackgroundColor;
    Color buttonBackgroundColor;
    Color buttonTextColor;
    Color titleColor;
    Color subTextColor;
    Color levelColor;
    IconData icon;

    if (!isAssessed) {
      cardColor = const Color(0xFF068A97);
      icon = Icons.note_alt_outlined;
      iconColor = Colors.white;
      iconBackgroundColor = const Color(0xFF4BBAC5);
      buttonBackgroundColor = Colors.white;
      buttonTextColor = const Color(0xFF068A97);
      titleColor = Colors.white;
      subTextColor = Colors.white;
      levelColor = Colors.white;
    } else if (normalizedLevel == "bình thường") {
      cardColor = const Color(0xFFEFFAF1);
      icon = Icons.check_circle;
      iconColor = const Color(0xFF22B45B);
      iconBackgroundColor = const Color(0xFFDFF7E6);
      buttonBackgroundColor = const Color(0xFF22B45B);
      buttonTextColor = Colors.white;
      titleColor = Colors.black;
      subTextColor = Colors.black87;
      levelColor = const Color(0xFF22B45B);
    } else if (normalizedLevel == "nhẹ") {
      cardColor = const Color(0xFFFFFAE8);
      icon = Icons.warning_amber_rounded;
      iconColor = const Color(0xFFC99700);
      iconBackgroundColor = const Color(0xFFFFF0B8);
      buttonBackgroundColor = const Color(0xFFC99700);
      buttonTextColor = Colors.white;
      titleColor = Colors.black;
      subTextColor = Colors.black87;
      levelColor = const Color(0xFFC99700);
    } else if (normalizedLevel == "trung bình") {
      cardColor = const Color(0xFFFFF4E5);
      icon = Icons.warning_rounded;
      iconColor = Colors.orange;
      iconBackgroundColor = Colors.orange.shade100;
      buttonBackgroundColor = Colors.orange;
      buttonTextColor = Colors.white;
      titleColor = Colors.black;
      subTextColor = Colors.black87;
      levelColor = Colors.orange;
    } else {
      cardColor = const Color(0xFFFFEEEE);
      icon = Icons.error_rounded;
      iconColor = const Color(0xFFE53935);
      iconBackgroundColor = const Color(0xFFFFCDD2);
      buttonBackgroundColor = const Color(0xFFE53935);
      buttonTextColor = Colors.white;
      titleColor = Colors.black;
      subTextColor = Colors.black87;
      levelColor = const Color(0xFFE53935);
    }

    final String title = isAssessed
        ? "Kết quả gần nhất"
        : "Đánh giá hội chứng ống cổ tay";

    final String subTitle = isAssessed
        ? "Cập nhật $date"
        : "Trả lời các câu hỏi và bài kiểm tra đơn giản để kiểm tra nguy cơ của bạn";

    final String buttonText = isAssessed ? "Đánh giá lại" : "Bắt đầu đánh giá";

    return Container(
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Expanded(
              flex: 7,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: iconBackgroundColor,
                        ),
                        child: Icon(icon, color: iconColor, size: 24),
                      ),

                      const SizedBox(width: 8),

                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              title,
                              style: TextStyle(
                                color: titleColor,
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),

                            if (isAssessed)
                              Text(
                                level,
                                style: TextStyle(
                                  color: levelColor,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 18.5,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 8),

                  Text(
                    subTitle,
                    style: TextStyle(color: subTextColor, fontSize: 12.2),
                  ),

                  const SizedBox(height: 13),

                  InkWell(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => SymptomLeftSelfAssessment(),
                        ),
                      );
                    },
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        vertical: 8,
                        horizontal: 12,
                      ),
                      decoration: BoxDecoration(
                        color: buttonBackgroundColor,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        buttonText,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: buttonTextColor,
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(width: 10),

            Expanded(
              flex: 3,
              child: Image.asset(
                'assets/images/cts_hand.png',
                width: 120,
                height: 120,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget header() {
    return Row(
      children: [
        Image.asset('assets/images/logo.png', width: 45, height: 45),
        Padding(
          padding: const EdgeInsets.only(left: 1, top: 1),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "CTS Clinic",
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 17,
                  color: const Color(0xFF0D8492),
                ),
              ),
              Text(
                "Hôm nay cổ tay của bạn thế nào ?",
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
