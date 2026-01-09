import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../providers/auth_provider.dart';
import '../../services/database_service.dart';
import '../../models/user_model.dart';
import 'manage_users_screen.dart';

class AdminDashboard extends StatelessWidget {
  const AdminDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Console', style: TextStyle(fontWeight: FontWeight.bold)),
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
            const Text('System Overview', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            const SizedBox(height: 24),
            _buildQuickStats(),
            const SizedBox(height: 32),
            const Text('Management', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            _buildAdminCard(
              context,
              'Manage Users',
              'Add, view or edit students and faculty',
              Icons.group_add_outlined,
              AppColors.primary,
              () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ManageUsersScreen())),
            ),
            const SizedBox(height: 16),
            _buildAdminCard(
              context,
              'Subjects & Classes',
              'Assign subjects to faculty and classes',
              Icons.subject,
              AppColors.accent,
              () {}, // Todo
            ),
            const SizedBox(height: 16),
            _buildAdminCard(
              context,
              'System Settings',
              'Configure application parameters',
              Icons.settings_outlined,
              Colors.blueGrey,
              () {}, // Todo
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickStats() {
    final db = DatabaseService();
    return StreamBuilder<List<UserModel>>(
      stream: db.getAllUsers(),
      builder: (context, snapshot) {
        int studentCount = 0;
        int facultyCount = 0;
        if (snapshot.hasData) {
          studentCount = snapshot.data!.where((u) => u.role == UserRole.student).length;
          facultyCount = snapshot.data!.where((u) => u.role == UserRole.faculty).length;
        }

        return Row(
          children: [
            _buildStatBox('Students', studentCount.toString(), AppColors.primary),
            const SizedBox(width: 16),
            _buildStatBox('Faculty', facultyCount.toString(), AppColors.secondary),
          ],
        );
      },
    );
  }

  Widget _buildStatBox(String label, String value, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: color.withOpacity(0.2)),
        ),
        child: Column(
          children: [
            Text(value, style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: color)),
            Text(label, style: const TextStyle(color: AppColors.textSecondary)),
          ],
        ),
      ),
    );
  }

  Widget _buildAdminCard(BuildContext context, String title, String subtitle, IconData icon, Color color, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4)),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
              child: Icon(icon, color: color),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  Text(subtitle, style: const TextStyle(color: AppColors.textSecondary, fontSize: 13)),
                ],
              ),
            ),
            const Icon(Icons.keyboard_arrow_right, color: AppColors.textHint),
          ],
        ),
      ),
    );
  }
}
