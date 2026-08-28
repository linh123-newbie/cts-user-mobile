import 'package:cts_frontend_user/main.dart';
import 'package:cts_frontend_user/models/answer.dart';
import 'package:cts_frontend_user/models/physical_test.dart';
import 'package:cts_frontend_user/riverpod/result_assessment_riverpod.dart';
import 'package:cts_frontend_user/services/session_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class DetailAssessmentPage extends ConsumerStatefulWidget {
  final int? id;
  const DetailAssessmentPage({super.key, this.id});

  @override
  ConsumerState<DetailAssessmentPage> createState() =>
      _DetailAssessmentPageState();
}

class _DetailAssessmentPageState extends ConsumerState<DetailAssessmentPage> {
  final sessionService = SessionService();
  int? userId;

  @override
  void initState() {
    super.initState();
    getUserId();
  }

  Future<void> getUserId() async {
    final user = await sessionService.getUser();
    if (user == null) return null;
    setState(() {
      userId = user["id"];
    });
  }

  @override
  Widget build(BuildContext context) {
    if (userId == null) {
      return const Scaffold(
        backgroundColor: Color(0xFFF6F8FC),
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final detailAsync = ref.watch(fetchDetailAssessment((userId!, widget.id!)));

    return Scaffold(
      backgroundColor: const Color(0xFFF6F8FC),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF6F8FC),
        title: Text(
          "Chi tiết kết quả",
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
        ),
      ),
      body: SafeArea(
        child: detailAsync.when(
          data: (detail) {
            return SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  children: [
                    item(
                      icon: Icons.assignment_ind_outlined,
                      title: "Bảng điểm triệu chứng",
                      score:
                          "${detail.symptom.score}/${detail.symptom.totalScore}",
                      widget: symptom(detail.symptom.answers),
                    ),
                    SizedBox(height: 10),
                    item(
                      icon: Icons.assignment_ind_outlined,
                      title: "Bảng điểm chức năng",
                      score:
                          "${detail.function.score}/${detail.function.totalScore}",
                      widget: symptom(detail.function.answers),
                    ),
                    SizedBox(height: 10),
                    item(
                      icon: Icons.assignment_ind_outlined,
                      title: "Nghiệm pháp",
                      widget: phalen(detail.answers),
                    ),
                  ],
                ),
              ),
            );
          },
          error: (error, stackTrace) => Center(child: Text("Lỗi: $error")),
          loading: () => const Center(child: CircularProgressIndicator()),
        ),
      ),
    );
  }

  Widget phalen(List<PhysicalTest> tests) {
    if (tests.isEmpty) {
      return const SizedBox.shrink();
    }

    return Row(
      children: List.generate(tests.length * 2 - 1, (index) {
        if (index.isOdd) {
          return Container(
            margin: const EdgeInsets.symmetric(horizontal: 10),
            width: 1,
            height: 42,
            color: const Color(0xFFE6EAF2),
          );
        }

        final test = tests[index ~/ 2];
        final status = test.isPositive ? "Dương tính" : "Âm tính";

        return Expanded(
          child: Column(
            children: [
              Text(
                test.name ?? "",
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey,
                ),
              ),

              const SizedBox(height: 6),

              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: test.isPositive
                      ? const Color(0xFFFFEEEE)
                      : const Color(0xFFEFFAF1),
                  borderRadius: BorderRadius.circular(99),
                ),
                child: Text(
                  status,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: test.isPositive
                        ? const Color(0xFFE53935)
                        : const Color(0xFF22B45B),
                  ),
                ),
              ),
            ],
          ),
        );
      }),
    );
  }

  Color getRateColor(int rate) {
    if (rate <= 1) {
      return const Color(0xFF22B45B); // xanh
    } else if (rate == 2) {
      return const Color(0xFF8BC34A); // xanh vàng
    } else if (rate == 3) {
      return const Color(0xFFFFA000); // cam nhẹ
    } else if (rate == 4) {
      return const Color(0xFFFF7A00); // cam đậm
    } else {
      return const Color(0xFFE53935); // đỏ
    }
  }

  Widget symptom(List<Answer> answers) {
    return Column(
      children: answers.asMap().entries.map((entry) {
        final index = entry.key + 1;
        final a = entry.value;
        final rate = a.rate;

        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
          // padding: const EdgeInsets.only(bottom: 12),
          width: double.infinity,
          margin: const EdgeInsets.only(bottom: 8),
          decoration: BoxDecoration(
            color: const Color(0xFFF8FAFC),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: const Color(0xFFE6EAF2), width: 1),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Text(
                  "$index. ${a.question}",
                  style: const TextStyle(fontSize: 12.5),
                ),
              ),

              const SizedBox(width: 8),

              Container(
                constraints: const BoxConstraints(maxWidth: 120),
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                decoration: BoxDecoration(
                  color: getRateColor(rate).withOpacity(0.12),
                  borderRadius: BorderRadius.circular(99),
                ),
                child: Text(
                  a.answerContent,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.bold,
                    color: getRateColor(rate),
                  ),
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget item({
    required IconData icon,
    required String title,
    String? score,
    required Widget widget,
  }) {
    return Container(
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
              Row(
                children: [
                  CircleAvatar(
                    radius: 14,
                    backgroundColor: const Color(0xFF068A97),
                    child: Icon(
                      Icons.assignment_ind_outlined,
                      color: Colors.white,
                      size: 16,
                    ),
                  ),
                  SizedBox(width: 8),
                  Text(title, style: TextStyle(fontWeight: FontWeight.bold)),
                ],
              ),
              if (score != null)
                Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: "Tổng điểm: ",
                        style: TextStyle(fontSize: 12.5),
                      ),
                      TextSpan(
                        text: score,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          SizedBox(height: 8),
          widget,
        ],
      ),
    );
  }
}
