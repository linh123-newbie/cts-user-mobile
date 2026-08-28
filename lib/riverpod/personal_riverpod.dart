import 'package:cts_frontend_user/models/personal_info.dart';
import 'package:cts_frontend_user/services/user_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final userServiceProvider = Provider<UserService>((ref)=>UserService());

final fetchPersonalInfo = FutureProvider.family<PersonalInfo, int>((ref, userId) async{
  return ref.read(userServiceProvider).getPersonalInfo(userId);
});