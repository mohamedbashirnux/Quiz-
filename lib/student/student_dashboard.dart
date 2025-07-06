import 'package:flutter/material.dart';
import 'student_drawer.dart';

class StudentDashboard extends StatelessWidget {
  final Map<String, dynamic> studentData;
  const StudentDashboard({super.key, required this.studentData});

  @override
  Widget build(BuildContext context) {
    final String name = studentData['full_name'] ?? 'Student';
    final String username = studentData['username'] ?? '';
    final String gender = studentData['gender'] ?? '';
    final String dob = studentData['date_of_birth'] ?? '';
    final String parentPhone = studentData['parent_phone'] ?? '';
    final String className = studentData['class_name'] ?? '';
    final String createdAt = studentData['created_at'] ?? '';
    final String studentId = studentData['student_id']?.toString() ?? '';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Student Dashboard'),
        backgroundColor: const Color(0xFF3E8EDE),
      ),
      drawer: StudentDrawer(studentData: studentData),
      body: Center(
        child: Card(
          margin: const EdgeInsets.all(24),
          elevation: 4,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const CircleAvatar(
                  radius: 40,
                  backgroundColor: Color(0xFF3E8EDE),
                  child: Icon(Icons.person, size: 40, color: Colors.white),
                ),
                const SizedBox(height: 16),
                Text(
                  name,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text('@$username', style: TextStyle(color: Colors.grey[600])),
                const Divider(height: 32),
                _infoRow('Student ID', studentId),
                _infoRow('Gender', gender),
                _infoRow('Date of Birth', dob),
                _infoRow('Parent Phone', parentPhone),
                _infoRow('Class', className),
                _infoRow('Joined', createdAt),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        children: [
          Text('$label: ', style: const TextStyle(fontWeight: FontWeight.w600)),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}
