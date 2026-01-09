import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/attendance_model.dart';
import '../models/leave_model.dart';
import '../models/user_model.dart';

class DatabaseService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // --- Student Operations ---

  Future<void> markAttendance(AttendanceModel attendance) async {
    await _firestore.collection('attendance').add(attendance.toMap());
  }

  Future<void> applyLeave(LeaveModel leave) async {
    await _firestore.collection('leaves').add(leave.toMap());
  }

  Stream<List<AttendanceModel>> getStudentAttendance(String userId) {
    return _firestore
        .collection('attendance')
        .where('userId', isEqualTo: userId)
        .orderBy('date', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => AttendanceModel.fromMap(doc.data(), doc.id))
            .toList());
  }

  Stream<List<LeaveModel>> getStudentLeaves(String userId) {
    return _firestore
        .collection('leaves')
        .where('userId', isEqualTo: userId)
        .orderBy('appliedAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => LeaveModel.fromMap(doc.data(), doc.id))
            .toList());
  }

  // --- Faculty Operations ---

  Stream<List<LeaveModel>> getPendingLeaves() {
    return _firestore
        .collection('leaves')
        .where('status', isEqualTo: 'pending')
        .orderBy('appliedAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => LeaveModel.fromMap(doc.data(), doc.id))
            .toList());
  }

  Future<void> updateLeaveStatus(String leaveId, LeaveStatus status) async {
    await _firestore.collection('leaves').doc(leaveId).update({
      'status': status.name,
    });
  }

  Stream<List<AttendanceModel>> getAllAttendanceByDate(DateTime date) {
    DateTime start = DateTime(date.year, date.month, date.day);
    DateTime end = DateTime(date.year, date.month, date.day, 23, 59, 59);
    
    return _firestore
        .collection('attendance')
        .where('date', isGreaterThanOrEqualTo: Timestamp.fromDate(start))
        .where('date', isLessThanOrEqualTo: Timestamp.fromDate(end))
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => AttendanceModel.fromMap(doc.data(), doc.id))
            .toList());
  }

  // --- Admin Operations ---

  Future<void> addUser(UserModel user) async {
    await _firestore.collection('users').doc(user.uid).set(user.toMap());
  }

  Stream<List<UserModel>> getAllUsers() {
    return _firestore.collection('users').snapshots().map((snapshot) =>
        snapshot.docs.map((doc) => UserModel.fromMap(doc.data())).toList());
  }
}
