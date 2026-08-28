import 'package:cts_frontend_user/models/clinical_record_result.dart';
import 'package:cts_frontend_user/models/detail_assessment.dart';
import 'package:cts_frontend_user/models/latest_assessment.dart';
import 'package:cts_frontend_user/models/result.dart';
import 'package:cts_frontend_user/services/result_assessment_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final resultAssessmentProvider = Provider<ResultAssessmentService>((ref)=>ResultAssessmentService());

final fetchResultAssessment = FutureProvider.family<LatestAssessment, int>((ref, userId) async{
  return ref.read(resultAssessmentProvider).getlatestAssessment(userId);
});

final fetchResultAssessments = FutureProvider.family<List<LatestAssessment>, int>((ref, userId) async{
  return ref.read(resultAssessmentProvider).getlatestAssessments(userId);
});

final fetchLatestAssessment = FutureProvider.family<LatestAssessment, int>((ref, userId) async{
  return ref.read(resultAssessmentProvider).getAssessment(userId);
});

final fetchAssessments = FutureProvider.family<List<LatestAssessment>, int>((ref, userId) async{
  return ref.read(resultAssessmentProvider).getAssessments(userId);
});
final fetchTimeAssessments = FutureProvider.family<List<LatestAssessment>, int>((ref, userId) async{
  return ref.read(resultAssessmentProvider).getTimeAssessments(userId);
});

final fetchClinicalRecordResult = FutureProvider.family<ClinicalRecordResult, int>((ref, userId) async{
  return ref.read(resultAssessmentProvider).getClinicalRecordResult(userId);
});

final fetchDetailAssessment = FutureProvider.family<DetailAssessment, (int, int)>((ref, tuple) async{
  final (userId, assessmentId) = tuple;
  return ref.read(resultAssessmentProvider).getDetailAssessment(userId, assessmentId);
});

final fetchResult = FutureProvider.family<DetailAssessment, (int, int)>((ref, tuple) async{
  final (userId, assessmentId) = tuple;
  return ref.read(resultAssessmentProvider).getDetailAssessment(userId, assessmentId);
});

final fetchFinalResult = FutureProvider.family<Result, int>(
  (ref, selfAssessmentId) async {
    return ref
        .read(resultAssessmentProvider)
        .result(selfAssessmentId: selfAssessmentId);
  },
);