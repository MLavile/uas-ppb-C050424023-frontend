class SeminarModel {
  final int id;
  final String title;
  final String description;
  final String speaker;
  final String location;
  final String date;
  final String startTime;
  final String endTime;
  final int quota;
  final int registeredCount;
  final int availableQuota;
  final bool isFull;
  final String status;
  final String category;
  final String? posterUrl;
  final Map<String, dynamic>? createdBy;
  final bool? isRegistered;
  final String? registrationStatus;
  final int? registrationId;
  // Panitia stats
  final int? pendingCount;
  final int? approvedCount;
  final int? rejectedCount;

  SeminarModel({
    required this.id,
    required this.title,
    required this.description,
    required this.speaker,
    required this.location,
    required this.date,
    required this.startTime,
    required this.endTime,
    required this.quota,
    required this.registeredCount,
    required this.availableQuota,
    required this.isFull,
    required this.status,
    required this.category,
    this.posterUrl,
    this.createdBy,
    this.isRegistered,
    this.registrationStatus,
    this.registrationId,
    this.pendingCount,
    this.approvedCount,
    this.rejectedCount,
  });

  factory SeminarModel.fromJson(Map<String, dynamic> json) {
    return SeminarModel(
      id:               json['id'] ?? 0,
      title:            json['title'] ?? '',
      description:      json['description'] ?? '',
      speaker:          json['speaker'] ?? '',
      location:         json['location'] ?? '',
      date:             json['date'] ?? '',
      startTime:        json['start_time'] ?? '',
      endTime:          json['end_time'] ?? '',
      quota:            json['quota'] ?? 0,
      registeredCount:  json['registered_count'] ?? 0,
      availableQuota:   json['available_quota'] ?? 0,
      isFull:           json['is_full'] ?? false,
      status:           json['status'] ?? '',
      category:         json['category'] ?? '',
      posterUrl:        json['poster_url'],
      createdBy:        json['created_by'] is Map ? Map<String, dynamic>.from(json['created_by']) : null,
      isRegistered:     json['is_registered'],
      registrationStatus: json['registration_status'],
      registrationId:   json['registration_id'],
      pendingCount:     json['pending_count'],
      approvedCount:    json['approved_count'],
      rejectedCount:    json['rejected_count'],
    );
  }
}
