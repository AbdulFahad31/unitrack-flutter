import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../providers/auth_provider.dart';
import '../../services/database_service.dart';
import '../../models/attendance_model.dart';

class MarkAttendanceScreen extends StatefulWidget {
  const MarkAttendanceScreen({super.key});

  @override
  State<MarkAttendanceScreen> createState() => _MarkAttendanceScreenState();
}

class _MarkAttendanceScreenState extends State<MarkAttendanceScreen> {
  String _selectedSubject = 'Mathematics';
  final List<String> _subjects = ['Mathematics', 'Computer Science', 'Physics', 'History', 'English'];
  bool _isSubmitting = false;

  void _submitAttendance() async {
    setState(() => _isSubmitting = true);
    final user = Provider.of<AuthProvider>(context, listen: false).userModel!;
    final db = DatabaseService();

    final attendance = AttendanceModel(
      id: '',
      userId: user.uid,
      userName: user.name,
      date: DateTime.now(),
      subject: _selectedSubject,
      status: 'Present',
    );

    try {
      await db.markAttendance(attendance);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Attendance marked successfully!'), backgroundColor: AppColors.success),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: AppColors.error),
        );
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mark Attendance')),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Select Subject',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.textHint.withOpacity(0.3)),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: _selectedSubject,
                  isExpanded: true,
                  onChanged: (val) => setState(() => _selectedSubject = val!),
                  items: _subjects.map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
                ),
              ),
            ),
            const Spacer(),
            ElevatedButton(
              onPressed: _isSubmitting ? null : _submitAttendance,
              child: _isSubmitting 
                ? const CircularProgressIndicator(color: Colors.white)
                : const Text('Mark Present'),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}
