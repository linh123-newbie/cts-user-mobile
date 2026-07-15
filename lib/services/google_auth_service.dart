import 'dart:convert';

import 'package:cts_frontend_user/services/session_service.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:http/http.dart' as http;

class GoogleAuthService {
  static const String webClientId =
      '1001009415386-vghungiftrsb7fhbehvhgb9fsbtqnrlh.apps.googleusercontent.com';

  static const String backendUrl =
      'https://backend.dangkhoa3ln.com/api/Auth/google-login';

  final GoogleSignIn _googleSignIn = GoogleSignIn.instance;
  final SessionService _sessionService = SessionService();

  Future<void> init() async {
    await _googleSignIn.initialize(serverClientId: webClientId);
  }

  Future<Map<String, dynamic>> loginWithGoogle() async {
    final GoogleSignInAccount account = await _googleSignIn.authenticate();

    final String? idToken = account.authentication.idToken;

    if (idToken == null || idToken.isEmpty) {
      throw Exception('Không lấy được Google idToken');
    }

    final response = await http.post(
      Uri.parse(backendUrl),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'idToken': idToken}),
    );

    if (response.statusCode != 200) {
      throw Exception(
        'Backend login failed: ${response.statusCode} ${response.body}',
      );
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;

    await _sessionService.saveUser(data);

    return data;
  }

  Future<void> logout() async {
    await _googleSignIn.signOut();
    await _sessionService.clearSession();
  }
}
