import 'package:cts_frontend_user/screens/login_page.dart';
import 'package:cts_frontend_user/screens/main_page.dart';
import 'package:cts_frontend_user/services/google_auth_service.dart';
import 'package:cts_frontend_user/services/session_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final googleAuthService = GoogleAuthService();
final sessionService = SessionService();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await googleAuthService.init();
  final isLoggedIn = await sessionService.isLoggedIn();

  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Color(0xFFF6F8FC),
      statusBarIconBrightness: Brightness.dark,
      statusBarBrightness: Brightness.light,
    ),
  );
  runApp(ProviderScope(child: MyApp(isLoggedIn: isLoggedIn)));
}

class MyApp extends StatelessWidget {
  final bool isLoggedIn;
  const MyApp({super.key, required this.isLoggedIn});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Flutter Demo',
      theme: ThemeData(),
      home: isLoggedIn ? const MainPage() : const LoginPage(),
    );
  }
}
