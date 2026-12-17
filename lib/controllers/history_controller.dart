// ignore_for_file: avoid_print

import 'package:get/get.dart';
import 'package:location_visit_tracker/models/visit_model.dart';
import 'package:location_visit_tracker/controllers/auth_controller.dart';
import 'package:location_visit_tracker/services/visit_service.dart';

enum FilterType { today, weekly, monthly }

class HistoryController extends GetxController {
  final visitService = VisitService();
  final authController = Get.find<AuthController>();

  final RxList<VisitModel> filteredVisits = RxList<VisitModel>();
  final RxList<VisitModel> allVisits = RxList<VisitModel>();
  final Rx<FilterType> currentFilter = Rx<FilterType>(FilterType.today);
  final RxBool isLoading = RxBool(false);
  final RxString searchQuery = RxString('');

  @override
  void onInit() {
    super.onInit();
    loadVisits();
    ever(currentFilter, (_) => _applyFilter());
    ever(searchQuery, (_) => _applyFilter());
  }

  Future<void> loadVisits() async {
    try {
      isLoading.value = true;
      await Future.delayed(const Duration(milliseconds: 300));

      allVisits.value = visitService.getAllVisits();
      _applyFilter();
    } catch (e) {
      print('Load visits error: $e');
    } finally {
      isLoading.value = false;
    }
  }

  void _applyFilter() {
    List<VisitModel> filtered;

    // Apply date filter
    switch (currentFilter.value) {
      case FilterType.today:
        filtered = visitService.getTodayVisits();
        break;
      case FilterType.weekly:
        filtered = visitService.getWeeklyVisits();
        break;
      case FilterType.monthly:
        filtered = visitService.getMonthlyVisits();
        break;
    }

    // Apply search filter
    if (searchQuery.value.isNotEmpty) {
      filtered = filtered
          .where(
            (visit) =>
                visit.clientName.toLowerCase().contains(
                  searchQuery.value.toLowerCase(),
                ) ||
                (visit.purpose?.toLowerCase().contains(
                      searchQuery.value.toLowerCase(),
                    ) ??
                    false),
          )
          .toList();
    }

    // if non-admin, only show visits assigned to the current user
    if (!authController.isAdmin) {
      final currentId = authController.currentUser.value?.id;
      filtered = filtered.where((v) => v.userId == currentId).toList();
    }

    // Sort by date (newest first)
    filtered.sort((a, b) => b.startTime.compareTo(a.startTime));

    filteredVisits.value = filtered;
  }

  void setFilter(FilterType filter) {
    currentFilter.value = filter;
  }

  void setSearchQuery(String query) {
    searchQuery.value = query;
  }

  String getFilterLabel() {
    switch (currentFilter.value) {
      case FilterType.today:
        return 'Today';
      case FilterType.weekly:
        return 'This Week';
      case FilterType.monthly:
        return 'This Month';
    }
  }

  Future<void> deleteVisit(String visitId) async {
    try {
      await visitService.deleteVisit(visitId);
      await loadVisits();

      Get.snackbar(
        'Deleted',
        'Visit removed successfully',
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      print('Delete visit error: $e');
    }
  }

  int getTotalVisitsCount() {
    return filteredVisits.length;
  }

  int getCompletedCount() {
    return filteredVisits
        .where((v) => v.status == VisitStatus.completed)
        .length;
  }

  int getPendingCount() {
    return filteredVisits.where((v) => v.status == VisitStatus.pending).length;
  }

  int getCancelledCount() {
    return filteredVisits
        .where((v) => v.status == VisitStatus.cancelled)
        .length;
  }

  String getStatusBadgeColor(VisitStatus status) {
    switch (status) {
      case VisitStatus.completed:
        return 'green';
      case VisitStatus.pending:
        return 'orange';
      case VisitStatus.cancelled:
        return 'red';
    }
  }
}
