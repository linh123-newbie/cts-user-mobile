import 'package:cts_frontend_user/models/latest_assessment.dart';
import 'package:cts_frontend_user/riverpod/result_assessment_riverpod.dart';
import 'package:cts_frontend_user/screens/detail_assessment_page.dart';
import 'package:cts_frontend_user/widgets/line_chart_full.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class HistoryPage extends ConsumerStatefulWidget {
  const HistoryPage({super.key});

  @override
  ConsumerState<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends ConsumerState<HistoryPage> {
  List<Map<int, Map<String, dynamic>>> results = [
    {
      1: {'time': DateTime.now(), 'score': 97},
    },
    {
      2: {'time': DateTime.now(), 'score': 90},
    },
    {
      1: {'time': DateTime.now(), 'score': 86},
    },
    {
      2: {'time': DateTime.now(), 'score': 70},
    },
    {
      2: {'time': DateTime.now(), 'score': 66},
    },
  ];

  List<Map<String, dynamic>> assessment = [
    {
      "symptom": "22/25",
      "function": "14/40",
      "level": "Nguy cơ trung bình",
      "date": "12/03/2026",
      "time": "09:30",
      "phalen": "Dương tính",
      "reverse_phalen": "Dương tính",
      "durkan": "Dương tính",
    },
    {
      "symptom": "22/25",
      "function": "14/40",
      "level": "Nguy cơ trung bình",
      "date": "12/03/2026",
      "time": "10:30",
      "phalen": "Dương tính",
      "reverse_phalen": "Âm tính",
      "durkan": "Dương tính",
    },
    {
      "symptom": "22/25",
      "function": "14/40",
      "level": "Nguy cơ trung bình",
      "date": "11/03/2026",
      "time": "10:30",
      "phalen": "Dương tính",
      "reverse_phalen": "Dương tính",
      "durkan": "Dương tính",
    },
  ];
  List<Map<String, dynamic>> ncs = [
    {
      'ncs': 'Trung bình',
      'doctor_diagnose': 'Hội chứng ống cổ tay mức độ trung bình',
      'doctor_name': 'BS. Trần Minh Anh',
      'date': '06/01/2026',
      'time': '10:20',
    },
    {
      'ncs': 'Nặng',
      'doctor_diagnose': 'Hội chứng ống cổ tay mức độ nặng',
      'doctor_name': 'BS. Trần Minh Anh',
      'date': '05/01/2026',
      'time': '10:20',
    },
  ];

  @override
  Widget build(BuildContext context) {
    final latestAssessmentAsync = ref.watch(fetchLatestAssessment(1));
    final assessmentsAsync = ref.watch(fetchAssessments(1));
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
                header(),
                SizedBox(height: 10),
                latestAssessmentAsync.when(
                  loading: () =>
                      const Center(child: CircularProgressIndicator()),
                  error: (error, stackTrace) => Text("Lỗi: $error"),
                  data: (latest) => selfAssessment(latest),
                ),
                SizedBox(height: 10),
                ncsAssessment(),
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

  Widget header() {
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
                        assessment.length.toString(),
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
                        getLatestAssessmentDate(),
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
                      Text("NCS", style: TextStyle(fontSize: 11)),
                      SizedBox(height: 1),
                      Text(
                        ncs.length.toString(),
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

  Widget ncsAssessment() {
    final latest = getLatestNsc();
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
                  "NCS & Kết luận bác sĩ",
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF068A97),
                  ),
                ),
              ),
              Spacer(),
              if (ncs.isNotEmpty)
                Row(
                  children: [
                    Icon(Icons.calendar_month, color: Colors.grey, size: 16),
                    SizedBox(width: 4),
                    Text(
                      "${getLatestNscDate()} ${getLatestNscTime()}",
                      style: TextStyle(color: Colors.grey, fontSize: 12),
                    ),
                  ],
                ),
            ],
          ),

          SizedBox(height: 10),

          if (assessment.isEmpty)
            Column(
              children: [
                Image.asset("assets/images/result.png"),
                Text(
                  "Bạn chưa có đánh giá nào !",
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.grey,
                  ),
                ),
              ],
            )
          else
            Column(
              children: [
                Row(
                  children: [
                    Container(
                      padding: EdgeInsets.all(5),
                      decoration: BoxDecoration(
                        color: const Color(0xFFDDF1F3),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.monitor_heart_outlined,
                        color: const Color(0xFF068A97),
                        size: 20,
                      ),
                    ),
                    SizedBox(width: 6),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text("Kết quả NCS", style: TextStyle(fontSize: 12.5)),
                          SizedBox(height: 1),
                          Text(
                            latest!["ncs"],
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: const Color(0xFF068A97),
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                Container(
                  margin: EdgeInsets.symmetric(vertical: 6),
                  width: double.infinity,
                  height: 1,
                  decoration: BoxDecoration(color: Colors.grey.shade300),
                ),

                Row(
                  children: [
                    Container(
                      padding: EdgeInsets.all(5),
                      decoration: BoxDecoration(
                        color: const Color(0xFFDDF1F3),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.person_outline,
                        color: const Color(0xFF068A97),
                        size: 20,
                      ),
                    ),
                    SizedBox(width: 6),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Kết luận bác sĩ",
                            style: TextStyle(fontSize: 12.5),
                          ),
                          SizedBox(height: 1),
                          Text(
                            latest["doctor_diagnose"],
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: const Color(0xFF068A97),
                              fontSize: 13,
                            ),
                          ),
                          Text(
                            latest["doctor_name"],
                            style: TextStyle(fontSize: 12, color: Colors.grey),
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
          MaterialPageRoute(builder: (context) => DetailAssessmentPage(id: latest.id??0,)),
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
                    color: const Color(0xFFDDF1F3),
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
                if (assessment.isNotEmpty)
                  Row(
                    children: [
                      Icon(Icons.calendar_month, color: Colors.grey, size: 16),
                      SizedBox(width: 4),
                      Text(
                        "${getLatestAssessmentDate()} ${getLatestAssessmentTime()}",
                        style: TextStyle(color: Colors.grey, fontSize: 12),
                      ),
                    ],
                  ),
              ],
            ),

            SizedBox(height: 10),

            if (assessment.isEmpty)
              Column(
                children: [
                  Image.asset("assets/images/result.png"),
                  Text(
                    "Bạn chưa có đánh giá nào !",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.grey,
                    ),
                  ),
                ],
              )
            else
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
                                color: phalenStatus == "Âm tính"
                                    ? Colors.green
                                    : Colors.red,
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
                                color: tinelStatus == "Âm tính"
                                    ? Colors.green
                                    : Colors.red,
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
                                color: durkanStatus == "Âm tính"
                                    ? Colors.green
                                    : Colors.red,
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

  DateTime parseAssessmentDateTime(Map<String, dynamic> item) {
    final dateParts = item["date"].toString().split("/");
    final timeParts = item["time"].toString().split(":");

    final day = int.parse(dateParts[0]);
    final month = int.parse(dateParts[1]);
    final year = int.parse(dateParts[2]);

    final hour = int.parse(timeParts[0]);
    final minute = int.parse(timeParts[1]);
    return DateTime(year, month, day, hour, minute);
  }

  DateTime parseNscDateTime(Map<String, dynamic> item) {
    final dateParts = item["date"].toString().split("/");
    final timeParts = item["time"].toString().split(":");

    final day = int.parse(dateParts[0]);
    final month = int.parse(dateParts[1]);
    final year = int.parse(dateParts[2]);

    final hour = int.parse(timeParts[0]);
    final minute = int.parse(timeParts[1]);

    return DateTime(year, month, day, hour, minute);
  }

  Map<String, dynamic>? getLatestAssessment() {
    if (assessment.isEmpty) return null;

    return assessment.reduce((a, b) {
      final dateA = parseAssessmentDateTime(a);
      final dateB = parseAssessmentDateTime(b);

      return dateB.isAfter(dateA) ? b : a;
    });
  }

  Map<String, dynamic>? getLatestNsc() {
    if (ncs.isEmpty) return null;

    return ncs.reduce((a, b) {
      final dateA = parseNscDateTime(a);
      final dateB = parseNscDateTime(b);

      return dateB.isAfter(dateA) ? b : a;
    });
  }

  String getLatestAssessmentTime() {
    final latest = getLatestAssessment();

    if (latest == null) return "";

    return latest["time"].toString();
  }

  String getLatestAssessmentDate() {
    final latest = getLatestAssessment();

    if (latest == null) return "Chưa có";

    return latest["date"].toString();
  }

  String getLatestNscTime() {
    final latest = getLatestNsc();

    if (latest == null) return "";

    return latest["time"].toString();
  }

  String getLatestNscDate() {
    final latest = getLatestNsc();

    if (latest == null) return "Chưa có";

    return latest["date"].toString();
  }
}
