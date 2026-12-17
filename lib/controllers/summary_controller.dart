// ignore_for_file: avoid_print

import 'package:get/get.dart';
import 'package:location_visit_tracker/models/summary_model.dart';
import 'package:location_visit_tracker/services/visit_service.dart';

enum SummaryPeriod { daily, weekly, monthly }

class SummaryController extends GetxController {
  final visitService = VisitService();

  final Rx<SummaryModel?> currentSummary = Rx<SummaryModel?>(null);
  final Rx<SummaryPeriod> currentPeriod = Rx<SummaryPeriod>(
    SummaryPeriod.daily,
  );
  final RxBool isLoading = RxBool(false);
  final RxList<SummaryModel> summaryHistory = RxList<SummaryModel>();

  @override
  void onInit() {
    super.onInit();
    loadSummary();
    ever(currentPeriod, (_) => loadSummary());
  }

  Future<void> loadSummary() async {
    try {
      isLoading.value = true;
      await Future.delayed(const Duration(milliseconds: 300));

      final summary = switch (currentPeriod.value) {
        SummaryPeriod.daily => visitService.calculateTodaySummary(),
        SummaryPeriod.weekly => visitService.calculateWeeklySummary(),
        SummaryPeriod.monthly => visitService.calculateMonthlySummary(),
      };

      currentSummary.value = summary;
    } catch (e) {
      print('Load summary error: $e');
    } finally {
      isLoading.value = false;
    }
  }

  void setPeriod(SummaryPeriod period) {
    currentPeriod.value = period;
  }

  String getPeriodLabel() {
    switch (currentPeriod.value) {
      case SummaryPeriod.daily:
        return 'Daily Summary';
      case SummaryPeriod.weekly:
        return 'Weekly Summary';
      case SummaryPeriod.monthly:
        return 'Monthly Summary';
    }
  }

  double getCompletionRate() {
    if (currentSummary.value == null) return 0;
    final summary = currentSummary.value!;
    if (summary.totalVisits == 0) return 0;
    return (summary.completedVisits / summary.totalVisits) * 100;
  }

  String getAverageVisitDurationFormatted() {
    if (currentSummary.value == null) return '0m';
    final avgMinutes = currentSummary.value!.averageVisitDuration.toInt();
    return '${avgMinutes}m';
  }

  int getTotalVisits() {
    return currentSummary.value?.totalVisits ?? 0;
  }

  int getCompletedVisits() {
    return currentSummary.value?.completedVisits ?? 0;
  }

  int getPendingVisits() {
    return currentSummary.value?.pendingVisits ?? 0;
  }

  int getCancelledVisits() {
    return currentSummary.value?.cancelledVisits ?? 0;
  }

  String getTotalWorkingHours() {
    return currentSummary.value?.totalWorkingHours ?? '0h 0m';
  }

  String getTotalVisitDuration() {
    return currentSummary.value?.totalVisitDuration ?? '0h 0m';
  }

  double getTotalDistance() {
    return currentSummary.value?.totalDistance ?? 0.0;
  }

  String getFormattedTotalDistance() {
    final distance = getTotalDistance();
    return '${distance.toStringAsFixed(2)} km';
  }
}
