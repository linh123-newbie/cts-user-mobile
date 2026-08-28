import 'package:cts_frontend_user/models/latest_assessment.dart';
import 'package:cts_frontend_user/riverpod/result_assessment_riverpod.dart';
import 'package:cts_frontend_user/screens/detail_assessment_page.dart';
import 'package:cts_frontend_user/services/session_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class AllAssessmentPage extends ConsumerStatefulWidget {
  const AllAssessmentPage({super.key});

  @override
  ConsumerState<AllAssessmentPage> createState() => _AllAssessmentPageState();
}

class _AllAssessmentPageState extends ConsumerState<AllAssessmentPage> {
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

    final assessmentAsync = ref.watch(fetchTimeAssessments(userId!));

    return Scaffold(
      backgroundColor: const Color(0xFFF6F8FC),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF6F8FC),
        centerTitle: true,
        title: const Text(
          "Tất cả đánh giá",
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
      ),
      body: SafeArea(
        child: assessmentAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, stackTrace) => Center(child: Text("Lỗi: $error")),
          data: (assessments) {
            if (assessments.isEmpty) {
              return emptyState();
            }

            return ListView.separated(
              padding: const EdgeInsets.all(12),
              itemCount: assessments.length,
              separatorBuilder: (context, index) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final assessment = assessments[index];

                return item(assessment: assessment, index: index + 1);
              },
            );
          },
        ),
      ),
    );
  }

  Widget item({required LatestAssessment assessment, required int index}) {
    final score = assessment.score ?? 0;
    final level = assessment.level;

    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => DetailAssessmentPage(id: assessment.id),
          ),
        );
      },
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFFE6EAF2)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      "Lần $index",
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),

                    const SizedBox(width: 12),

                    Text(
                      assessment.time,
                      style: const TextStyle(
                        color: Colors.grey,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 8),

                Row(
                  children: [
                    Text(
                      "Tổng điểm: $score/95",
                      style: const TextStyle(
                        color: Color(0xFF4A55FF),
                        fontWeight: FontWeight.bold,
                        fontSize: 12.5,
                      ),
                    ),

                    const SizedBox(width: 8),

                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: riskColor(level).withOpacity(0.12),
                        borderRadius: BorderRadius.circular(99),
                      ),
                      child: Text(
                        level,
                        style: TextStyle(
                          color: riskColor(level),
                          fontWeight: FontWeight.bold,
                          fontSize: 12.5,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),

            const Icon(Icons.chevron_right_rounded, color: Colors.grey),
          ],
        ),
      ),
    );
  }

  Widget emptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset("assets/images/result.png", width: 130),
            const SizedBox(height: 12),
            const Text(
              "Chưa có đánh giá nào",
              style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }

  Color riskColor(String level) {
    final value = level.toLowerCase();

    if (value.contains("bình thường")) {
      return const Color(0xFF22B45B);
    }

    if (value.contains("nhẹ")) {
      return const Color(0xFFC99700);
    }

    if (value.contains("trung bình")) {
      return const Color(0xFFFF7A00);
    }

    if (value.contains("nặng")) {
      return const Color(0xFFE53935);
    }

    return Colors.grey;
  }
}
