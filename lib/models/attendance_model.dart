import 'package:cloud_firestore/cloud_firestore.dart';

class AttendanceModel {
  final String id;
  final String userId;
  final String userName;
  final DateTime date;
  final String subject;
  final String status; // Present, Absent

  AttendanceModel({
    required this.id,
    required this.userId,
    required this.userName,
    required this.date,
    required this.subject,
    required this.status,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'userName': userName,
      'date': Timestamp.fromDate(date),
      'subject': subject,
      'status': status,
    };
  }

  factory AttendanceModel.fromMap(Map<String, dynamic> map, String docId) {
    return AttendanceModel(
      id: docId,
      userId: map['userId'] ?? '',
      userName: map['userName'] ?? '',
      date: (map['date'] as Timestamp).toDate(),
      subject: map['subject'] ?? '',
      status: map['status'] ?? 'Present',
    );
  }
}
