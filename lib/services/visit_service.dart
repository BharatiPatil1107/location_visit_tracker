// ignore_for_file: avoid_print

import 'dart:math';
import 'package:uuid/uuid.dart';
import 'package:location_visit_tracker/models/visit_model.dart';
import 'package:location_visit_tracker/models/summary_model.dart';

class VisitService {
  static final VisitService _instance = VisitService._internal();

  // Mock data storage
  List<VisitModel> _visits = [];

  VisitService._internal() {
    _initializeMockData();
  }

  factory VisitService() {
    return _instance;
  }

  // Initialize with mock data
  void _initializeMockData() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    _visits = [
      // Today's visits
      VisitModel(
        id: const Uuid().v4(),
        userId: 'john', // assigned to John
        clientName: 'ABC Corporation',
        latitude: 37.7749,
        longitude: -122.4194,
        startTime: today.add(Duration(hours: 9, minutes: 30)),
        endTime: today.add(Duration(hours: 10, minutes: 15)),
        duration: '45 minutes',
        status: VisitStatus.completed,
        notes: 'Discussed Q1 targets',
        date: today,
        purpose: 'Business Meeting',
        address: '123 Business St, San Francisco',
      ),
      VisitModel(
        id: const Uuid().v4(),
        userId: 'jane',
        clientName: 'XYZ Industries',
        latitude: 37.7849,
        longitude: -122.4094,
        startTime: today.add(Duration(hours: 11, minutes: 0)),
        endTime: today.add(Duration(hours: 12, minutes: 30)),
        duration: '1h 30m',
        status: VisitStatus.completed,
        notes: 'Product demonstration',
        date: today,
        purpose: 'Product Demo',
        address: '456 Industrial Ave, San Francisco',
      ),
      VisitModel(
        id: const Uuid().v4(),
        userId: 'john',
        clientName: 'Tech Innovations LLC',
        latitude: 37.7649,
        longitude: -122.4294,
        startTime: today.add(Duration(hours: 14, minutes: 0)),
        endTime: today.add(Duration(hours: 15, minutes: 0)),
        duration: '1 hour',
        status: VisitStatus.completed,
        notes: 'Contract discussion',
        date: today,
        purpose: 'Negotiations',
        address: '789 Tech Park, San Francisco',
      ),
      VisitModel(
        id: const Uuid().v4(),
        userId: 'jane',
        clientName: 'Global Enterprises',
        latitude: 37.7550,
        longitude: -122.4183,
        startTime: today.add(Duration(hours: 16, minutes: 0)),
        endTime: null,
        duration: null,
        status: VisitStatus.pending,
        notes: null,
        date: today,
        purpose: 'Follow-up Meeting',
        address: '321 Global Blvd, San Francisco',
      ),

      // Previous day visits
      VisitModel(
        id: const Uuid().v4(),
        userId: 'john',
        clientName: 'Prime Solutions',
        latitude: 37.7748,
        longitude: -122.4195,
        startTime: today.subtract(Duration(days: 1, hours: 9)),
        endTime: today.subtract(Duration(days: 1, hours: 8, minutes: 15)),
        duration: '45 minutes',
        status: VisitStatus.completed,
        notes: 'Monthly review',
        date: today.subtract(Duration(days: 1)),
        purpose: 'Monthly Review',
        address: '100 Prime Sq, San Francisco',
      ),
      VisitModel(
        id: const Uuid().v4(),
        userId: 'jane',
        clientName: 'NextGen Corp',
        latitude: 37.7850,
        longitude: -122.4093,
        startTime: today.subtract(Duration(days: 1, hours: 11)),
        endTime: today.subtract(Duration(days: 1, hours: 10)),
        duration: '1 hour',
        status: VisitStatus.completed,
        notes: 'Project kickoff',
        date: today.subtract(Duration(days: 1)),
        purpose: 'Project Discussion',
        address: '200 Next Gen Dr, San Francisco',
      ),

      // 3-4 days ago
      VisitModel(
        id: const Uuid().v4(),
        userId: 'john',
        clientName: 'Digital Solutions',
        latitude: 37.7650,
        longitude: -122.4295,
        startTime: today.subtract(Duration(days: 3, hours: 10)),
        endTime: today.subtract(Duration(days: 3, hours: 9)),
        duration: '1 hour',
        status: VisitStatus.completed,
        notes: 'Digital transformation discussion',
        date: today.subtract(Duration(days: 3)),
        purpose: 'Technology Assessment',
        address: '300 Digital Way, San Francisco',
      ),
    ];
  }

  // Add new visit
  Future<void> addVisit(VisitModel visit) async {
    _visits.add(visit);
    await _persistVisits();
  }

  // Update visit
  Future<void> updateVisit(VisitModel visit) async {
    final index = _visits.indexWhere((v) => v.id == visit.id);
    if (index != -1) {
      _visits[index] = visit;
      await _persistVisits();
    }
  }

  // Delete visit
  Future<void> deleteVisit(String visitId) async {
    _visits.removeWhere((v) => v.id == visitId);
    await _persistVisits();
  }

  // Get all visits
  List<VisitModel> getAllVisits() {
    return _visits;
  }

  // Get today's visits
  List<VisitModel> getTodayVisits() {
    final today = DateTime.now();
    return _visits.where((visit) {
      return visit.date.year == today.year &&
          visit.date.month == today.month &&
          visit.date.day == today.day;
    }).toList();
  }

  // Get weekly visits
  List<VisitModel> getWeeklyVisits() {
    final now = DateTime.now();
    final startOfWeek = now.subtract(Duration(days: now.weekday - 1));
    return _visits.where((visit) {
      return visit.date.isAfter(startOfWeek.subtract(Duration(days: 1))) &&
          visit.date.isBefore(now.add(Duration(days: 1)));
    }).toList();
  }

  // Get monthly visits
  List<VisitModel> getMonthlyVisits() {
    final now = DateTime.now();
    return _visits.where((visit) {
      return visit.date.year == now.year && visit.date.month == now.month;
    }).toList();
  }

  // Get visits by date range
  List<VisitModel> getVisitsByDateRange(DateTime startDate, DateTime endDate) {
    return _visits.where((visit) {
      return visit.date.isAfter(startDate.subtract(Duration(days: 1))) &&
          visit.date.isBefore(endDate.add(Duration(days: 1)));
    }).toList();
  }

  // Get visits by status
  List<VisitModel> getVisitsByStatus(VisitStatus status) {
    return _visits.where((visit) => visit.status == status).toList();
  }

  // Calculate today's summary
  SummaryModel calculateTodaySummary() {
    final todayVisits = getTodayVisits();
    return _calculateSummary(todayVisits, DateTime.now());
  }

  // Calculate weekly summary
  SummaryModel calculateWeeklySummary() {
    final weeklyVisits = getWeeklyVisits();
    final now = DateTime.now();
    final startOfWeek = now.subtract(Duration(days: now.weekday - 1));
    return _calculateSummary(weeklyVisits, startOfWeek);
  }

  // Calculate monthly summary
  SummaryModel calculateMonthlySummary() {
    final monthlyVisits = getMonthlyVisits();
    final now = DateTime.now();
    final startOfMonth = DateTime(now.year, now.month, 1);
    return _calculateSummary(monthlyVisits, startOfMonth);
  }

  // Private method to calculate summary
  SummaryModel _calculateSummary(List<VisitModel> visits, DateTime date) {
    final completedVisits = visits
        .where((v) => v.status == VisitStatus.completed)
        .length;
    final pendingVisits = visits
        .where((v) => v.status == VisitStatus.pending)
        .length;
    final cancelledVisits = visits
        .where((v) => v.status == VisitStatus.cancelled)
        .length;

    // Calculate total working hours and visit duration
    Duration totalWorkingHours = Duration.zero;
    Duration totalVisitDuration = Duration.zero;

    for (final visit in visits) {
      if (visit.endTime != null) {
        totalVisitDuration += visit.endTime!.difference(visit.startTime);
      }
    }

    // Assume 8-hour working day for demo
    totalWorkingHours = Duration(hours: 8);

    // Calculate average visit duration
    final averageVisitDuration = visits.isNotEmpty
        ? totalVisitDuration.inMinutes / visits.length
        : 0.0;

    return SummaryModel(
      id: const Uuid().v4(),
      date: date,
      totalVisits: visits.length,
      completedVisits: completedVisits,
      pendingVisits: pendingVisits,
      cancelledVisits: cancelledVisits,
      totalDistance: _calculateMockDistance(visits),
      totalWorkingHours: _formatDuration(totalWorkingHours),
      totalVisitDuration: _formatDuration(totalVisitDuration),
      averageVisitDuration: averageVisitDuration,
    );
  }

  // Calculate mock total distance
  double _calculateMockDistance(List<VisitModel> visits) {
    if (visits.isEmpty) return 0.0;

    double totalDistance = 0.0;
    for (int i = 0; i < visits.length - 1; i++) {
      // Mock distance calculation
      totalDistance += Random().nextDouble() * 50;
    }
    return totalDistance;
  }

  // Format duration
  String _formatDuration(Duration duration) {
    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);
    return '${hours}h ${minutes}m';
  }

  // Persist visits to storage
  Future<void> _persistVisits() async {
    try {
      // In a real app, this would save to storage like:
      // final visitsJson = _visits.map((v) => v.toJson()).toList();
      // await storageService.saveVisits(visitsJson);
    } catch (e) {
      print('Error persisting visits: $e');
    }
  }

  // Clear all visits
  Future<void> clearAllVisits() async {
    _visits.clear();
    await _persistVisits();
  }
}
