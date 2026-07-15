import 'package:flutter/material.dart';

class PersonalInfoPage extends StatefulWidget {
  const PersonalInfoPage({super.key});

  @override
  State<PersonalInfoPage> createState() => _PersonalInfoPageState();
}

class _PersonalInfoPageState extends State<PersonalInfoPage> {
  Map<String, dynamic> info = {
    "name": "Linh Nguyễn",
    "address": "Tổ 16, ấp Tân Thuận, xã Tân Quới, tỉnh Vĩnh Long",
    "hand": "Tay phải",
    "gender": "Nữ",
    "date_of_birth": "02/01/2004",
    "phone": "0936264527",
    "weight": 50,
    "occupation": "Nhân viên văn phòng",
  };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F8FC),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF6F8FC),
        title: Text(
          "Thông tin cá nhân",
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            children: [
              // header(),
              basicInfo(),
              SizedBox(height: 10),
              healthInfo(),
            ],
          ),
        ),
      ),
    );
  }

  Widget healthInfo() {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(8),
          child: Row(
            children: [
              Icon(Icons.monitor_heart_outlined),
              SizedBox(width: 12),
              Expanded(
                child: Text(
                  "Thông tin sức khoẻ liên quan",
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
        ),

        frame(
          Column(
            children: [
              section(Icons.back_hand_outlined, "Tay thuận", info["hand"]),
              Container(
                margin: EdgeInsets.symmetric(vertical: 8),
                width: double.infinity,
                height: 1,
                decoration: BoxDecoration(color: Colors.grey.shade100),
              ),
              section(Icons.email, "Nghề nghiệp", info["occupation"]),
              Container(
                margin: EdgeInsets.symmetric(vertical: 8),
                width: double.infinity,
                height: 1,
                decoration: BoxDecoration(color: Colors.grey.shade100),
              ),
              section(
                Icons.medical_services_outlined,
                "Cân nặng",
                info["weight"].toString(),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget basicInfo() {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(8),
          child: Row(
            children: [
              Icon(Icons.note_alt_outlined),
              SizedBox(width: 12),
              Expanded(
                child: Text(
                  "Thông tin cơ bản",
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
        ),

        frame(
          Column(
            children: [
              section(Icons.person_outline, "Họ và tên", info["name"]),
              Container(
                margin: EdgeInsets.symmetric(vertical: 8),
                width: double.infinity,
                height: 1,
                decoration: BoxDecoration(color: Colors.grey.shade100),
              ),
              section(
                Icons.calendar_today_outlined,
                "Ngày sinh",
                info["date_of_birth"],
              ),
              Container(
                margin: EdgeInsets.symmetric(vertical: 8),
                width: double.infinity,
                height: 1,
                decoration: BoxDecoration(color: Colors.grey.shade100),
              ),
              section(Icons.female_outlined, "Giới tính", info["gender"]),
              Container(
                margin: EdgeInsets.symmetric(vertical: 8),
                width: double.infinity,
                height: 1,
                decoration: BoxDecoration(color: Colors.grey.shade100),
              ),
              section(Icons.phone_outlined, "Số điện thoại", info["phone"]),
            ],
          ),
        ),
      ],
    );
  }

  Widget section(IconData icon, String title, String text) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Container(
              padding: EdgeInsets.all(4),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFFDDF1F3),
              ),
              child: Icon(icon, color: const Color(0xFF068A97), size: 20),
            ),
            SizedBox(width: 6),
            Text(
              title,
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
            ),
          ],
        ),
        Text(
          text,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.grey.shade700,
          ),
        ),
      ],
    );
  }

  Widget frame(Widget widget) {
    return Container(
      padding: EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: widget,
    );
  }
}
