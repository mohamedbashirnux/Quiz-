class Api {
  static const String baseUrl = 'http://192.168.100.27/Quiz';

  // Your admin Files  endpoint
  static const String login = '$baseUrl/Admin/login_admin.php';
  static const String dashboard = '$baseUrl/Admin/fetch_dashboard.php';
  static const String addadmin = '$baseUrl/Admin/add_admin.php';
  static const String showadmin = '$baseUrl/Admin/show_admin.php';
  static const String updateadmin = '$baseUrl/Admin/update_admin.php';
  static const String deleteadmin = '$baseUrl/Admin/delete_admin.php';
  static const String add_class = '$baseUrl/Admin/add_class.php';
  static const String show_class = '$baseUrl/Admin/show_classes.php';
  static const String add_subject = '$baseUrl/Admin/add_subject.php';
  static const String show_subject = '$baseUrl/Admin/show_subjects.php';
  static const String add_student = '$baseUrl/Admin/add_student.php';
  static const String show_student = '$baseUrl/Admin/show_student.php';
  static const String search_student = '$baseUrl/Admin/search_students.php';
  static const String add_teacher = '$baseUrl/Admin/add_teacher.php';
  static const String show_teacher = '$baseUrl/Admin/show_teacher.php';
  static const String add_allocate_teacher =
      '$baseUrl/Admin/add_allocate_teacher_subject.php';
  static const String show_teacher_allocations =
      '$baseUrl/Admin/show_teacher_allocations.php';
  static const String update_class = '$baseUrl/Admin/update_class.php';
  static const String delete_class = '$baseUrl/Admin/delete_class.php';
  static const String update_subject = '$baseUrl/Admin/update_subject.php';
  static const String delete_subject = '$baseUrl/Admin/delete_subject.php';
  static const String update_student = '$baseUrl/Admin/update_student.php';
  static const String delete_student = '$baseUrl/Admin/delete_student.php';
  static const String update_teacher = '$baseUrl/Admin/update_teacher.php';
  static const String delete_teacher = '$baseUrl/Admin/delete_teacher.php';

  //Teacher Ka waaye
  static const String login_teacher = '$baseUrl/teacher/teacher_login.php';
  static const String get_teacher_subjects =
      '$baseUrl/teacher/get_teacher_subjects.php';
  static const String assign_quizzes = '$baseUrl/teacher/assign_quizzes.php';
  static const String add_question = '$baseUrl/teacher/add_question.php';
  static const String get_teacher_quizzes =
      '$baseUrl/teacher/get_teacher_quizzes.php';
  static const String get_student_result =
      '$baseUrl/teacher/get_student_quiz_result.php';

  // studetn section
  static const String login_student = '$baseUrl/Student/login-student.php';
  static const String get_quiz_questions =
      '$baseUrl/student/get_questions_quiz.php';
}
