import 'package:cts_frontend_user/models/physical_test.dart';
import 'package:cts_frontend_user/models/self_assessment.dart';
import 'package:cts_frontend_user/models/symptom_area.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class SelfAssessmentNotifier extends StateNotifier<SelfAssessment> {
  SelfAssessmentNotifier()
    : super(
        SelfAssessment(
          symptomAreas: [],
          bctqAnswerIds: [],
          physicalDetails: [],
        ),
      );
  List<int> _symptomAnswerIds = [];
  List<int> _functionAnswerIds = [];

  void saveSymptomAreas(List<SymptomArea> areas) {
    state = SelfAssessment(
      symptomAreas: areas,
      bctqAnswerIds: state.bctqAnswerIds,
      physicalDetails: state.physicalDetails,
    );
  }

  //   void addSymptomAreas(List<SymptomArea> areas) {
  //   state = SelfAssessment(
  //     symptomAreas: [
  //       ...state.symptomAreas,
  //       ...areas,
  //     ],
  //     bctqAnswerIds: state.bctqAnswerIds,
  //     physicalDetails: state.physicalDetails,
  //   );
  // }

  void saveSymptomAreasByHand({
    required int hand,
    required List<SymptomArea> areas,
  }) {
    state = SelfAssessment(
      symptomAreas: [
        ...state.symptomAreas.where((item) => item.hand != hand),
        ...areas,
      ],
      bctqAnswerIds: state.bctqAnswerIds,
      physicalDetails: state.physicalDetails,
    );
  }

  void saveSymptomAnswers(Map<int, int> selectedAnswers) {
    _symptomAnswerIds = selectedAnswers.values.toList();

    state = SelfAssessment(
      symptomAreas: state.symptomAreas,
      bctqAnswerIds: [..._symptomAnswerIds, ..._functionAnswerIds],
      physicalDetails: state.physicalDetails,
    );
  }

  void saveFunctionAnswers(Map<int, int> selectedAnswers) {
    _functionAnswerIds = selectedAnswers.values.toList();

    state = SelfAssessment(
      symptomAreas: state.symptomAreas,
      bctqAnswerIds: [..._symptomAnswerIds, ..._functionAnswerIds],
      physicalDetails: state.physicalDetails,
    );
  }

  void savePhysicalDetails(Map<int, bool> results) {
    final physicalDetails = results.entries.map((entry) {
      return PhysicalTest(physicalTestId: entry.key, isPositive: entry.value);
    }).toList();

    state = SelfAssessment(
      symptomAreas: state.symptomAreas,
      bctqAnswerIds: state.bctqAnswerIds,
      physicalDetails: physicalDetails,
    );
  }

  void reset() {
    _symptomAnswerIds = [];
    _functionAnswerIds = [];

    state = SelfAssessment(
      symptomAreas: [],
      bctqAnswerIds: [],
      physicalDetails: [],
    );
  }
}

final selfAssessmentProvider =
    StateNotifierProvider<SelfAssessmentNotifier, SelfAssessment>((ref) {
      return SelfAssessmentNotifier();
    });
