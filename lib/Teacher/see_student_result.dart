import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../api/api.dart';

class SeeStudentResultPage extends StatefulWidget {
  final int teacherId;
  const SeeStudentResultPage({super.key, required this.teacherId});

  @override
  State<SeeStudentResultPage> createState() => _SeeStudentResultPageState();
}

class _SeeStudentResultPageState extends State<SeeStudentResultPage> {
  final TextEditingController studentIdController = TextEditingController();
  bool _loading = false;
  String? _error;
  String? _success;

  // Step 1: Student info
  Map<String, dynamic>? _studentInfo;

  // Step 2: Subjects and quizzes
  List<dynamic> _subjects = [];
  List<dynamic> _quizzes = [];
  Map<String, dynamic>? _selectedSubject;
  Map<String, dynamic>? _selectedQuiz;

  // Step 3: Quiz results
  List<dynamic> _questions = [];
  int _totalEarned = 0;
  int _totalPossible = 0;
  double _percentage = 0.0;

  @override
  void initState() {
    super.initState();
    _loadSubjects();
  }

  void _loadSubjects() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final response = await http.post(
        Uri.parse(Api.get_student_result),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'teacher_id': widget.teacherId,
          'get_subjects': true,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['error'] != null) {
          setState(() => _error = data['error']);
        } else {
          setState(() {
            _subjects = data['subjects'];
          });
        }
      } else {
        setState(() => _error = 'Failed to load subjects');
      }
    } catch (e) {
      setState(() => _error = 'Error loading subjects');
    } finally {
      setState(() => _loading = false);
    }
  }

  void _loadQuizzes() async {
    if (_selectedSubject == null) return;

    setState(() {
      _loading = true;
      _error = null;
      _quizzes = [];
      _selectedQuiz = null;
    });

    try {
      final response = await http.post(
        Uri.parse(Api.get_student_result),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'teacher_id': widget.teacherId,
          'subject_id': _selectedSubject!['id'],
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['error'] != null) {
          setState(() => _error = data['error']);
        } else {
          setState(() {
            _quizzes = data['quizzes'];
          });
        }
      } else {
        setState(() => _error = 'Failed to load quizzes');
      }
    } catch (e) {
      setState(() => _error = 'Error loading quizzes');
    } finally {
      setState(() => _loading = false);
    }
  }

  void _fetchQuizResult() async {
    if (_selectedQuiz == null || studentIdController.text.trim().isEmpty) {
      setState(() => _error = 'Please select a quiz and enter student ID');
      return;
    }

    setState(() {
      _loading = true;
      _error = null;
      _questions = [];
    });

    try {
      final response = await http.post(
        Uri.parse(Api.get_student_result),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'teacher_id': widget.teacherId,
          'student_id': int.tryParse(studentIdController.text.trim()),
          'quiz_id': _selectedQuiz!['id'],
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['error'] != null) {
          setState(() => _error = data['error']);
        } else {
          setState(() {
            _studentInfo = data['student_info'];
            _questions = data['questions'];
            _totalEarned = data['total_earned'];
            _totalPossible = data['total_possible'];
            _percentage = data['percentage'];
          });
        }
      } else {
        setState(() => _error = 'Failed to load quiz result');
      }
    } catch (e) {
      setState(() => _error = 'Error loading quiz result');
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Student Quiz Results'),
        backgroundColor: const Color(0xFF3E8EDE),
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Step 1: Student ID Input
            TextField(
              controller: studentIdController,
              decoration: const InputDecoration(
                labelText: 'Enter Student ID',
                hintText: 'e.g., 3920',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.person),
              ),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 16),

            // Step 2: Subject Dropdown
            DropdownButtonFormField<Map<String, dynamic>>(
              decoration: const InputDecoration(
                labelText: 'Select Subject',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.book),
              ),
              value: _selectedSubject,
              items: _subjects.map<DropdownMenuItem<Map<String, dynamic>>>((
                subject,
              ) {
                return DropdownMenuItem<Map<String, dynamic>>(
                  value: subject as Map<String, dynamic>,
                  child: Text(subject['subject_name']),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  _selectedSubject = value;
                  _selectedQuiz = null;
                  _quizzes = [];
                  _questions = [];
                });
                if (value != null) {
                  _loadQuizzes();
                }
              },
            ),
            const SizedBox(height: 16),

            // Step 3: Quiz Dropdown
            DropdownButtonFormField<Map<String, dynamic>>(
              decoration: const InputDecoration(
                labelText: 'Select Quiz',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.quiz),
              ),
              value: _selectedQuiz,
              items: _quizzes.map<DropdownMenuItem<Map<String, dynamic>>>((
                quiz,
              ) {
                return DropdownMenuItem<Map<String, dynamic>>(
                  value: quiz as Map<String, dynamic>,
                  child: Text(quiz['title']),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  _selectedQuiz = value;
                  _questions = [];
                });
              },
            ),
            const SizedBox(height: 16),

            // View Results Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed:
                    (_selectedQuiz != null &&
                        studentIdController.text.trim().isNotEmpty)
                    ? (_loading ? null : _fetchQuizResult)
                    : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF3E8EDE),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
                child: _loading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text(
                        'View Results',
                        style: TextStyle(color: Colors.white),
                      ),
              ),
            ),

            const SizedBox(height: 16),

            // Messages
            if (_error != null)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.red.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.red.shade200),
                ),
                child: Text(
                  _error!,
                  style: TextStyle(color: Colors.red.shade700),
                ),
              ),

            const SizedBox(height: 16),

            // Results Section
            if (_questions.isNotEmpty) ...[
              // Student and Quiz Info
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.blue.shade200),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Student: ${_studentInfo!['full_name']} (ID: ${_studentInfo!['student_id']})',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text('Quiz: ${_selectedQuiz!['title']}'),
                    Text('Subject: ${_selectedSubject!['subject_name']}'),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Score Summary
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: _percentage >= 70
                      ? Colors.green.shade50
                      : _percentage >= 50
                      ? Colors.orange.shade50
                      : Colors.red.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: _percentage >= 70
                        ? Colors.green.shade200
                        : _percentage >= 50
                        ? Colors.orange.shade200
                        : Colors.red.shade200,
                  ),
                ),
                child: Column(
                  children: [
                    Text(
                      'Final Score',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '$_totalEarned / $_totalPossible ($_percentage%)',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: _percentage >= 70
                            ? Colors.green.shade800
                            : _percentage >= 50
                            ? Colors.orange.shade800
                            : Colors.red.shade800,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Questions List
              ..._questions.asMap().entries.map((entry) {
                final index = entry.key;
                final q = entry.value;
                return _buildQuestionResult(q, index + 1);
              }).toList(),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildQuestionResult(dynamic q, int questionNumber) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Question Header
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF3E8EDE),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    'Q$questionNumber',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    q['question_text'],
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: q['marks_earned'] == q['marks']
                        ? Colors.green
                        : Colors.red,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '${q['marks_earned']}/${q['marks']}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Options for multiple choice and true/false
            if (q['question_type'] == 'multiple_choice' ||
                q['question_type'] == 'true_false')
              ...((q['options'] as List?) ?? []).map((opt) {
                bool isCorrect = opt['is_correct'] == 1;
                bool isStudentAnswer = q['student_option_id'] == opt['id'];

                return Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: isCorrect
                        ? Colors.green.shade50
                        : isStudentAnswer
                        ? Colors.red.shade50
                        : Colors.grey.shade50,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: isCorrect
                          ? Colors.green
                          : isStudentAnswer
                          ? Colors.red
                          : Colors.grey.shade300,
                      width: isCorrect || isStudentAnswer ? 2 : 1,
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        isCorrect
                            ? Icons.check_circle
                            : isStudentAnswer
                            ? Icons.cancel
                            : Icons.radio_button_unchecked,
                        color: isCorrect
                            ? Colors.green
                            : isStudentAnswer
                            ? Colors.red
                            : Colors.grey,
                        size: 24,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          opt['option_text'],
                          style: TextStyle(
                            fontWeight: isCorrect || isStudentAnswer
                                ? FontWeight.bold
                                : FontWeight.normal,
                            fontSize: 16,
                            color: isCorrect
                                ? Colors.green.shade800
                                : isStudentAnswer
                                ? Colors.red.shade800
                                : Colors.black87,
                          ),
                        ),
                      ),
                      if (isCorrect)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.green,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Text(
                            'CORRECT',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      if (isStudentAnswer && !isCorrect)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.red,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Text(
                            'WRONG',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),
                        ),
                    ],
                  ),
                );
              }),

            // Short answer
            if (q['question_type'] == 'short_answer')
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.blue.shade200),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Student Answer:',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      q['student_answer_text'] ?? 'No answer provided',
                      style: const TextStyle(fontSize: 16),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
