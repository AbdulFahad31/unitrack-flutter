import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../providers/auth_provider.dart';
import '../../services/database_service.dart';
import '../../models/user_model.dart';
import '../../models/attendance_model.dart';
import '../../models/leave_model.dart';
import 'apply_leave_screen.dart';
import 'mark_attendance_screen.dart';
import 'attendance_history_screen.dart';
import 'package:intl/intl.dart';

class StudentDashboard extends StatelessWidget {
  const StudentDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    final user = Provider.of<AuthProvider>(context).userModel!;
    final db = DatabaseService();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Student Dashboard', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            onPressed: () => Provider.of<AuthProvider>(context, listen: false).logout(),
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildWelcomeHeader(user),
            const SizedBox(height: 24),
            _buildAttendanceStats(db, user.uid),
            const SizedBox(height: 32),
            const Text(
              'Actions',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            _buildActionGrid(context),
            const SizedBox(height: 32),
            const Text(
              'Upcoming Leaves',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            _buildLeavesList(db, user.uid),
          ],
        ),
      ),
    );
  }

  Widget _buildWelcomeHeader(user) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Hello, ${user.name}!',
          style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
        ),
        Text(
          'Student ID: ${user.studentId ?? 'N/A'}',
          style: const TextStyle(color: AppColors.textSecondary),
        ),
      ],
    );
  }

  Widget _buildAttendanceStats(DatabaseService db, String uid) {
    return StreamBuilder<List<AttendanceModel>>(
      stream: db.getStudentAttendance(uid),
      builder: (context, snapshot) {
        int presentCount = 0;
        int totalSessions = 0;
        if (snapshot.hasData) {
          totalSessions = snapshot.data!.length;
          presentCount = snapshot.data!.where((a) => a.status == 'Present').length;
        }
        
        double percentage = totalSessions == 0 ? 0 : (presentCount / totalSessions) * 100;

        return Row(
          children: [
            _buildStatCard(
              'Attendance',
              '${percentage.toStringAsFixed(1)}%',
              Icons.analytics_outlined,
              AppColors.primary,
            ),
            const SizedBox(width: 16),
            _buildStatCard(
              'Sessions',
              '$presentCount/$totalSessions',
              Icons.calendar_today_outlined,
              AppColors.secondary,
            ),
          ],
        );
      },
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: color.withOpacity(0.2)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color),
            const SizedBox(height: 12),
            Text(value, style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: color)),
            Text(title, style: TextStyle(color: color.withOpacity(0.8), fontSize: 14)),
          ],
        ),
      ),
    );
  }

  Widget _buildActionGrid(BuildContext context) {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      mainAxisSpacing: 16,
      crossAxisSpacing: 16,
      childAspectRatio: 1.5,
      children: [
        _buildActionButton(
          context,
          'Mark\nAttendance',
          Icons.qr_code_scanner,
          AppColors.primary,
          () => Navigator.push(context, MaterialPageRoute(builder: (_) => const MarkAttendanceScreen())),
        ),
        _buildActionButton(
          context,
          'Apply\nLeave',
          Icons.note_add_outlined,
          AppColors.accent,
          () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ApplyLeaveScreen())),
        ),
        _buildActionButton(
          context,
          'View\nHistory',
          Icons.history,
          AppColors.info,
          () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AttendanceHistoryScreen())),
        ),
      ],
    );
  }

  Widget _buildActionButton(BuildContext context, String title, IconData icon, Color color, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(24),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.1),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(color: color.withOpacity(0.1), shape: BoxShape.circle),
              child: Icon(icon, color: color),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLeavesList(DatabaseService db, String uid) {
    return StreamBuilder<List<LeaveModel>>(
      stream: db.getStudentLeaves(uid),
      builder: (context, snapshot) {
        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const Center(child: Text('No leave applications yet.'));
        }
        return ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: snapshot.data!.take(3).length,
          itemBuilder: (context, index) {
            final leave = snapshot.data![index];
            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: ListTile(
                title: Text(leave.reason, maxLines: 1, overflow: TextOverflow.ellipsis),
                subtitle: Text('${DateFormat('dd MMM').format(leave.fromDate)} - ${DateFormat('dd MMM').format(leave.toDate)}'),
                trailing: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: _getStatusColor(leave.status).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    leave.status.name.toUpperCase(),
                    style: TextStyle(color: _getStatusColor(leave.status), fontSize: 10, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Color _getStatusColor(LeaveStatus status) {
    switch (status) {
      case LeaveStatus.pending: return AppColors.warning;
      case LeaveStatus.approved: return AppColors.success;
      case LeaveStatus.rejected: return AppColors.error;
    }
  }
}
