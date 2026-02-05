import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../api/api.dart';
import 'student_drawer.dart';

class SeeStudentQuizzesPage extends StatefulWidget {
  final Map<String, dynamic> studentData;
  const SeeStudentQuizzesPage({super.key, required this.studentData});

  @override
  State<SeeStudentQuizzesPage> createState() => _SeeStudentQuizzesPageState();
}

class _SeeStudentQuizzesPageState extends State<SeeStudentQuizzesPage> {
  bool _isLoading = false;
  String? _errorMessage;
  String? _successMessage;
  List<Map<String, dynamic>> _quizzes = [];
  final Map<int, List<dynamic>> _quizQuestions = {};
  final Set<int> _expandedQuizIds = {};
  final Set<int> _loadingQuizIds = {};
  final Set<int> _submittingQuizIds = {};
  Map<int, int> selectedOptionIds = {};
  Map<int, String> shortAnswers = {};
  Map<int, TextEditingController> textControllers = {};

  @override
  void initState() {
    super.initState();
    _fetchQuizzes();
  }

  @override
  void dispose() {
    // Dispose text controllers
    for (var controller in textControllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _fetchQuizzes() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
      _successMessage = null;
    });

    try {
      final response = await http.post(
        Uri.parse(Api.get_quiz_questions),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'class_id': widget.studentData['class_id']}),
      );

      if (response.statusCode == 200) {
        final List data = jsonDecode(response.body);
        setState(() {
          _quizzes = List<Map<String, dynamic>>.from(data);
        });
      } else {
        setState(() {
          _errorMessage = 'Failed to load quizzes. Please try again.';
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Network error. Please check your connection.';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _onQuizTap(int quizId, Map<String, dynamic> quiz) {
    setState(() {
      if (_expandedQuizIds.contains(quizId)) {
        _expandedQuizIds.remove(quizId);
      } else {
        _expandedQuizIds.add(quizId);
        if (!_quizQuestions.containsKey(quizId)) {
          _quizQuestions[quizId] = quiz['questions'] ?? [];
          // Initialize text controllers for short answer questions
          for (var question in quiz['questions'] ?? []) {
            if (question['question_type'] == 'short_answer') {
              textControllers[question['id']] = TextEditingController();
            }
          }
        }
      }
    });
  }

  void _clearMessages() {
    setState(() {
      _errorMessage = null;
      _successMessage = null;
    });
  }

  void _submitAnswers(int quizId, List<dynamic> questions) async {
    // Validate all questions are answered
    bool allAnswered = true;
    String missingQuestion = '';

    for (var q in questions) {
      if (q['question_type'] == 'short_answer') {
        String answer = textControllers[q['id']]?.text.trim() ?? '';
        if (answer.isEmpty) {
          allAnswered = false;
          missingQuestion = 'Q${questions.indexOf(q) + 1}';
          break;
        }
      } else {
        if (selectedOptionIds[q['id']] == null) {
          allAnswered = false;
          missingQuestion = 'Q${questions.indexOf(q) + 1}';
          break;
        }
      }
    }

    if (!allAnswered) {
      _showMessage(
        'Please answer all questions before submitting. Missing: $missingQuestion',
        isError: true,
      );
      return;
    }

    setState(() {
      _submittingQuizIds.add(quizId);
      _clearMessages();
    });

    // Prepare answers
    List<Map<String, dynamic>> answers = [];
    for (var q in questions) {
      if (q['question_type'] == 'short_answer') {
        answers.add({
          'question_id': q['id'],
          'answer_text': textControllers[q['id']]?.text.trim() ?? '',
        });
      } else {
        answers.add({
          'question_id': q['id'],
          'option_id': selectedOptionIds[q['id']],
        });
      }
    }

    // Debug: Print what we're sending
    final requestData = {
      'student_id': widget.studentData['student_id'],
      'quiz_id': quizId,
      'answers': answers,
    };
    print('=== SUBMITTING ANSWERS ===');
    print('Sending data: ${jsonEncode(requestData)}');
    print('Student ID: ${widget.studentData['student_id']}');
    print('Quiz ID: $quizId');
    print('Answers count: ${answers.length}');

    try {
      final response = await http.post(
        Uri.parse(Api.get_quiz_questions),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(requestData),
      );

      // Debug: Print response details
      print('Response status: ${response.statusCode}');
      print('Response body: ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] == true) {
          _showMessage('Answers submitted successfully! 🎉', isError: false);
          // Clear selections after successful submission
          _clearQuizSelections(quizId, questions);
        } else if (data['error'] != null) {
          _showMessage(data['error'], isError: true);
        } else {
          _showMessage(
            'Failed to submit answers. Please try again.',
            isError: true,
          );
        }
      } else {
        _showMessage('Server error. Please try again later.', isError: true);
      }
    } catch (e) {
      print('Exception: $e');
      _showMessage(
        'Network error. Please check your connection.',
        isError: true,
      );
    } finally {
      setState(() {
        _submittingQuizIds.remove(quizId);
      });
    }
  }

  void _clearQuizSelections(int quizId, List<dynamic> questions) {
    for (var q in questions) {
      selectedOptionIds.remove(q['id']);
      shortAnswers.remove(q['id']);
      textControllers[q['id']]?.clear();
    }
  }

  void _showMessage(String message, {required bool isError}) {
    setState(() {
      if (isError) {
        _errorMessage = message;
        _successMessage = null;
      } else {
        _successMessage = message;
        _errorMessage = null;
      }
    });

    // Auto-clear messages after 5 seconds
    Future.delayed(const Duration(seconds: 5), () {
      if (mounted) {
        _clearMessages();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Available Quizzes',
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        backgroundColor: const Color(0xFF3E8EDE),
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      drawer: StudentDrawer(studentData: widget.studentData),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF3E8EDE), Color(0xFF2E5F8E)],
          ),
        ),
        child: Column(
          children: [
            // Messages Section
            if (_errorMessage != null || _successMessage != null)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                margin: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: _errorMessage != null
                      ? Colors.red.shade50
                      : Colors.green.shade50,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: _errorMessage != null
                        ? Colors.red.shade200
                        : Colors.green.shade200,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      _errorMessage != null
                          ? Icons.error_outline
                          : Icons.check_circle_outline,
                      color: _errorMessage != null ? Colors.red : Colors.green,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        _errorMessage ?? _successMessage ?? '',
                        style: TextStyle(
                          color: _errorMessage != null
                              ? Colors.red.shade700
                              : Colors.green.shade700,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: _clearMessages,
                      color: _errorMessage != null ? Colors.red : Colors.green,
                    ),
                  ],
                ),
              ),

            // Main Content
            Expanded(
              child: Container(
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(30),
                    topRight: Radius.circular(30),
                  ),
                ),
                child: _isLoading
                    ? const Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            CircularProgressIndicator(
                              valueColor: AlwaysStoppedAnimation<Color>(
                                Color(0xFF3E8EDE),
                              ),
                            ),
                            SizedBox(height: 16),
                            Text(
                              'Loading quizzes...',
                              style: TextStyle(
                                fontSize: 16,
                                color: Colors.grey,
                              ),
                            ),
                          ],
                        ),
                      )
                    : _quizzes.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.quiz_outlined,
                              size: 80,
                              color: Colors.grey.shade400,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'No quizzes available',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w600,
                                color: Colors.grey.shade600,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Check back later for new quizzes',
                              style: TextStyle(
                                fontSize: 16,
                                color: Colors.grey.shade500,
                              ),
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.all(20),
                        itemCount: _quizzes.length,
                        itemBuilder: (context, index) {
                          final quiz = _quizzes[index];
                          final quizId = quiz['id'] is int
                              ? quiz['id']
                              : int.tryParse(quiz['id'].toString()) ?? 0;
                          final isExpanded = _expandedQuizIds.contains(quizId);
                          final isSubmitting = _submittingQuizIds.contains(
                            quizId,
                          );
                          final questions = _quizQuestions[quizId] ?? [];

                          return Container(
                            margin: const EdgeInsets.only(bottom: 16),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.1),
                                  blurRadius: 10,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: Column(
                              children: [
                                // Quiz Header
                                InkWell(
                                  onTap: () => _onQuizTap(quizId, quiz),
                                  borderRadius: const BorderRadius.vertical(
                                    top: Radius.circular(16),
                                  ),
                                  child: Container(
                                    padding: const EdgeInsets.all(20),
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        colors: isExpanded
                                            ? [
                                                const Color(0xFF3E8EDE),
                                                const Color(0xFF2E5F8E),
                                              ]
                                            : [
                                                Colors.white,
                                                Colors.grey.shade50,
                                              ],
                                      ),
                                      borderRadius: const BorderRadius.vertical(
                                        top: Radius.circular(16),
                                      ),
                                    ),
                                    child: Row(
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.all(12),
                                          decoration: BoxDecoration(
                                            color: isExpanded
                                                ? Colors.white
                                                : const Color(0xFF3E8EDE),
                                            borderRadius: BorderRadius.circular(
                                              12,
                                            ),
                                          ),
                                          child: Icon(
                                            Icons.quiz,
                                            color: isExpanded
                                                ? const Color(0xFF3E8EDE)
                                                : Colors.white,
                                            size: 24,
                                          ),
                                        ),
                                        const SizedBox(width: 16),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                quiz['title'] ?? 'Quiz',
                                                style: TextStyle(
                                                  fontSize: 18,
                                                  fontWeight: FontWeight.bold,
                                                  color: isExpanded
                                                      ? Colors.white
                                                      : Colors.black87,
                                                ),
                                              ),
                                              const SizedBox(height: 4),
                                              Text(
                                                'Subject: ${quiz['subject_name'] ?? ''}',
                                                style: TextStyle(
                                                  fontSize: 14,
                                                  color: isExpanded
                                                      ? Colors.white70
                                                      : Colors.grey.shade600,
                                                ),
                                              ),
                                              Text(
                                                'Duration: ${quiz['time_duration'] ?? ''} min • By: ${quiz['teacher_name'] ?? ''}',
                                                style: TextStyle(
                                                  fontSize: 12,
                                                  color: isExpanded
                                                      ? Colors.white60
                                                      : Colors.grey.shade500,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        Icon(
                                          isExpanded
                                              ? Icons.expand_less
                                              : Icons.expand_more,
                                          color: isExpanded
                                              ? Colors.white
                                              : Colors.grey.shade600,
                                          size: 28,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),

                                // Quiz Questions
                                if (isExpanded)
                                  Container(
                                    padding: const EdgeInsets.all(20),
                                    child: questions.isEmpty
                                        ? const Center(
                                            child: Padding(
                                              padding: EdgeInsets.all(20),
                                              child: Text(
                                                'No questions available for this quiz.',
                                                style: TextStyle(
                                                  fontSize: 16,
                                                  color: Colors.grey,
                                                ),
                                              ),
                                            ),
                                          )
                                        : Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                'Questions (${questions.length})',
                                                style: const TextStyle(
                                                  fontSize: 18,
                                                  fontWeight: FontWeight.bold,
                                                  color: Colors.black87,
                                                ),
                                              ),
                                              const SizedBox(height: 16),
                                              ...questions.asMap().entries.map(
                                                (entry) => _buildQuestionWidget(
                                                  entry.value,
                                                  entry.key + 1,
                                                ),
                                              ),
                                              const SizedBox(height: 20),
                                              SizedBox(
                                                width: double.infinity,
                                                height: 50,
                                                child: ElevatedButton(
                                                  style: ElevatedButton.styleFrom(
                                                    backgroundColor:
                                                        const Color(0xFF3E8EDE),
                                                    shape: RoundedRectangleBorder(
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                            12,
                                                          ),
                                                    ),
                                                    elevation: 2,
                                                  ),
                                                  onPressed: isSubmitting
                                                      ? null
                                                      : () => _submitAnswers(
                                                          quizId,
                                                          questions,
                                                        ),
                                                  child: isSubmitting
                                                      ? const Row(
                                                          mainAxisAlignment:
                                                              MainAxisAlignment
                                                                  .center,
                                                          children: [
                                                            SizedBox(
                                                              width: 20,
                                                              height: 20,
                                                              child: CircularProgressIndicator(
                                                                strokeWidth: 2,
                                                                valueColor:
                                                                    AlwaysStoppedAnimation<
                                                                      Color
                                                                    >(
                                                                      Colors
                                                                          .white,
                                                                    ),
                                                              ),
                                                            ),
                                                            SizedBox(width: 12),
                                                            Text(
                                                              'Submitting...',
                                                              style: TextStyle(
                                                                fontSize: 16,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w600,
                                                                color: Colors
                                                                    .white,
                                                              ),
                                                            ),
                                                          ],
                                                        )
                                                      : const Text(
                                                          'Submit Answers',
                                                          style: TextStyle(
                                                            fontSize: 16,
                                                            fontWeight:
                                                                FontWeight.w600,
                                                            color: Colors.white,
                                                          ),
                                                        ),
                                                ),
                                              ),
                                            ],
                                          ),
                                  ),
                              ],
                            ),
                          );
                        },
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuestionWidget(dynamic question, int questionNumber) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Question Header
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFF3E8EDE),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  'Q$questionNumber',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  question['question_text'] ?? '',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.orange.shade100,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '${question['marks']} marks',
                  style: TextStyle(
                    color: Colors.orange.shade800,
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Question Type Badge
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: _getQuestionTypeColor(
                question['question_type'],
              ).withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              _getQuestionTypeLabel(question['question_type']),
              style: TextStyle(
                color: _getQuestionTypeColor(question['question_type']),
                fontWeight: FontWeight.w500,
                fontSize: 12,
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Question Options/Answer Field
          if (question['question_type'] == 'multiple_choice' ||
              question['question_type'] == 'true_false')
            ...((question['options'] as List?) ?? []).map(
              (option) => _buildOptionWidget(question, option),
            ),

          if (question['question_type'] == 'short_answer')
            _buildShortAnswerWidget(question),
        ],
      ),
    );
  }

  Widget _buildOptionWidget(dynamic question, dynamic option) {
    final isSelected = selectedOptionIds[question['id']] == option['id'];

    return GestureDetector(
      onTap: () {
        setState(() {
          selectedOptionIds[question['id']] = option['id'];
        });
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected
              ? const Color(0xFF3E8EDE).withOpacity(0.1)
              : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? const Color(0xFF3E8EDE) : Colors.grey.shade300,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isSelected
                    ? const Color(0xFF3E8EDE)
                    : Colors.transparent,
                border: Border.all(
                  color: isSelected
                      ? const Color(0xFF3E8EDE)
                      : Colors.grey.shade400,
                  width: 2,
                ),
              ),
              child: isSelected
                  ? const Icon(Icons.check, color: Colors.white, size: 16)
                  : null,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                option['option_text'] ?? '',
                style: TextStyle(
                  fontSize: 15,
                  color: isSelected ? const Color(0xFF3E8EDE) : Colors.black87,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildShortAnswerWidget(dynamic question) {
    if (!textControllers.containsKey(question['id'])) {
      textControllers[question['id']] = TextEditingController();
    }

    return TextField(
      controller: textControllers[question['id']],
      maxLines: 3,
      decoration: InputDecoration(
        hintText: 'Type your answer here...',
        hintStyle: TextStyle(color: Colors.grey.shade500),
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFF3E8EDE), width: 2),
        ),
        contentPadding: const EdgeInsets.all(16),
      ),
      style: const TextStyle(fontSize: 15),
    );
  }

  Color _getQuestionTypeColor(String? questionType) {
    switch (questionType) {
      case 'multiple_choice':
        return Colors.blue;
      case 'true_false':
        return Colors.green;
      case 'short_answer':
        return Colors.orange;
      default:
        return Colors.grey;
    }
  }

  String _getQuestionTypeLabel(String? questionType) {
    switch (questionType) {
      case 'multiple_choice':
        return 'Multiple Choice';
      case 'true_false':
        return 'True/False';
      case 'short_answer':
        return 'Short Answer';
      default:
        return 'Unknown';
    }
  }
}
