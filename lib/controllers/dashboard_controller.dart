// ignore_for_file: avoid_print

import 'package:get/get.dart';
import 'package:location_visit_tracker/models/summary_model.dart';
import 'package:location_visit_tracker/services/visit_service.dart';

class DashboardController extends GetxController {
  final visitService = VisitService();

  final RxInt totalVisits = RxInt(0);
  final RxInt completedVisits = RxInt(0);
  final RxInt pendingVisits = RxInt(0);
  final RxDouble totalDistance = RxDouble(0.0);
  final RxString totalWorkingTime = RxString('0h 0m');
  final Rx<SummaryModel?> daySummary = Rx<SummaryModel?>(null);
  final RxBool isLoading = RxBool(false);

  @override
  void onInit() {
    super.onInit();
    loadDashboardData();
  }

  Future<void> loadDashboardData() async {
    try {
      isLoading.value = true;

      // Simulate API delay
      await Future.delayed(const Duration(milliseconds: 500));

      // Calculate today's summary
      final summary = visitService.calculateTodaySummary();
      daySummary.value = summary;

      totalVisits.value = summary.totalVisits;
      completedVisits.value = summary.completedVisits;
      pendingVisits.value = summary.pendingVisits;
      totalDistance.value = summary.totalDistance;
      totalWorkingTime.value = summary.totalWorkingHours;
    } catch (e) {
      print('Dashboard load error: $e');
    } finally {
      isLoading.value = false;
    }
  }

  int getPendingVisitsCount() {
    return pendingVisits.value;
  }

  double getCompletionPercentage() {
    if (totalVisits.value == 0) return 0;
    return (completedVisits.value / totalVisits.value) * 100;
  }

  String getFormattedStatistics() {
    return 'Today: $totalVisits visits | Completed: $completedVisits | Pending: $pendingVisits';
  }
}
