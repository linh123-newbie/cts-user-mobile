import 'package:cts_frontend_user/screens/all_assessment_page.dart';
import 'package:cts_frontend_user/screens/appointment_page.dart';
import 'package:cts_frontend_user/screens/login_page.dart';
import 'package:cts_frontend_user/screens/personal_info_page.dart';
import 'package:cts_frontend_user/services/google_auth_service.dart';
import 'package:flutter/material.dart';

class UserPage extends StatefulWidget {
  const UserPage({super.key});

  @override
  State<UserPage> createState() => _UserPageState();
}

class _UserPageState extends State<UserPage> {
  Map<String, dynamic> info = {
    "name": "Linh Nguyễn",
    "address": "Tổ 16, ấp Tân Thuận, xã Tân Quới, tỉnh Vĩnh Long",
  };

  final googleAuthService = GoogleAuthService();
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFF6F8FC),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // header(),
              infoSetting(),
              logout(),
            ],
          ),
        ),
      ),
    );
  }

  Widget logout() {
    return InkWell(
      onTap: () async {
        await googleAuthService.logout();

        if (!context.mounted) return;

        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (_) => const LoginPage()),
          (route) => false,
        );
      },
      child: Container(
        padding: EdgeInsets.all(8),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.redAccent),
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.logout, color: Colors.redAccent),
            SizedBox(width: 8),
            Text(
              "Đăng xuất",
              style: TextStyle(
                color: Colors.redAccent,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget header() {
    return frame(
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            info["name"],
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
          ),
          SizedBox(height: 2),
          Text(info["address"], style: TextStyle(fontSize: 13)),
        ],
      ),
    );
  }

  Widget infoSetting() {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(8),
          child: Row(
            children: [
              Icon(Icons.settings_outlined),
              SizedBox(width: 12),
              Expanded(
                child: Text(
                  "Cài đặt cá nhân",
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
        ),

        frame(
          Column(
            children: [
              InkWell(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => PersonalInfoPage()),
                  );
                },
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.blue.shade50,
                          ),
                          child: Icon(
                            Icons.person,
                            color: Colors.blue,
                            size: 20,
                          ),
                        ),
                        SizedBox(width: 6),
                        Text(
                          "Thông tin cá nhân",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                    Icon(Icons.chevron_right, size: 20),
                  ],
                ),
              ),
              Container(
                margin: EdgeInsets.symmetric(vertical: 8),
                width: double.infinity,
                height: 1,
                decoration: BoxDecoration(color: Colors.grey.shade100),
              ),
              InkWell(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => AllAssessmentPage(),
                    ),
                  );
                },
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: const Color.fromARGB(255, 243, 241, 221),
                          ),
                          child: Icon(
                            Icons.calendar_month_outlined,
                            color: Colors.black,
                            size: 20,
                          ),
                        ),
                        SizedBox(width: 6),
                        Text(
                          "Kết quả đánh giá",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                    Icon(Icons.chevron_right, size: 20),
                  ],
                ),
              ),
              Container(
                margin: EdgeInsets.symmetric(vertical: 8),
                width: double.infinity,
                height: 1,
                decoration: BoxDecoration(color: Colors.grey.shade100),
              ),
              InkWell(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => AppointmentPage()),
                  );
                },
                child: Row(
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
                          child: Icon(
                            Icons.calendar_month_outlined,
                            color: const Color(0xFF068A97),
                            size: 20,
                          ),
                        ),
                        SizedBox(width: 6),
                        Text(
                          "Đặt lịch khám",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                    Icon(Icons.chevron_right, size: 20),
                  ],
                ),
              ),
            ],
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
