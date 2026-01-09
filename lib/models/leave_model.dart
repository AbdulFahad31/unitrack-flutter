import 'package:cloud_firestore/cloud_firestore.dart';

enum LeaveStatus {
  pending,
  approved,
  rejected,
}

class LeaveModel {
  final String id;
  final String userId;
  final String userName;
  final DateTime fromDate;
  final DateTime toDate;
  final String reason;
  final LeaveStatus status;
  final DateTime appliedAt;

  LeaveModel({
    required this.id,
    required this.userId,
    required this.userName,
    required this.fromDate,
    required this.toDate,
    required this.reason,
    required this.status,
    required this.appliedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'userName': userName,
      'fromDate': Timestamp.fromDate(fromDate),
      'toDate': Timestamp.fromDate(toDate),
      'reason': reason,
      'status': status.name,
      'appliedAt': Timestamp.fromDate(appliedAt),
    };
  }

  factory LeaveModel.fromMap(Map<String, dynamic> map, String docId) {
    return LeaveModel(
      id: docId,
      userId: map['userId'] ?? '',
      userName: map['userName'] ?? '',
      fromDate: (map['fromDate'] as Timestamp).toDate(),
      toDate: (map['toDate'] as Timestamp).toDate(),
      reason: map['reason'] ?? '',
      status: LeaveStatus.values.firstWhere(
        (e) => e.name == map['status'],
        orElse: () => LeaveStatus.pending,
      ),
      appliedAt: (map['appliedAt'] as Timestamp).toDate(),
    );
  }
}
