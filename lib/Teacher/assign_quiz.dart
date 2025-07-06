// Assign Quiz Page for Teachers
// Allows a teacher to create a quiz for their assigned subjects
import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../api/api.dart';

class AssignQuizPage extends StatefulWidget {
  final int teacherId;
  const AssignQuizPage({super.key, required this.teacherId});

  @override
  State<AssignQuizPage> createState() => _AssignQuizPageState();
}

class _AssignQuizPageState extends State<AssignQuizPage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _durationController = TextEditingController();

  List<Map<String, dynamic>> _subjects = [];
  int? _selectedSubjectId;
  bool _isLoading = false;
  String? _errorMessage;
  String? _successMessage;

  @override
  void initState() {
    super.initState();
    _fetchAssignedSubjects();
  }

  Future<void> _fetchAssignedSubjects() async {
    setState(() {
      _isLoading = true;
    });
    try {
      final response = await http.post(
        Uri.parse(Api.get_teacher_subjects),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'teacher_id': widget.teacherId}),
      );
      if (response.statusCode == 200) {
        final List data = jsonDecode(response.body);
        setState(() {
          _subjects = List<Map<String, dynamic>>.from(data);
        });
      } else {
        setState(() {
          _errorMessage = 'Failed to load subjects';
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Error loading subjects';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _submitQuiz() async {
    if (!_formKey.currentState!.validate() || _selectedSubjectId == null) {
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
      _successMessage = null;
    });

    try {
      print(
        'Sending: ${jsonEncode({'title': _titleController.text.trim(), 'time_duration': int.parse(_durationController.text.trim()), 'teacher_id': widget.teacherId, 'subject_id': _selectedSubjectId})}',
      );
      final response = await http.post(
        Uri.parse(Api.assign_quizzes),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'title': _titleController.text.trim(),
          'time_duration': int.parse(_durationController.text.trim()),
          'teacher_id': widget.teacherId,
          'subject_id': _selectedSubjectId,
        }),
      );
      print('Response: ${response.body}');
      final data = jsonDecode(response.body);
      if (response.statusCode == 201) {
        setState(() {
          _successMessage = data['message'];
          _titleController.clear();
          _durationController.clear();
          _selectedSubjectId = null;
        });
      } else {
        setState(() {
          _errorMessage = data['error'] ?? 'Failed to create quiz';
          if (data['details'] != null) {
            _errorMessage =
                '${_errorMessage ?? ''}\nDetails: ${data['details']}';
          }
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Error submitting quiz';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Assign Quiz'),
        backgroundColor: const Color(0xFF3E8EDE),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(20.0),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    if (_errorMessage != null)
                      Container(
                        padding: const EdgeInsets.all(8),
                        color: Colors.red[100],
                        child: Row(
                          children: [
                            const Icon(Icons.error, color: Colors.red),
                            const SizedBox(width: 8),
                            Expanded(child: Text(_errorMessage!)),
                          ],
                        ),
                      ),
                    if (_successMessage != null)
                      Container(
                        padding: const EdgeInsets.all(8),
                        color: Colors.green[100],
                        child: Row(
                          children: [
                            const Icon(Icons.check_circle, color: Colors.green),
                            const SizedBox(width: 8),
                            Expanded(child: Text(_successMessage!)),
                          ],
                        ),
                      ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<int>(
                      value: _selectedSubjectId,
                      items: _subjects
                          .map(
                            (subject) => DropdownMenuItem<int>(
                              value: subject['id'],
                              child: Text(subject['subject_name']),
                            ),
                          )
                          .toList(),
                      onChanged: (value) {
                        setState(() {
                          _selectedSubjectId = value;
                        });
                      },
                      decoration: const InputDecoration(
                        labelText: 'Select Subject',
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) =>
                          value == null ? 'Please select a subject' : null,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _titleController,
                      decoration: const InputDecoration(
                        labelText: 'Quiz Title',
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) => value == null || value.isEmpty
                          ? 'Enter quiz title'
                          : null,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _durationController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Time Duration (minutes)',
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Enter time duration';
                        }
                        final n = int.tryParse(value);
                        if (n == null || n <= 0) {
                          return 'Enter a valid number';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 24),
                    ElevatedButton(
                      onPressed: _isLoading ? null : _submitQuiz,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF3E8EDE),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(
                        'Create Quiz',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
