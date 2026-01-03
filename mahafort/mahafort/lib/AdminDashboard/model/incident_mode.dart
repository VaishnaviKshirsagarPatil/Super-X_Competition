class IncidentModel {
  final String? id; // Firebase uses String IDs (document IDs)
  final String reporterName;
  final String incidentType;
  final String location;
  final String description;
  final DateTime timestamp;
  final String status;

  IncidentModel({
    this.id,
    required this.reporterName,
    required this.incidentType,
    required this.location,
    required this.description,
    DateTime? timestamp,
    this.status = 'pending',
  }) : timestamp = timestamp ?? DateTime.now();

  // Convert to Map for Firebase
  Map<String, dynamic> toMap() {
    return {
      'reporterName': reporterName,
      'incidentType': incidentType,
      'location': location,
      'description': description,
      'timestamp': timestamp.toIso8601String(),
      'status': status,
    };
  }

  // Create from Firebase document
  factory IncidentModel.fromFirestore(String docId, Map<String, dynamic> data) {
    DateTime parsedDate;
    try {
      parsedDate = DateTime.parse(data['timestamp'].toString());
    } catch (_) {
      parsedDate = DateTime.now();
    }

    return IncidentModel(
      id: docId,
      reporterName: data['reporterName']?.toString() ?? '',
      incidentType: data['incidentType']?.toString() ?? '',
      location: data['location']?.toString() ?? '',
      description: data['description']?.toString() ?? '',
      timestamp: parsedDate,
      status: data['status']?.toString() ?? 'pending',
    );
  }

  // Also keep fromMap for compatibility
  factory IncidentModel.fromMap(Map<String, dynamic> map) {
    DateTime parsedDate;
    try {
      parsedDate = DateTime.parse(map['timestamp'].toString());
    } catch (_) {
      parsedDate = DateTime.now();
    }

    return IncidentModel(
      id: map['id']?.toString(),
      reporterName: map['reporterName']?.toString() ?? '',
      incidentType: map['incidentType']?.toString() ?? '',
      location: map['location']?.toString() ?? '',
      description: map['description']?.toString() ?? '',
      timestamp: parsedDate,
      status: map['status']?.toString() ?? 'pending',
    );
  }

  IncidentModel copyWith({
    String? id,
    String? reporterName,
    String? incidentType,
    String? location,
    String? description,
    DateTime? timestamp,
    String? status,
  }) {
    return IncidentModel(
      id: id ?? this.id,
      reporterName: reporterName ?? this.reporterName,
      incidentType: incidentType ?? this.incidentType,
      location: location ?? this.location,
      description: description ?? this.description,
      timestamp: timestamp ?? this.timestamp,
      status: status ?? this.status,
    );
  }

  @override
  String toString() {
    return 'IncidentModel(id: $id, type: $incidentType, reporter: $reporterName, status: $status)';
  }
}