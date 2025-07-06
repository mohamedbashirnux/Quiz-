import 'package:flutter/material.dart';
import 'teacher_dashboard.dart';
import 'assign_quiz.dart';
import 'add_questions.dart';
import 'see_student_result.dart';
import '../screens/login_screen.dart';

class TeacherDrawer extends StatelessWidget {
  final Map<String, dynamic> teacherData;
  const TeacherDrawer({super.key, required this.teacherData});

  @override
  Widget build(BuildContext context) {
    final String teacherName = teacherData['full_name'] ?? 'Teacher';
    final int teacherId = teacherData['teacher_id'] ?? 0;

    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          UserAccountsDrawerHeader(
            accountName: Text(teacherName),
            accountEmail: Text(teacherData['username'] ?? ''),
            currentAccountPicture: const CircleAvatar(
              backgroundColor: Colors.white,
              child: Icon(Icons.person, size: 40, color: Color(0xFF3E8EDE)),
            ),
            decoration: const BoxDecoration(color: Color(0xFF3E8EDE)),
          ),
          ListTile(
            leading: const Icon(Icons.dashboard, color: Color(0xFF3E8EDE)),
            title: const Text('Dashboard'),
            onTap: () {
              Navigator.pop(context); // Close drawer
              // If already on dashboard, do nothing, otherwise navigate.
              if (ModalRoute.of(context)!.settings.name !=
                  '/teacher_dashboard') {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (context) =>
                        TeacherDashboard(teacherData: teacherData),
                    settings: const RouteSettings(name: '/teacher_dashboard'),
                  ),
                );
              }
            },
          ),
          ListTile(
            leading: const Icon(Icons.assignment, color: Color(0xFF3E8EDE)),
            title: const Text('Assign Quiz'),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => AssignQuizPage(teacherId: teacherId),
                ),
              );
            },
          ),
          ListTile(
            leading: const Icon(
              Icons.add_circle_outline,
              color: Color(0xFF3E8EDE),
            ),
            title: const Text('Add Question'),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => AddQuestionPage(teacherId: teacherId),
                ),
              );
            },
          ),
          ListTile(
            leading: const Icon(
              Icons.add_circle_outline,
              color: Color(0xFF3E8EDE),
            ),
            title: const Text('Resut studetns'),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) =>
                      SeeStudentResultPage(teacherId: teacherId),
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
