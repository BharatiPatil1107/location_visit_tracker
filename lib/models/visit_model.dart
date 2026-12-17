enum VisitStatus { completed, pending, cancelled }

class VisitModel {
  final String id;
  final String
  userId; // the ID of the user this visit is assigned to or created by
  final String clientName;
  final double latitude;
  final double longitude;
  final DateTime startTime;
  final DateTime? endTime;
  final String? duration;
  final VisitStatus status;
  final String? notes;
  final DateTime date;
  final String? purpose;
  final String? address;
  final double? distanceKm;
  final double? routeDistanceKm;

  VisitModel({
    required this.id,
    required this.userId,
    required this.clientName,
    required this.latitude,
    required this.longitude,
    required this.startTime,
    this.endTime,
    this.duration,
    this.status = VisitStatus.pending,
    this.notes,
    required this.date,
    this.purpose,
    this.address,
    this.distanceKm,
    this.routeDistanceKm,
  });

  // Convert to JSON for local storage
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'clientName': clientName,
      'latitude': latitude,
      'longitude': longitude,
      'startTime': startTime.toIso8601String(),
      'endTime': endTime?.toIso8601String(),
      'duration': duration,
      'status': status.toString().split('.').last,
      'notes': notes,
      'date': date.toIso8601String(),
      'purpose': purpose,
      'address': address,
      'distanceKm': distanceKm,
      'routeDistanceKm': routeDistanceKm,
    };
  }

  // Create from JSON
  factory VisitModel.fromJson(Map<String, dynamic> json) {
    return VisitModel(
      id: json['id'] ?? '',
      userId: json['userId'] ?? '',
      clientName: json['clientName'] ?? '',
      latitude: (json['latitude'] ?? 0.0).toDouble(),
      longitude: (json['longitude'] ?? 0.0).toDouble(),
      startTime: DateTime.parse(
        json['startTime'] ?? DateTime.now().toIso8601String(),
      ),
      endTime: json['endTime'] != null ? DateTime.parse(json['endTime']) : null,
      duration: json['duration'],
      status: _parseStatus(json['status']),
      notes: json['notes'],
      date: DateTime.parse(json['date'] ?? DateTime.now().toIso8601String()),
      purpose: json['purpose'],
      address: json['address'],
      distanceKm: (json['distanceKm'] ?? 0.0).toDouble(),
      routeDistanceKm: (json['routeDistanceKm'] ?? 0.0).toDouble(),
    );
  }

  static VisitStatus _parseStatus(String? status) {
    switch (status) {
      case 'completed':
        return VisitStatus.completed;
      case 'cancelled':
        return VisitStatus.cancelled;
      default:
        return VisitStatus.pending;
    }
  }

  // Copy with method
  VisitModel copyWith({
    String? id,
    String? userId,
    String? clientName,
    double? latitude,
    double? longitude,
    DateTime? startTime,
    DateTime? endTime,
    String? duration,
    VisitStatus? status,
    String? notes,
    DateTime? date,
    String? purpose,
    String? address,
    double? distanceKm,
    double? routeDistanceKm,
  }) {
    return VisitModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      clientName: clientName ?? this.clientName,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      duration: duration ?? this.duration,
      status: status ?? this.status,
      notes: notes ?? this.notes,
      date: date ?? this.date,
      purpose: purpose ?? this.purpose,
      address: address ?? this.address,
      distanceKm: distanceKm ?? this.distanceKm,
      routeDistanceKm: routeDistanceKm ?? this.routeDistanceKm,
    );
  }
}
