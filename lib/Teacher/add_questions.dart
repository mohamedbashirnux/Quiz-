import 'package:flutter/material.dart';
import 'dart:convert';
/// The above Dart code is importing the `http` package with an alias `http`. This package is commonly
/// used for making HTTP requests in Dart applications.
/// The above Dart code is importing the `http` package with an alias `http`. This package is commonly
/// used for making HTTP requests in Dart applications.
import 'package:http/http.dart' as http;
import '../api/api.dart';

class AddQuestionPage extends StatefulWidget {
  final int teacherId;
  const AddQuestionPage({super.key, required this.teacherId});

  @override
  State<AddQuestionPage> createState() => _AddQuestionPageState();
}

class _AddQuestionPageState extends State<AddQuestionPage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _questionController = TextEditingController();
  final TextEditingController _marksController = TextEditingController(
    text: '1',
  );
  String _questionType = 'short_answer';
  bool _isLoading = false;
  String? _errorMessage;
  String? _successMessage;

  List<Map<String, dynamic>> _quizzes = [];
  int? _selectedQuizId;

  // Options management
  List<Map<String, dynamic>> _options = [];
  List<TextEditingController> _optionControllers = [];
  List<bool> _correctOptions = [];

  @override
  void initState() {
    super.initState();
    _fetchQuizzes();
    _initializeOptions();
  }

  void _initializeOptions() {
    _options = [];
    _optionControllers = [];
    _correctOptions = [];

    if (_questionType == 'true_false') {
      _addOption('True', false);
      _addOption('False', false);
    } else if (_questionType == 'multiple_choice') {
      _addOption('', false);
      _addOption('', false);
      _addOption('', false);
      _addOption('', false);
    }
  }

  void _addOption(String text, bool isCorrect) {
    setState(() {
      _optionControllers.add(TextEditingController(text: text));
      _correctOptions.add(isCorrect);
    });
  }

  void _removeOption(int index) {
    setState(() {
      _optionControllers.removeAt(index);
      _correctOptions.removeAt(index);
    });
  }

  void _addNewOption() {
    setState(() {
      _optionControllers.add(TextEditingController());
      _correctOptions.add(false);
    });
  }

  Future<void> _fetchQuizzes() async {
    setState(() {
      _isLoading = true;
    });
    try {
      final response = await http.post(
        Uri.parse(
          Api.get_teacher_quizzes,
        ), // Add this endpoint in your api.dart
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'teacher_id': widget.teacherId}),
      );
      if (response.statusCode == 200) {
        final List data = jsonDecode(response.body);
        setState(() {
          _quizzes = List<Map<String, dynamic>>.from(data);
        });
      } else {
        setState(() {
          _errorMessage = 'Failed to load quizzes';
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Error loading quizzes';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _submitQuestion() async {
    if (!_formKey.currentState!.validate() || _selectedQuizId == null) return;

    // Validate options for multiple choice and true/false
    if (_questionType == 'multiple_choice' || _questionType == 'true_false') {
      int correctCount = 0;
      for (int i = 0; i < _optionControllers.length; i++) {
        if (_optionControllers[i].text.trim().isEmpty) {
          setState(() {
            _errorMessage = 'No option can be left blank.';
          });
          return;
        }
        if (_correctOptions[i]) correctCount++;
      }
      if (correctCount != 1) {
        setState(() {
          _errorMessage = 'Please select exactly one correct option.';
        });
        return;
      }
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
      _successMessage = null;
    });

    try {
      // Prepare options data
      List<Map<String, dynamic>> optionsData = [];
      if (_questionType == 'multiple_choice' || _questionType == 'true_false') {
        for (int i = 0; i < _optionControllers.length; i++) {
          if (_optionControllers[i].text.trim().isNotEmpty) {
            optionsData.add({
              'text': _optionControllers[i].text.trim(),
              'is_correct': _correctOptions[i],
            });
          }
        }
      }

      final response = await http.post(
        Uri.parse(Api.add_question),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'quiz_id': _selectedQuizId,
          'question_text': _questionController.text.trim(),
          'question_type': _questionType,
          'marks': int.parse(_marksController.text.trim()),
          'options': optionsData,
        }),
      );
      final data = jsonDecode(response.body);
      if (response.statusCode == 201) {
        setState(() {
          _successMessage = data['message'];
          _questionController.clear();
          _marksController.text = '1';
          _questionType = 'short_answer';
          _initializeOptions();
        });
      } else {
        setState(() {
          _errorMessage = data['error'] ?? 'Failed to add question';
          if (data['details'] != null) {
            _errorMessage =
                '${_errorMessage ?? ''}\nDetails: ${data['details']}';
          }
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Error submitting question';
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
        title: const Text('Add Question'),
        backgroundColor: const Color(0xFF3E8EDE),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20.0),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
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
                      value: _selectedQuizId,
                      items: _quizzes
                          .map(
                            (quiz) => DropdownMenuItem<int>(
                              value: quiz['id'],
                              child: Text(
                                '${quiz['title']} (Subject: ${quiz['subject_name']})',
                              ),
                            ),
                          )
                          .toList(),
                      onChanged: (value) {
                        setState(() {
                          _selectedQuizId = value;
                        });
                      },
                      decoration: const InputDecoration(
                        labelText: 'Select Quiz',
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) =>
                          value == null ? 'Please select a quiz' : null,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _questionController,
                      decoration: const InputDecoration(
                        labelText: 'Question Text',
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) => value == null || value.isEmpty
                          ? 'Enter question text'
                          : null,
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String>(
                      value: _questionType,
                      items: const [
                        DropdownMenuItem(
                          value: 'short_answer',
                          child: Text('Short Answer'),
                        ),
                        DropdownMenuItem(
                          value: 'multiple_choice',
                          child: Text('Multiple Choice'),
                        ),
                        DropdownMenuItem(
                          value: 'true_false',
                          child: Text('True/False'),
                        ),
                      ],
                      onChanged: (value) {
                        setState(() {
                          _questionType = value!;
                          _initializeOptions();
                        });
                      },
                      decoration: const InputDecoration(
                        labelText: 'Question Type',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _marksController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Marks',
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Enter marks';
                        }
                        final n = int.tryParse(value);
                        if (n == null || n <= 0) {
                          return 'Enter a valid number';
                        }
                        return null;
                      },
                    ),

                    // Options section for multiple choice and true/false
                    if (_questionType == 'multiple_choice' ||
                        _questionType == 'true_false') ...[
                      const SizedBox(height: 24),
                      Text(
                        'Options',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.grey[700],
                        ),
                      ),
                      const SizedBox(height: 8),
                      ...List.generate(_optionControllers.length, (index) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12.0),
                          child: Row(
                            children: [
                              Expanded(
                                child: TextFormField(
                                  controller: _optionControllers[index],
                                  enabled: _questionType != 'true_false',
                                  decoration: InputDecoration(
                                    labelText: 'Option ${index + 1}',
                                    border: const OutlineInputBorder(),
                                  ),
                                  validator: (value) {
                                    if (_questionType == 'true_false') {
                                      return null;
                                    }
                                    if (value == null || value.isEmpty) {
                                      return 'Enter option text';
                                    }
                                    return null;
                                  },
                                ),
                              ),
                              const SizedBox(width: 12),
                              Radio<int>(
                                value: index,
                                groupValue: _correctOptions.indexOf(true),
                                onChanged: (int? selected) {
                                  setState(() {
                                    for (
                                      int i = 0;
                                      i < _correctOptions.length;
                                      i++
                                    ) {
                                      _correctOptions[i] = (i == selected);
                                    }
                                  });
                                },
                              ),
                              const Text('Correct'),
                              if (_questionType == 'multiple_choice' &&
                                  _optionControllers.length > 2)
                                IconButton(
                                  icon: const Icon(
                                    Icons.delete,
                                    color: Colors.red,
                                  ),
                                  onPressed: () => _removeOption(index),
                                ),
                            ],
                          ),
                        );
                      }),
                      if (_questionType == 'multiple_choice')
                        TextButton.icon(
                          onPressed: _addNewOption,
                          icon: const Icon(Icons.add),
                          label: const Text('Add Option'),
                        ),
                    ],

                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _isLoading ? null : _submitQuestion,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF3E8EDE),
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text(
                          'Add Question',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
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
