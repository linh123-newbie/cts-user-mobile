import 'dart:convert';
import 'package:cts_frontend_user/models/phalen.dart';
import 'package:cts_frontend_user/riverpod/question_riverpod.dart';
import 'package:cts_frontend_user/riverpod/result_assessment_riverpod.dart';
import 'package:cts_frontend_user/riverpod/self_assessment_riverpod.dart';
import 'package:cts_frontend_user/screens/self_assessment_page.dart';
import 'package:cts_frontend_user/services/self_assessment_service.dart';
import 'package:cts_frontend_user/services/session_service.dart';
import 'package:flutter/material.dart';
import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class PhalenTestPage extends ConsumerStatefulWidget {
  const PhalenTestPage({super.key});

  @override
  ConsumerState<PhalenTestPage> createState() => _PhalenTestPageState();
}

class _PhalenTestPageState extends ConsumerState<PhalenTestPage> {
  Timer? _timer;
  int secondsLeft = 60;
  double progress = 0.0;
  bool isRunning = false;
  bool isFinished = false;
  String? selectedResult;
  int currentIndex = 0;
  final Map<int, bool> testResults = {};

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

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

  Future<void> submitSelfAssessment() async {
    ref.read(selfAssessmentProvider.notifier).savePhysicalDetails(testResults);

    final draft = ref.read(selfAssessmentProvider);

    debugPrint("Body gửi backend:");
    debugPrint(jsonEncode(draft.toJson()));

    try {
      final response = await ref
          .read(selfAssessmentServiceProvider)
          .createSelfAssessment(userId: userId!, selfAssessment: draft);

      final idRaw = response["selfAssessmentId"];
      final selfAssessmentId = (idRaw as num).toInt();

      ref.invalidate(fetchResultAssessment(userId!));
      ref.invalidate(fetchResultAssessments(userId!));
      ref.invalidate(fetchLatestAssessment(userId!));
      ref.invalidate(fetchAssessments(userId!));

      if (!mounted) return;

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (_) =>
              SelfAssessmentPage(selfAssessmentId: selfAssessmentId),
        ),
        (route) => false,
      );
      // reset sau
      ref.read(selfAssessmentProvider.notifier).reset();
    } catch (e, stackTrace) {
      debugPrint("SUBMIT ERROR: $e");
      debugPrint(stackTrace.toString());

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Lỗi: $e"), backgroundColor: Colors.red),
      );
    }
  }

  void _resetStateForTest(int duration) {
    _timer?.cancel();
    secondsLeft = duration <= 0 ? 60 : duration;
    progress = 0.0;
    isRunning = false;
    isFinished = false;
    selectedResult = null;
  }

  void _startTimer(int duration) {
    if (isRunning) return;

    final totalSeconds = duration <= 0 ? 60 : duration;

    _timer?.cancel();

    setState(() {
      secondsLeft = totalSeconds;
      progress = 0.0;
      isRunning = true;
      isFinished = false;
      selectedResult = null;
    });

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }

      setState(() {
        secondsLeft--;

        if (secondsLeft <= 0) {
          secondsLeft = 0;
          progress = 1.0;
          isRunning = false;
          isFinished = true;
          timer.cancel();
        } else {
          progress = (totalSeconds - secondsLeft) / totalSeconds;
        }
      });
    });
  }

  Future<void> _handleContinue(List<Phalen> tests) async {
    if (tests.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Đang tải nghiệm pháp, vui lòng đợi."),
          backgroundColor: Colors.orange,
          behavior: SnackBarBehavior.floating,
          duration: Duration(seconds: 2),
        ),
      );
      return;
    }

    final safeIndex = currentIndex >= tests.length
        ? tests.length - 1
        : currentIndex;
    final currentTest = tests[safeIndex];

    if (!isFinished) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            "Bạn cần hoàn thành ${currentTest.duration} giây trước.",
          ),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 2),
        ),
      );
      return;
    }

    if (selectedResult == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Vui lòng chọn kết quả."),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
          duration: Duration(seconds: 2),
        ),
      );
      return;
    }

    testResults[currentTest.id] = selectedResult == "positive";

    if (safeIndex < tests.length - 1) {
      final nextTest = tests[safeIndex + 1];

      setState(() {
        currentIndex = safeIndex + 1;
        _resetStateForTest(nextTest.duration);
      });
    } else {
      await submitSelfAssessment();

      // Sau này có page kết quả thì điều hướng ở đây.
      // Navigator.push(
      //   context,
      //   MaterialPageRoute(builder: (context) => ResultPage(results: testResults)),
      // );
    }
  }

  @override
  Widget build(BuildContext context) {
    final testsAsync = ref.watch(fetchPhalenQuestion);
    final apiTests = testsAsync.value ?? <Phalen>[];

    final safeIndex = apiTests.isEmpty
        ? 0
        : currentIndex >= apiTests.length
        ? apiTests.length - 1
        : currentIndex;

    final currentTest = apiTests.isEmpty ? null : apiTests[safeIndex];

    return Scaffold(
      backgroundColor: const Color(0xFFF6F8FC),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF6F8FC),
        title: Text(
          currentTest?.name ?? "Nghiệm pháp",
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
                  apiTests.isEmpty
                      ? "0/0"
                      : "${safeIndex + 1}/${apiTests.length}",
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
        child: testsAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, stackTrace) => Center(child: Text("Lỗi: $error")),
          data: (tests) {
            if (tests.isEmpty) {
              return const Center(child: Text("Không có dữ liệu nghiệm pháp."));
            }

            final index = currentIndex >= tests.length
                ? tests.length - 1
                : currentIndex;
            final test = tests[index];

            return SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  children: [
                    header(test),
                    const SizedBox(height: 10),
                    showImage(test),
                    const SizedBox(height: 10),
                    timer(test),
                    const SizedBox(height: 10),
                    AnimatedOpacity(
                      opacity: isFinished ? 1 : 0,
                      duration: const Duration(milliseconds: 300),
                      child: IgnorePointer(
                        ignoring: !isFinished,
                        child: chooseResult(test),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),

      bottomNavigationBar: SafeArea(
        child: Container(
          decoration: BoxDecoration(color: Colors.white),
          padding: EdgeInsets.all(10),
          child: InkWell(
            onTap: () async {
              await _handleContinue(apiTests);
            },
            child: Container(
              padding: EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                color: const Color(0xFF068A97),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                apiTests.isNotEmpty && safeIndex == apiTests.length - 1
                    ? "Hoàn thành"
                    : "Tiếp tục",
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

  Widget chooseResult(Phalen test) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                decoration: const BoxDecoration(
                  color: Color(0xFFDDF1F3),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.task_alt),
              ),
              const SizedBox(width: 6),
              const Expanded(
                child: Text(
                  "Chọn kết quả",
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                ),
              ),
            ],
          ),

          const SizedBox(height: 4),

          Text(
            "Dương tính khi xuất hiện tê, châm chích hoặc đau trong lúc thực hiện ${test.name}.",
            style: const TextStyle(fontSize: 13),
          ),

          const SizedBox(height: 8),

          Row(
            children: [
              resultButton(
                value: "positive",
                icon: Icons.add_circle,
                text: "Dương tính",
              ),
              const SizedBox(width: 10),
              resultButton(
                value: "negative",
                icon: Icons.remove_circle,
                text: "Âm tính",
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget resultButton({
    required String value,
    required IconData icon,
    required String text,
  }) {
    final bool isSelected = selectedResult == value;

    return Expanded(
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          onTap: () {
            setState(() {
              selectedResult = value;
            });
          },
          borderRadius: BorderRadius.circular(12),
          child: Ink(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: isSelected ? const Color(0xFF068A97) : Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFF068A97)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  icon,
                  color: isSelected ? Colors.white : const Color(0xFF068A97),
                ),
                const SizedBox(width: 5),
                Text(
                  text,
                  style: TextStyle(
                    color: isSelected ? Colors.white : Colors.black,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget showImage(Phalen test) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Image.network(
          test.imageUrl,
          height: 220,
          width: double.infinity,
          fit: BoxFit.contain,
          loadingBuilder: (context, child, loadingProgress) {
            if (loadingProgress == null) return child;

            return const SizedBox(
              height: 220,
              child: Center(child: CircularProgressIndicator()),
            );
          },
          errorBuilder: (context, error, stackTrace) {
            return const SizedBox(
              height: 220,
              child: Center(child: Icon(Icons.broken_image_outlined, size: 48)),
            );
          },
        ),
      ),
    );
  }

  Widget timer(Phalen test) {
    final duration = test.duration <= 0 ? 60 : test.duration;
    final displaySeconds = !isRunning && !isFinished && progress == 0.0
        ? duration
        : secondsLeft;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 72,
            height: 72,
            child: Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  width: 72,
                  height: 72,
                  child: CircularProgressIndicator(
                    value: progress,
                    strokeWidth: 7,
                    backgroundColor: const Color.fromARGB(255, 226, 228, 227),
                    valueColor: const AlwaysStoppedAnimation(Color(0xFF068A97)),
                    strokeCap: StrokeCap.round,
                  ),
                ),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      displaySeconds.toString(),
                      style: const TextStyle(
                        color: Color(0xFF068A97),
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        height: 1,
                      ),
                    ),
                    const Text(
                      "giây",
                      style: TextStyle(
                        color: Color(0xFF068A97),
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        height: 1.1,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(width: 16),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "Thời gian giữ tư thế",
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                    color: Color(0xFF1D1B3A),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  "Giữ tư thế và theo dõi trong $duration giây.",
                  style: const TextStyle(
                    fontSize: 13,
                    color: Color(0xFF5F5B7A),
                  ),
                ),
                const SizedBox(height: 8),

                Material(
                  color: isRunning ? Colors.grey : const Color(0xFF068A97),
                  borderRadius: BorderRadius.circular(12),
                  child: InkWell(
                    onTap: () {
                      _startTimer(duration);
                    },
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: isRunning
                            ? Colors.grey
                            : const Color(0xFF068A97),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        isRunning ? "Đang chạy" : "Bắt đầu",
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget header(Phalen test) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Cách thực hiện",
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          const SizedBox(height: 8),

          ...test.description.asMap().entries.map((entry) {
            final index = entry.key;
            final text = entry.value;

            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 28,
                    height: 28,
                    alignment: Alignment.center,
                    decoration: const BoxDecoration(
                      color: Color(0xFFDDF1F3),
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      "${index + 1}",
                      style: const TextStyle(
                        color: Color(0xFF068A97),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(text, style: const TextStyle(fontSize: 13)),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}
