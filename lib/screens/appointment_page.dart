import 'package:cts_frontend_user/screens/main_page.dart';
import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';

class AppointmentPage extends StatefulWidget {
  const AppointmentPage({super.key});

  @override
  State<AppointmentPage> createState() => _AppointmentPageState();
}

class _AppointmentPageState extends State<AppointmentPage> {
  int currentStep = 0;
  final reasonText = TextEditingController();
  bool get isFirstStep => currentStep == 0;
  bool get isLastStep => currentStep == steps().length - 1;
  int chooseDoctorIndex = -1;
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;
  String? selectedTime;

  List<Map<String, dynamic>> appointments = [
    {"date": "06/06/2026", "time": "8:30"},
    {"date": "07/06/2026", "time": "8:30"},
  ];

  List<Map<String, dynamic>> doctors = [
    {"id": 1, "name": "Nguyễn Minh Đức", "phone": "0123456789"},
    {"id": 2, "name": "Nguyễn Minh Đăng", "phone": "0123456789"},
    {"id": 3, "name": "Châu Hoàng Nam", "phone": "0123456789"},
  ];

  List<String> times = [
    "8:00",
    "8:30",
    "9:00",
    "9:30",
    "10:00",
    "10:30",
    "13:30",
    "14:00",
    "14:30",
    "15:00",
    "15:30",
    "16:00",
  ];

  String formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, "0");
    final month = date.month.toString().padLeft(2, "0");
    final year = date.year.toString();

    return "$day/$month/$year";
  }

  bool isBookedTime(String time) {
    if (_selectedDay == null) return false;

    final selectedDate = formatDate(_selectedDay!);

    return appointments.any((appointment) {
      return appointment["date"] == selectedDate && appointment["time"] == time;
    });
  }

  List<Step> steps() => [
    Step(
      state: currentStep > 0 ? StepState.complete : StepState.indexed,
      isActive: currentStep >= 0,
      title: Text("Lý do"),
      content: Column(children: [reason()]),
    ),
    Step(
      state: currentStep > 1 ? StepState.complete : StepState.indexed,
      isActive: currentStep >= 1,
      title: Text("Chọn bác sĩ"),
      content: Column(children: [chooseDoctor()]),
    ),
    Step(
      state: currentStep > 2 ? StepState.complete : StepState.indexed,
      isActive: currentStep >= 2,
      title: Text("Chọn thời gian"),
      content: chooseSchedule(),
    ),
    Step(
      state: currentStep > 3 ? StepState.complete : StepState.indexed,
      isActive: currentStep >= 3,
      title: Text("Xác nhận"),
      content: Column(children: [confirm()]),
    ),
  ];

  void continueStep() {
    // Step 0: kiểm tra lý do
    // if (currentStep == 0 && reasonText.text.trim().isEmpty) {
    //   showMessage("Vui lòng nhập lý do khám");
    //   return;
    // }

    // Step 1: kiểm tra đã chọn bác sĩ chưa
    if (currentStep == 1 && chooseDoctorIndex == -1) {
      showMessage("Vui lòng chọn bác sĩ");
      return;
    }

    // Step 2: kiểm tra đã chọn ngày và giờ chưa
    if (currentStep == 2 && (_selectedDay == null || selectedTime == null)) {
      showMessage("Vui lòng chọn ngày và giờ khám");
      return;
    }

    // Step cuối: xác nhận
    if (isLastStep) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            "Đặt lịch khám thành công",
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          ),
          behavior: SnackBarBehavior.floating,
          backgroundColor: const Color(0xFF068A97),
        ),
      );
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (context) => const MainPage(initialIndex: 3),
        ),
        (route) => false,
      );
    } else {
      setState(() {
        currentStep++;
      });
    }
  }

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        behavior: SnackBarBehavior.floating,
        backgroundColor: Colors.redAccent,
      ),
    );
  }

  void stepCancel() {
    if (isFirstStep) {
    } else {
      setState(() {
        currentStep--;
      });
    }
  }

  Map<String, dynamic>? get selectedDoctor {
    try {
      return doctors.firstWhere((doctor) => doctor["id"] == chooseDoctorIndex);
    } catch (_) {
      return null;
    }
  }

  String formatVietnameseDate(DateTime? date) {
    if (date == null) return "Chưa chọn ngày";

    final weekdays = [
      "",
      "Thứ Hai",
      "Thứ Ba",
      "Thứ Tư",
      "Thứ Năm",
      "Thứ Sáu",
      "Thứ Bảy",
      "Chủ Nhật",
    ];

    final dayName = weekdays[date.weekday];
    final day = date.day.toString().padLeft(2, "0");
    final month = date.month.toString().padLeft(2, "0");
    final year = date.year;

    return "$dayName, $day/$month/$year";
  }

  @override
  void dispose() {
    reasonText.clear();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: Text(
          "Đặt lịch khám",
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
      ),
      body: Stepper(
        stepIconBuilder: (stepIndex, stepState) {
          final bool isActive = stepIndex <= currentStep;

          return Container(
            width: 28,
            height: 28,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: isActive ? const Color(0xFF068A97) : Colors.grey.shade300,
              shape: BoxShape.circle,
            ),
            child: Text(
              "${stepIndex + 1}",
              style: TextStyle(
                color: isActive ? Colors.white : Colors.black54,
                fontWeight: FontWeight.bold,
                fontSize: 13,
              ),
            ),
          );
        },
        connectorThickness: 7,
        // connectorColor: WidgetStateProperty.resolveWith<Color>((states) {
        //   return Colors.blue; // màu line connect
        // }),
        type: StepperType.horizontal,
        currentStep: currentStep,
        onStepContinue: continueStep,
        onStepCancel: stepCancel,
        onStepTapped: (step) {
          if (step <= currentStep) {
            setState(() {
              currentStep = step;
            });
          }
        },
        steps: steps().asMap().entries.map((entry) {
          final int index = entry.key;
          final Step step = entry.value;

          return Step(
            isActive: step.isActive,
            state: currentStep > index ? StepState.complete : StepState.indexed,

            // Ẩn title trên horizontal stepper
            title: const SizedBox.shrink(),

            // Lấy title từ list steps() đưa xuống label
            label: DefaultTextStyle(
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 13,
                color: Colors.black,
              ),
              child: step.title,
            ),

            // Dùng content từ list steps()
            content: step.content,
          );
        }).toList(),
        controlsBuilder: (context, details) {
          return Padding(
            padding: EdgeInsets.all(8),
            child: Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF068A97),
                      foregroundColor: Colors.white,
                    ),
                    onPressed: details.onStepContinue,
                    child: Text(
                      isLastStep ? "Xác nhận" : "Tiếp tục",
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: isFirstStep ? null : details.onStepCancel,
                    child: Text(
                      "Trở lại",
                      style: TextStyle(
                        color: isFirstStep
                            ? Colors.grey
                            : const Color(0xFF068A97),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget confirm() {
    final doctor = selectedDoctor;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        confirmItem(
          icon: Icons.calendar_month_outlined,
          title: "Thời gian",
          content:
              "${formatVietnameseDate(_selectedDay)} - ${selectedTime ?? "Chưa chọn giờ"}",
        ),
        const SizedBox(height: 14),
        confirmItem(
          icon: Icons.person_outline,
          title: "Bác sĩ",
          content: doctor == null
              ? "Chưa chọn bác sĩ"
              : "BS. ${doctor["name"]}",
        ),
        const SizedBox(height: 14),
        confirmItem(
          icon: Icons.location_on_outlined,
          title: "Địa điểm",
          content:
              "Bệnh viện Chấn thương Chỉnh hình TPHCM\n929 Trần Hưng Đạo, P.1, Q.5, TPHCM",
        ),
      ],
    );
  }

  Widget confirmItem({
    required IconData icon,
    required String title,
    required String content,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: const Color(0xFF2563EB), size: 18),
        const SizedBox(width: 8),
        SizedBox(
          width: 70,
          child: Text(
            title,
            style: const TextStyle(fontSize: 13, color: Colors.black87),
          ),
        ),
        Expanded(
          child: Text(
            content,
            style: const TextStyle(
              fontSize: 13,
              color: Colors.black,
              fontWeight: FontWeight.w500,
              height: 1.4,
            ),
          ),
        ),
      ],
    );
  }

  Widget chooseSchedule() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text("1. Chọn ngày", style: TextStyle(fontWeight: FontWeight.bold)),
        TableCalendar(
          focusedDay: _focusedDay,
          firstDay: DateTime.now(),
          lastDay: DateTime.now().add(const Duration(days: 60)),
          selectedDayPredicate: (day) {
            return isSameDay(_selectedDay, day);
          },
          onDaySelected: (selected, focused) {
            setState(() {
              _selectedDay = selected;
              _focusedDay = focused;
              selectedTime = null;
            });
          },
          headerStyle: const HeaderStyle(formatButtonVisible: false),
          onPageChanged: (focused) {
            _focusedDay = focused;
          },
        ),
        Text("2. Chọn giờ", style: TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: times.map((time) {
            final bool isSelected = selectedTime == time;
            final bool isBooked = isBookedTime(time);

            return InkWell(
              onTap: isBooked || _selectedDay == null
                  ? null
                  : () {
                      setState(() {
                        selectedTime = time;
                      });
                    },
              borderRadius: BorderRadius.circular(8),
              child: Container(
                width: 70,
                height: 34,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: isBooked
                      ? Colors.grey.shade200
                      : isSelected
                      ? const Color(0xFF068A97)
                      : Colors.white,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: isBooked
                        ? Colors.grey.shade300
                        : isSelected
                        ? const Color(0xFF068A97)
                        : Colors.grey.shade300,
                  ),
                ),
                child: Text(
                  time,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: isBooked
                        ? Colors.grey
                        : isSelected
                        ? Colors.white
                        : Colors.black,
                  ),
                ),
              ),
            );
          }).toList(),
        ),
        SizedBox(height: 10),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: const Color(0xFFEFF8FF),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: const Color(0xFFBDE3FF), width: 1),
          ),
          child: const Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Icon(Icons.info_outline, color: Color(0xFF1E88E5), size: 18),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  "Vui lòng đến trước 15 phút để làm thủ tục.",
                  style: TextStyle(color: Color(0xFF4A4A4A), fontSize: 13),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget chooseDoctor() {
    return Column(
      children: doctors.map((doctor) {
        bool isChooseDoctor = chooseDoctorIndex == doctor["id"];
        return InkWell(
          onTap: () {
            setState(() {
              chooseDoctorIndex = doctor["id"];
            });
          },
          child: Container(
            margin: EdgeInsets.only(bottom: 8),
            padding: EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: isChooseDoctor ? const Color(0xFF068A97) : Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey.shade300),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,

              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.badge,
                          color: isChooseDoctor
                              ? Colors.white
                              : Colors.grey.shade600,
                          size: 20,
                        ),
                        SizedBox(width: 5),
                        Text(
                          doctor["name"],
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: isChooseDoctor ? Colors.white : Colors.black,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 6),
                    Row(
                      children: [
                        Icon(
                          Icons.phone,
                          color: isChooseDoctor
                              ? Colors.white
                              : Colors.grey.shade600,
                          size: 20,
                        ),
                        SizedBox(width: 5),
                        Text(
                          doctor["phone"],
                          style: TextStyle(
                            fontSize: 13,
                            color: isChooseDoctor ? Colors.white : Colors.black,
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
      }).toList(),
    );
  }

  Widget reason() {
    return TextFormField(
      controller: reasonText,
      maxLines: 5,
      decoration: InputDecoration(
        hintText: "Ghi lý do khám",
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.grey, width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.blue, width: 2),
        ),
        contentPadding: const EdgeInsets.all(16),
      ),
    );
  }
}
