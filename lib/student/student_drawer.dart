import 'package:flutter/material.dart';
import 'see_student_quizzes.dart';
import '../screens/login_screen.dart';

class StudentDrawer extends StatelessWidget {
  final Map<String, dynamic> studentData;
  const StudentDrawer({super.key, required this.studentData});

  @override
  Widget build(BuildContext context) {
    final String studentName = studentData['full_name'] ?? 'Student';
    final String username = studentData['username'] ?? '';

    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          UserAccountsDrawerHeader(
            accountName: Text(studentName),
            accountEmail: Text(username),
            currentAccountPicture: const CircleAvatar(
              backgroundColor: Colors.white,
              child: Icon(Icons.person, size: 40, color: Color(0xFF3E8EDE)),
            ),
            decoration: const BoxDecoration(color: Color(0xFF3E8EDE)),
          ),
          ListTile(
            leading: const Icon(Icons.quiz, color: Color(0xFF3E8EDE)),
            title: const Text('See Quizzes'),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) =>
                      SeeStudentQuizzesPage(studentData: studentData),
                ),
              );
            },
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.logout),
            title: const Text('Logout'),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => LoginScreen()),
              );
            },
          ),
        ],
      ),
    );
  }
}
