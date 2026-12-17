class SummaryModel {
  final String id;
  final DateTime date;
  final int totalVisits;
  final int completedVisits;
  final int pendingVisits;
  final int cancelledVisits;
  final double totalDistance;
  final String totalWorkingHours;
  final String totalVisitDuration;
  final double averageVisitDuration;

  SummaryModel({
    required this.id,
    required this.date,
    required this.totalVisits,
    required this.completedVisits,
    required this.pendingVisits,
    required this.cancelledVisits,
    required this.totalDistance,
    required this.totalWorkingHours,
    required this.totalVisitDuration,
    required this.averageVisitDuration,
  });

  // Convert to JSON for local storage
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'date': date.toIso8601String(),
      'totalVisits': totalVisits,
      'completedVisits': completedVisits,
      'pendingVisits': pendingVisits,
      'cancelledVisits': cancelledVisits,
      'totalDistance': totalDistance,
      'totalWorkingHours': totalWorkingHours,
      'totalVisitDuration': totalVisitDuration,
      'averageVisitDuration': averageVisitDuration,
    };
  }

  // Create from JSON
  factory SummaryModel.fromJson(Map<String, dynamic> json) {
    return SummaryModel(
      id: json['id'] ?? '',
      date: DateTime.parse(json['date'] ?? DateTime.now().toIso8601String()),
      totalVisits: json['totalVisits'] ?? 0,
      completedVisits: json['completedVisits'] ?? 0,
      pendingVisits: json['pendingVisits'] ?? 0,
      cancelledVisits: json['cancelledVisits'] ?? 0,
      totalDistance: (json['totalDistance'] ?? 0.0).toDouble(),
      totalWorkingHours: json['totalWorkingHours'] ?? '0h 0m',
      totalVisitDuration: json['totalVisitDuration'] ?? '0h 0m',
      averageVisitDuration: (json['averageVisitDuration'] ?? 0.0).toDouble(),
    );
  }

  // Copy with method
  SummaryModel copyWith({
    String? id,
    DateTime? date,
    int? totalVisits,
    int? completedVisits,
    int? pendingVisits,
    int? cancelledVisits,
    double? totalDistance,
    String? totalWorkingHours,
    String? totalVisitDuration,
    double? averageVisitDuration,
  }) {
    return SummaryModel(
      id: id ?? this.id,
      date: date ?? this.date,
      totalVisits: totalVisits ?? this.totalVisits,
      completedVisits: completedVisits ?? this.completedVisits,
      pendingVisits: pendingVisits ?? this.pendingVisits,
      cancelledVisits: cancelledVisits ?? this.cancelledVisits,
      totalDistance: totalDistance ?? this.totalDistance,
      totalWorkingHours: totalWorkingHours ?? this.totalWorkingHours,
      totalVisitDuration: totalVisitDuration ?? this.totalVisitDuration,
      averageVisitDuration: averageVisitDuration ?? this.averageVisitDuration,
    );
  }
}
