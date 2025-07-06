import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'teacher_drawer.dart';

class TeacherDashboard extends StatelessWidget {
  final Map<String, dynamic> teacherData;
  const TeacherDashboard({super.key, required this.teacherData});

  @override
  Widget build(BuildContext context) {
    // Safely access data from the map
    final String teacherName = teacherData['full_name'] ?? 'Teacher';
    final String teacherUsername = teacherData['username'] ?? 'N/A';
    final int teacherId = teacherData['teacher_id'] ?? 0;
    final String phoneNumber = teacherData['phone_number'] ?? 'Not Provided';
    final String createdAt = teacherData['created_at'] ?? '';

    // Format the registration date
    String formattedDate = 'Not Provided';
    if (createdAt.isNotEmpty) {
      try {
        final DateTime parsedDate = DateTime.parse(createdAt);
        formattedDate = DateFormat.yMMMMd().format(parsedDate);
      } catch (e) {
        // Keep 'Not Provided' if parsing fails
      }
    }

    // Ensure teacherId is valid before proceeding
    if (teacherId == 0) {
      // Handle error case, maybe pop back to login with a message
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Could not verify teacher. Please log in again.'),
          ),
        );
      });
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Teacher Profile'),
        backgroundColor: const Color(0xFF3E8EDE),
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      drawer: TeacherDrawer(teacherData: teacherData),
      backgroundColor: const Color(0xFFF0F2F5),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: _buildProfileCard(
          teacherName,
          teacherUsername,
          phoneNumber,
          formattedDate,
        ),
      ),
    );
  }

  Widget _buildProfileCard(
    String name,
    String username,
    String phone,
    String joinedDate,
  ) {
    return Card(
      elevation: 4.0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15.0)),
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            const CircleAvatar(
              radius: 45,
              backgroundColor: Color(0xFF3E8EDE),
              child: Icon(Icons.person, size: 50, color: Colors.white),
            ),
            const SizedBox(height: 16),
            Text(
              name,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1A1A1A),
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 4),
            Text(
              '@$username',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
                color: Colors.grey[600],
              ),
            ),
            const Divider(height: 40, thickness: 1),
            _buildInfoRow(Icons.phone_outlined, 'Phone Number', phone),
            const SizedBox(height: 16),
            _buildInfoRow(
              Icons.calendar_today_outlined,
              'Joined On',
              joinedDate,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, color: const Color(0xFF3E8EDE), size: 24),
        const SizedBox(width: 16),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: TextStyle(fontSize: 14, color: Colors.grey[600]),
            ),
            const SizedBox(height: 2),
            Text(
              value,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Color(0xFF1A1A1A),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
