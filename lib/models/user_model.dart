enum UserRole {
  student,
  faculty,
  admin,
}

class UserModel {
  final String uid;
  final String name;
  final String email;
  final UserRole role;
  final String? department;
  final String? studentId; // Only for students

  UserModel({
    required this.uid,
    required this.name,
    required this.email,
    required this.role,
    this.department,
    this.studentId,
  });

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'name': name,
      'email': email,
      'role': role.name,
      'department': department,
      'studentId': studentId,
    };
  }

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      uid: map['uid'] ?? '',
      name: map['name'] ?? '',
      email: map['email'] ?? '',
      role: UserRole.values.firstWhere(
        (e) => e.name == map['role'],
        orElse: () => UserRole.student,
      ),
      department: map['department'],
      studentId: map['studentId'],
    );
  }
}
