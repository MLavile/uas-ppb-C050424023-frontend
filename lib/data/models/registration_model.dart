import 'seminar_model.dart';
import 'user_model.dart';

class RegistrationModel {
  final int id;
  final String status;
  final String? notes;
  final String? rejectionReason;
  final String? approvedAt;
  final String? createdAt;
  final SeminarModel? seminar;
  final UserModel? user;

  RegistrationModel({
    required this.id,
    required this.status,
    this.notes,
    this.rejectionReason,
    this.approvedAt,
    this.createdAt,
    this.seminar,
    this.user,
  });

  factory RegistrationModel.fromJson(Map<String, dynamic> json) {
    return RegistrationModel(
      id:              json['id'] ?? 0,
      status:          json['status'] ?? 'pending',
      notes:           json['notes'],
      rejectionReason: json['rejection_reason'],
      approvedAt:      json['approved_at'],
      createdAt:       json['created_at'],
      seminar: json['seminar'] != null
          ? SeminarModel.fromJson(json['seminar'])
          : null,
      user: json['user'] != null
          ? UserModel.fromJson(json['user'])
          : null,
    );
  }

  bool get isPending  => status == 'pending';
  bool get isApproved => status == 'approved';
  bool get isRejected => status == 'rejected';
}
