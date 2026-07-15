import 'package:cts_frontend_user/models/question.dart';
import 'package:cts_frontend_user/riverpod/question_riverpod.dart';
import 'package:cts_frontend_user/riverpod/self_assessment_riverpod.dart';
import 'package:cts_frontend_user/screens/phalen_test_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:convert';

class FunctionQuestionnairePage extends ConsumerStatefulWidget {
  const FunctionQuestionnairePage({super.key});

  @override
  ConsumerState<FunctionQuestionnairePage> createState() =>
      _FunctionQuestionnairePageState();
}

class _FunctionQuestionnairePageState
    extends ConsumerState<FunctionQuestionnairePage> {
  int? selectedValue;
  Map<int, int> selectedAnswers = {};

  @override
  Widget build(BuildContext context) {
    final questionsAsync = ref.watch(fetchFunctionQuestion);
    final apiQuestions = questionsAsync.value ?? <Question>[];

    return Scaffold(
      backgroundColor: const Color(0xFFF6F8FC),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF6F8FC),
        title: Text(
          "Bộ câu hỏi chức năng",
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
                  "Phần 2/2",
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
                SizedBox(height: 10),
                showQuestions(apiQuestions),
              ],
            ),
          ),
        ),
      ),

      bottomNavigationBar: SafeArea(
        child: Container(
          decoration: BoxDecoration(color: Colors.white),
          padding: EdgeInsets.all(10),
          child: InkWell(
            onTap: () {
              final isCompleted = apiQuestions.every((q) {
                return selectedAnswers.containsKey(q.id);
              });

              if (isCompleted) {
                ref
                    .read(selfAssessmentProvider.notifier)
                    .saveFunctionAnswers(selectedAnswers);

                final draft = ref.read(selfAssessmentProvider);

                debugPrint("Sau khi lưu symptom:");
                debugPrint(jsonEncode(draft.toJson()));
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => PhalenTestPage()),
                );
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text("Phải hoàn thành đầy đủ các câu hỏi"),
                    backgroundColor: Colors.red,
                    behavior: SnackBarBehavior.floating,
                    duration: Duration(seconds: 2),
                  ),
                );
              }
            },
            child: Container(
              padding: EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                color: const Color(0xFF068A97),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                "Tiếp tục",
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget showQuestions(List<Question> questions) {
    return Column(
      children: questions.map((q) {
        final answers = q.answers;

        return Container(
          padding: const EdgeInsets.all(8),
          margin: const EdgeInsets.only(bottom: 10),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: Color(0xFFDDF1F3),
                    ),
                    child: Text(
                      q.id.toString(),
                      style: const TextStyle(
                        color: Color(0xFF068A97),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),

                  Expanded(
                    child: Text(
                      q.content,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 8),

              ...answers.map((a) {
                return RadioListTile<int>(
                  value: a.id,
                  groupValue: selectedAnswers[q.id],
                  onChanged: (value) {
                    setState(() {
                      selectedAnswers[q.id] = value!;
                    });
                  },
                  controlAffinity: ListTileControlAffinity.leading,
                  contentPadding: EdgeInsets.zero,
                  dense: true,
                  visualDensity: const VisualDensity(
                    horizontal: -4,
                    vertical: -4,
                  ),
                  title: Text(
                    a.answerContent,
                    style: const TextStyle(fontSize: 14, color: Colors.black),
                  ),
                );
              }),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget header() {
    return Row(
      children: [
        Icon(Icons.assignment_outlined, color: const Color(0xFF068A97)),
        SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Mức độ triệu chứng",
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              SizedBox(height: 2),
              Text(
                "Vui lòng đánh giá mức độ khó khăn khi thực hiện các hoạt động hằng ngày cho các triệu chứng ở cổ tay/bàn tay.",
              ),
            ],
          ),
        ),
      ],
    );
  }
}
