import 'package:cts_frontend_user/models/clinical_record_result.dart';
import 'package:cts_frontend_user/models/latest_assessment.dart';
import 'package:cts_frontend_user/riverpod/result_assessment_riverpod.dart';
import 'package:cts_frontend_user/screens/detail_assessment_page.dart';
import 'package:cts_frontend_user/services/session_service.dart';
import 'package:cts_frontend_user/widgets/line_chart_full.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class HistoryPage extends ConsumerStatefulWidget {
  const HistoryPage({super.key});

  @override
  ConsumerState<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends ConsumerState<HistoryPage> {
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

    final latestAssessmentAsync = ref.watch(fetchLatestAssessment(userId!));
    final assessmentsAsync = ref.watch(fetchAssessments(userId!));
    final clinicalRecordResultAsync = ref.watch(
      fetchClinicalRecordResult(userId!),
    );

    return Scaffold(
      backgroundColor: const Color(0xFFF6F8FC),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF6F8FC),
        title: Text(
          "Theo dõi kết quả khám",
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        centerTitle: true,
      ),

      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
            child: Column(
              children: [
                header(
                  totalAssessments: assessmentsAsync.valueOrNull?.length ?? 0,
                  latest: latestAssessmentAsync.valueOrNull,
                  clinicalRecord: clinicalRecordResultAsync.valueOrNull,
                ),
                SizedBox(height: 10),
                latestAssessmentAsync.when(
                  loading: () =>
                      const Center(child: CircularProgressIndicator()),
                  error: (error, stackTrace) => Text("Lỗi: $error"),
                  data: (latest) => selfAssessment(latest),
                ),
                SizedBox(height: 10),
                clinicalRecordResultAsync.when(
                  loading: () =>
                      const Center(child: CircularProgressIndicator()),
                  error: (error, stackTrace) => Text("Lỗi: $error"),
                  data: (latest) => ncsAssessment(latest),
                ),
                SizedBox(height: 10),
                assessmentsAsync.when(
                  loading: () =>
                      const Center(child: CircularProgressIndicator()),
                  error: (error, stackTrace) => Text("Lỗi: $error"),
                  data: (data) => progress(data),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget progress(List<LatestAssessment> results) {
    return Container(
      padding: EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: EdgeInsets.symmetric(vertical: 6, horizontal: 12),
            decoration: BoxDecoration(
              color: const Color(0xFFDDF1F3),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              "Tiến triển bệnh",
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: const Color(0xFF068A97),
              ),
            ),
          ),
          SizedBox(height: 16),
          SizedBox(
            height: 170,
            width: double.infinity,
            child: ResultFullLineChart(results: results),
          ),
        ],
      ),
    );
  }

  Widget header({
    required int totalAssessments,
    LatestAssessment? latest,
    ClinicalRecordResult? clinicalRecord,
  }) {
    return Container(
      padding: EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Expanded(
            child: Row(
              children: [
                Container(
                  padding: EdgeInsets.all(5),
                  decoration: BoxDecoration(
                    color: const Color(0xFFDDF1F3),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.assignment_turned_in_outlined,
                    color: const Color(0xFF068A97),
                    size: 20,
                  ),
                ),
                SizedBox(width: 6),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("Tổng số đánh giá", style: TextStyle(fontSize: 11)),
                      SizedBox(height: 1),
                      Text(
                        totalAssessments.toString(),
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFF068A97),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Container(
            margin: EdgeInsets.symmetric(horizontal: 5),
            height: 40,
            width: 1,
            decoration: BoxDecoration(color: Colors.grey.shade300),
          ),
          Expanded(
            child: Row(
              children: [
                Container(
                  padding: EdgeInsets.all(5),
                  decoration: BoxDecoration(
                    color: const Color(0xFFDDF1F3),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.calendar_month_outlined,
                    color: const Color(0xFF068A97),
                    size: 20,
                  ),
                ),
                SizedBox(width: 6),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("Lần gần nhất", style: TextStyle(fontSize: 11)),
                      SizedBox(height: 1),
                      Text(
                        latest?.time ?? "Chưa có",
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFF068A97),
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Container(
            margin: EdgeInsets.symmetric(horizontal: 5),
            height: 40,
            width: 1,
            decoration: BoxDecoration(color: Colors.grey.shade300),
          ),

          Expanded(
            child: Row(
              children: [
                Container(
                  padding: EdgeInsets.all(5),
                  decoration: BoxDecoration(
                    color: const Color(0xFFDDF1F3),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.medical_services_outlined,
                    color: const Color(0xFF068A97),
                    size: 20,
                  ),
                ),
                SizedBox(width: 6),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("Lần thăm khám", style: TextStyle(fontSize: 11)),
                      SizedBox(height: 1),
                      Text(
                        (clinicalRecord?.count ?? 0).toString(),
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFF068A97),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget ncsAssessment(ClinicalRecordResult? clinicalRecord) {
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
              Container(
                padding: EdgeInsets.symmetric(vertical: 6, horizontal: 12),
                decoration: BoxDecoration(
                  color: const Color(0xFFDDF1F3),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  "Kết luận bác sĩ",
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF068A97),
                  ),
                ),
              ),
              Spacer(),
              Text(
                clinicalRecord?.latestTime ?? "",
                style: TextStyle(color: Colors.grey, fontSize: 12),
              ),
            ],
          ),

          SizedBox(height: 10),

          Column(
            children: [
              if (clinicalRecord?.handResults.isEmpty ?? true)
                const Text(
                  "Chưa có",
                  style: TextStyle(
                    color: Colors.grey,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                )
              else
                ...clinicalRecord!.handResults.asMap().entries.map((entry) {
                  final index = entry.key;
                  final item = entry.value;
                  final isLast = index == clinicalRecord.handResults.length - 1;

                  return Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(bottom: 3),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Icon(
                                  Icons.back_hand_outlined,
                                  size: 16,
                                  color: Color(0xFF068A97),
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  "Tay ${item.hand.toLowerCase()}",
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF068A97),
                                  ),
                                ),
                              ],
                            ),

                            const SizedBox(height: 4),

                            Text(
                              "Mức độ hội chứng: ${item.result}",
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Chỉ có line nếu chưa phải item cuối
                      if (!isLast)
                        Container(
                          margin: const EdgeInsets.symmetric(vertical: 6),
                          width: double.infinity,
                          height: 1,
                          color: Colors.grey.shade300,
                        ),
                    ],
                  );
                }),
            ],
          ),
        ],
      ),
    );
  }

  String getPhysicalStatus(LatestAssessment latest, String name) {
    final results = latest.physicalResults ?? [];

    for (final item in results) {
      final itemName = item.name?.toLowerCase() ?? "";

      if (itemName.contains(name.toLowerCase())) {
        return item.isPositive ? "Dương tính" : "Âm tính";
      }
    }

    return "Chưa có";
  }

  Widget selfAssessment(LatestAssessment latest) {
    final phalenStatus = getPhysicalStatus(latest, "Phalen");
    final tinelStatus = getPhysicalStatus(latest, "Tinel");
    final durkanStatus = getPhysicalStatus(latest, "Durkan");
    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => DetailAssessmentPage(id: latest.id ?? 0),
          ),
        );
      },
      child: Container(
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
                Container(
                  padding: EdgeInsets.symmetric(vertical: 6, horizontal: 12),
                  decoration: BoxDecoration(
                    color: const Color.fromRGBO(221, 241, 243, 1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    "Kết quả tự đánh giá",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF068A97),
                    ),
                  ),
                ),
                Spacer(),
                Text(
                  latest.time,
                  style: const TextStyle(color: Colors.grey, fontSize: 12),
                ),
              ],
            ),

            SizedBox(height: 10),

            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Kết quả các triệu chứng",
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                ),
                SizedBox(height: 2),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Expanded(
                      flex: 2,
                      child: Column(
                        children: [
                          const Text(
                            "Mức độ nguy cơ",
                            style: TextStyle(fontSize: 12.5),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            latest.level,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              color:
                                  latest.level.toLowerCase().contains(
                                    "bình thường",
                                  )
                                  ? Colors.green
                                  : latest.level.toLowerCase().contains("cao")
                                  ? Colors.red
                                  : Colors.orange,
                            ),
                          ),
                        ],
                      ),
                    ),

                    Container(
                      margin: const EdgeInsets.symmetric(horizontal: 10),
                      height: 32,
                      width: 1,
                      color: Colors.grey.shade300,
                    ),

                    Expanded(
                      child: Column(
                        children: [
                          const Text(
                            "Triệu chứng",
                            style: TextStyle(fontSize: 12.5),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            latest.symptomScore.toString(),
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF1D1B3A),
                            ),
                          ),
                        ],
                      ),
                    ),

                    Container(
                      margin: const EdgeInsets.symmetric(horizontal: 10),
                      height: 32,
                      width: 1,
                      color: Colors.grey.shade300,
                    ),

                    Expanded(
                      child: Column(
                        children: [
                          const Text(
                            "Chức năng",
                            style: TextStyle(fontSize: 12.5),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            latest.functionScore.toString(),
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF1D1B3A),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 6),
                Text(
                  "Kết quả các nghiệm pháp",
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                ),
                SizedBox(height: 2),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Column(
                        children: [
                          const Text(
                            "Phalen",
                            style: TextStyle(fontSize: 12.5),
                          ),
                          Text(
                            phalenStatus,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),

                    Container(
                      margin: const EdgeInsets.symmetric(horizontal: 10),
                      height: 32,
                      width: 1,
                      color: Colors.grey.shade300,
                    ),

                    Expanded(
                      child: Column(
                        children: [
                          const Text(
                            "Tinel",
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(fontSize: 12.5),
                          ),
                          Text(
                            tinelStatus,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      margin: const EdgeInsets.symmetric(horizontal: 10),
                      height: 32,
                      width: 1,
                      color: Colors.grey.shade300,
                    ),

                    Expanded(
                      child: Column(
                        children: [
                          const Text(
                            "Durkan",
                            style: TextStyle(
                              fontSize: 12.5,
                              color: Colors.grey,
                            ),
                          ),
                          Text(
                            durkanStatus,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
