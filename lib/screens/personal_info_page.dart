import 'package:cts_frontend_user/models/personal_info.dart';
import 'package:cts_frontend_user/riverpod/personal_riverpod.dart';
import 'package:cts_frontend_user/services/session_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class PersonalInfoPage extends ConsumerStatefulWidget {
  const PersonalInfoPage({super.key});

  @override
  ConsumerState<PersonalInfoPage> createState() => _PersonalInfoPageState();
}

class _PersonalInfoPageState extends ConsumerState<PersonalInfoPage> {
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

    final personalInfoAsync = ref.watch(fetchPersonalInfo(userId!));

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
        child: personalInfoAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),

          error: (error, stackTrace) => Center(child: Text("Lỗi: $error")),

          data: (info) {
            return SingleChildScrollView(
              padding: const EdgeInsets.all(12),
              child: Column(children: [basicInfo(info)]),
            );
          },
        ),
      ),
    );
  }

  Widget basicInfo(PersonalInfo info) {
    return frame(
      Column(
        children: [
          section(Icons.perm_identity, "Mã", info.id.toString()),
          Container(
            margin: EdgeInsets.symmetric(vertical: 8),
            width: double.infinity,
            height: 1,
            decoration: BoxDecoration(color: Colors.grey.shade100),
          ),
          section(Icons.person_outline, "Họ và tên", info.name),
          Container(
            margin: EdgeInsets.symmetric(vertical: 8),
            width: double.infinity,
            height: 1,
            decoration: BoxDecoration(color: Colors.grey.shade100),
          ),
          section(
            Icons.calendar_today_outlined,
            "Ngày sinh",
            info.dateBirth ?? "",
          ),
          Container(
            margin: EdgeInsets.symmetric(vertical: 8),
            width: double.infinity,
            height: 1,
            decoration: BoxDecoration(color: Colors.grey.shade100),
          ),
          section(
            Icons.female_outlined,
            "Giới tính",
            info.gender != null
                ? info.gender == 1
                      ? "Nữ"
                      : "Name"
                : "",
          ),
          Container(
            margin: EdgeInsets.symmetric(vertical: 8),
            width: double.infinity,
            height: 1,
            decoration: BoxDecoration(color: Colors.grey.shade100),
          ),
          section(Icons.phone_outlined, "Số điện thoại", info.phone ?? ""),
          Container(
            margin: EdgeInsets.symmetric(vertical: 8),
            width: double.infinity,
            height: 1,
            decoration: BoxDecoration(color: Colors.grey.shade100),
          ),
          section(
            Icons.medical_services_outlined,
            "Cân nặng",
            info.weight.toString(),
          ),
          Container(
            margin: EdgeInsets.symmetric(vertical: 8),
            width: double.infinity,
            height: 1,
            decoration: BoxDecoration(color: Colors.grey.shade100),
          ),
          section(
            Icons.medical_services_outlined,
            "Địa chỉ",
            info.address.toString(),
          ),
        ],
      ),
    );
  }

  Widget section(IconData icon, String title, String text) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Row(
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
        ),
        Expanded(
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: Colors.grey.shade700,
            ),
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
