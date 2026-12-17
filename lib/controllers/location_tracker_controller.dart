import 'dart:async';

import 'package:get/get.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:location_visit_tracker/controllers/auth_controller.dart';
import 'package:uuid/uuid.dart';
import 'package:location_visit_tracker/models/visit_model.dart';
import 'package:location_visit_tracker/services/location_service.dart';
import 'package:location_visit_tracker/services/visit_service.dart';

class LocationTrackerController extends GetxController {
  final locationService = LocationService();
  final visitService = VisitService();

  final RxBool isTrackingActive = RxBool(false);
  final RxBool isLoading = RxBool(false);
  final RxDouble currentLatitude = RxDouble(0.0);
  final RxDouble currentLongitude = RxDouble(0.0);
  final RxString currentAddress = RxString('Fetching location...');
  final Rx<DateTime?> visitStartTime = Rx<DateTime?>(null);
  final Rx<Position?> currentPosition = Rx<Position?>(null);
  final RxString errorMessage = RxString('');
  final RxInt visitCount = RxInt(0);

  // route tracking
  final RxList<LatLng> routePoints = <LatLng>[].obs;
  StreamSubscription<Position>? _positionSubscription;

  // Visit details for form
  final RxString clientName = RxString('');
  final RxString visitPurpose = RxString('');
  final RxString visitNotes = RxString('');
  final Rx<VisitStatus> visitStatus = Rx<VisitStatus>(VisitStatus.pending);
  // when admin is creating a visit, this holds the selected user id
  final RxString assignedUserId = RxString('');

  @override
  void onInit() {
    super.onInit();
    _initializeLocation();
  }

  Future<void> _initializeLocation() async {
    try {
      final hasPermission = await locationService.requestLocationPermission();
      if (!hasPermission) {
        errorMessage.value = 'Location permission not granted';
        return;
      }

      // Get initial location
      await getCurrentLocation();
    } catch (e) {
      errorMessage.value = 'Initialization error: $e';
    }
  }

  Future<void> getCurrentLocation() async {
    try {
      isLoading.value = true;
      final position = await locationService.getCurrentLocation();

      if (position != null) {
        currentLatitude.value = position.latitude;
        currentLongitude.value = position.longitude;
        currentPosition.value = position;

        // Get address
        final address = await locationService.getAddressFromCoordinates(
          position.latitude,
          position.longitude,
        );
        currentAddress.value = address;
      } else {
        // Use mock location for demo
        final mockPosition = await locationService.getMockLocation();
        currentLatitude.value = mockPosition.latitude;
        currentLongitude.value = mockPosition.longitude;
        currentPosition.value = mockPosition;
        currentAddress.value = '123 Demo Street, San Francisco, CA';
      }
    } catch (e) {
      errorMessage.value = 'Location error: $e';
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> startVisit() async {
    try {
      await getCurrentLocation();
      isTrackingActive.value = true;
      visitStartTime.value = DateTime.now();
      visitCount.value = visitService.getTodayVisits().length;
      // reset route and begin listening to location updates
      routePoints.clear();
    } catch (e) {
      errorMessage.value = 'Failed to start visit: $e';
    }
  }

  Future<void> endVisit() async {
    try {
      if (visitStartTime.value == null) {
        errorMessage.value = 'No active visit to end';
        return;
      }

      isTrackingActive.value = false;
      // stop tracking
      await _positionSubscription?.cancel();
      _positionSubscription = null;
      // DO NOT clear visitStartTime here - we need it for saving the visit details
      // clear any recorded route data
      routePoints.clear();
      // Clear form and show the add details screen
      clearVisitForm();
    } catch (e) {
      errorMessage.value = 'Failed to end visit: $e';
    }
  }

  void clearVisitForm() {
    clientName.value = '';
    visitPurpose.value = '';
    visitNotes.value = '';
    visitStatus.value = VisitStatus.pending;
    assignedUserId.value = '';
  }

  Future<void> saveVisitDetails() async {
    try {
      final auth = Get.find<AuthController>();

      if (clientName.value.isEmpty) {
        errorMessage.value = 'Client name is required';
        return;
      }

      if (visitStartTime.value == null) {
        errorMessage.value = 'Visit start time not found';
        return;
      }

      final endTime = DateTime.now();
      final duration = endTime.difference(visitStartTime.value!);
      final durationString =
          '${duration.inHours}h ${duration.inMinutes.remainder(60)}m';
      // compute straight-line distance from start to end (km)
      double directDistance = 0.0;
      if (routePoints.isNotEmpty) {
        final start = routePoints.first;
        directDistance =
            locationService.calculateDistance(
              start.latitude,
              start.longitude,
              currentLatitude.value,
              currentLongitude.value,
            ) /
            1000;
      }

      final routeDistance = calculateRouteDistance();
      final visit = VisitModel(
        id: const Uuid().v4(),
        userId: assignedUserId.value.isNotEmpty
            ? assignedUserId.value
            : auth.currentUser.value?.id ?? '',
        clientName: clientName.value,
        latitude: currentLatitude.value,
        longitude: currentLongitude.value,
        startTime: visitStartTime.value!,
        endTime: endTime,
        duration: durationString,
        status: visitStatus.value,
        notes: visitNotes.value,
        date: DateTime.now(),
        purpose: visitPurpose.value,
        address: currentAddress.value,
        distanceKm: directDistance,
        routeDistanceKm: routeDistance,
      );

      await visitService.addVisit(visit);
      visitStartTime.value = null; // Now clear it after successful save
      clearVisitForm();
      errorMessage.value = '';

      Get.snackbar(
        'Success',
        'Visit details saved successfully',
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      print('Error saving visit: $e');
      errorMessage.value = 'Failed to save visit: $e';
    }
  }

  double calculateDistance(double lat2, double lon2) {
    return locationService.calculateDistance(
      currentLatitude.value,
      currentLongitude.value,
      lat2,
      lon2,
    );
  }

  bool hasActiveVisit() {
    return visitStartTime.value != null;
  }

  String getElapsedTime() {
    if (visitStartTime.value == null) return '0m';

    final elapsed = DateTime.now().difference(visitStartTime.value!);
    final hours = elapsed.inHours;
    final minutes = elapsed.inMinutes.remainder(60);

    if (hours > 0) {
      return '${hours}h ${minutes}m';
    } else {
      return '${minutes}m';
    }
  }

  /// compute total length of recorded route in kilometers
  double calculateRouteDistance() {
    double total = 0.0;
    for (var i = 1; i < routePoints.length; i++) {
      final prev = routePoints[i - 1];
      final curr = routePoints[i];
      total +=
          locationService.calculateDistance(
            prev.latitude,
            prev.longitude,
            curr.latitude,
            curr.longitude,
          ) /
          1000;
    }
    return total;
  }

  void updateClientName(String name) {
    clientName.value = name;
  }

  void updateVisitPurpose(String purpose) {
    visitPurpose.value = purpose;
  }

  void updateVisitNotes(String notes) {
    visitNotes.value = notes;
  }

  void updateVisitStatus(VisitStatus status) {
    visitStatus.value = status;
  }

  void clearErrorMessage() {
    errorMessage.value = '';
  }
}
