import 'package:cts_frontend_user/models/exercise.dart';
import 'package:cts_frontend_user/services/exercise_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final exerciseServiceProvider = Provider<ExerciseService>((ref)=>ExerciseService());

final fetchExercises = FutureProvider<List<Exercise>>((ref) async{
  return ref.read(exerciseServiceProvider).getExercises();
});
final fetchRelatedExercises =
    FutureProvider.family<List<Exercise>, String>((ref, level) async {
  return ref.read(exerciseServiceProvider).getRelatedExercises(level);
});