import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../api/api.dart';
import '../../scaffold/admin_drawer.dart';

class AddAllocateScreen extends StatefulWidget {
  const AddAllocateScreen({super.key});

  @override
  State<AddAllocateScreen> createState() => _AddAllocateScreenState();
}

class _AddAllocateScreenState extends State<AddAllocateScreen> {
  // Data lists
  List<Map<String, dynamic>> _allocations = [];
  List<Map<String, dynamic>> _classes = [];

  // Loading states
  bool _isLoadingClasses = false;
  bool _isLoadingAllocations = false;

  // Filter state
  final List<String> _educationLevelOptions = const [
    'Primary',
    'Middle',
    'High',
  ];
  String? _selectedEducationLevel;
  int? _selectedClassId;
  String? _selectedClassName;

  @override
  void initState() {
    super.initState();
    // Set initial education level and fetch corresponding classes
    _selectedEducationLevel = _educationLevelOptions.first;
    _fetchClasses();
  }

  Future<void> _fetchClasses() async {
    if (_selectedEducationLevel == null) return;

    setState(() {
      _isLoadingClasses = true;
      _classes = [];
      _allocations = [];
      _selectedClassId = null;
    });

    try {
      final url =
          '${Api.show_class}?education_level=${Uri.encodeComponent(_selectedEducationLevel!)}';
      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        setState(() {
          _classes = List<Map<String, dynamic>>.from(data['classes']);
        });
      }
    } catch (e) {
      // Handle error
    } finally {
      setState(() {
        _isLoadingClasses = false;
      });
    }
  }

  Future<void> _fetchAllocations() async {
    if (_selectedClassId == null) {
      setState(() => _allocations = []);
      return;
    }

    setState(() {
      _isLoadingAllocations = true;
      _allocations = [];
    });

    try {
      // This API endpoint will need to support filtering by class_id
      final url = '${Api.show_teacher_allocations}?class_id=$_selectedClassId';
      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        setState(() {
          _allocations = List<Map<String, dynamic>>.from(data['allocations']);
        });
      }
    } catch (e) {
      // Handle error
    } finally {
      setState(() {
        _isLoadingAllocations = false;
      });
    }
  }

  void _showAllocateSubjectBottomSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _AllocateSubjectForm(
        onAllocationSaved: () {
          // Refresh the allocations for the currently selected class
          if (_selectedClassId != null) {
            _fetchAllocations();
          }
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Allocated Subjects'),
        backgroundColor: const Color(0xFF3E8EDE),
        foregroundColor: Colors.white,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16.0),
            child: ElevatedButton.icon(
              onPressed: _showAllocateSubjectBottomSheet,
              icon: const Icon(Icons.add),
              label: const Text("Allocate"),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: const Color(0xFF3E8EDE),
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
        ],
      ),
      drawer: const AdminDrawer(),
      body: Column(
        children: [
          // Filter Section, just like add_subjects.dart
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              children: [
                DropdownButtonFormField<String>(
                  value: _selectedEducationLevel,
                  decoration: _inputDecoration('Education Level', Icons.school),
                  items: _educationLevelOptions
                      .map(
                        (level) =>
                            DropdownMenuItem(value: level, child: Text(level)),
                      )
                      .toList(),
                  onChanged: (value) {
                    setState(() {
                      _selectedEducationLevel = value;
                      // When education level changes, fetch new classes
                      _fetchClasses();
                    });
                  },
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<int>(
                  value: _selectedClassId,
                  decoration: _inputDecoration('Class', Icons.class_),
                  items: _classes
                      .map(
                        (cls) => DropdownMenuItem<int>(
                          value: int.tryParse(cls['id'].toString()),
                          child: Text(cls['class_name']),
                        ),
                      )
                      .toList(),
                  onChanged: (value) {
                    setState(() {
                      _selectedClassId = value;
                      _selectedClassName = _classes.firstWhere(
                        (c) => c['id'].toString() == value.toString(),
                        orElse: () => {'class_name': ''},
                      )['class_name'];
                      // When class changes, fetch the allocations
                      _fetchAllocations();
                    });
                  },
                ),
              ],
            ),
          ),

          // List Section
          Expanded(child: _buildAllocationList()),
        ],
      ),
    );
  }

  Widget _buildAllocationList() {
    if (_selectedClassId == null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.filter_list, size: 80, color: Colors.grey[400]),
            const SizedBox(height: 16),
            Text(
              "Select a class to view allocations",
              style: TextStyle(fontSize: 18, color: Colors.grey[600]),
            ),
          ],
        ),
      );
    }

    if (_isLoadingAllocations) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_allocations.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.assignment_late_outlined,
              size: 80,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 16),
            Text(
              "No allocations found for $_selectedClassName",
              style: TextStyle(fontSize: 18, color: Colors.grey[600]),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Container(
        padding: const EdgeInsets.all(16.0),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Allocations for $_selectedClassName",
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1A1A1A),
              ),
            ),
            const SizedBox(height: 16),
            Table(
              border: TableBorder.all(
                color: Colors.grey[300]!,
                borderRadius: BorderRadius.circular(8),
              ),
              columnWidths: const {
                0: FlexColumnWidth(2),
                1: FlexColumnWidth(2),
              },
              children: [
                _buildTableHeader(),
                ..._allocations.map((alloc) => _buildTableRow(alloc)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, color: const Color(0xFF3E8EDE)),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      filled: true,
      fillColor: Colors.grey[50],
    );
  }

  TableRow _buildTableHeader() {
    return TableRow(
      decoration: BoxDecoration(
        color: const Color(0xFF3E8EDE).withOpacity(0.1),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(8)),
      ),
      children: const [
        _TableHeaderCell("Teacher"),
        _TableHeaderCell("Subject"),
      ],
    );
  }

  TableRow _buildTableRow(Map<String, dynamic> allocation) {
    return TableRow(
      children: [
        _TableCell(allocation['teacher_name'] ?? 'N/A'),
        _TableCell(allocation['subject_name'] ?? 'N/A'),
      ],
    );
  }
}

class _TableHeaderCell extends StatelessWidget {
  final String text;
  const _TableHeaderCell(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(12.0),
      child: Text(
        text,
        style: const TextStyle(
          fontWeight: FontWeight.bold,
          color: Color(0xFF3E8EDE),
        ),
      ),
    );
  }
}

class _TableCell extends StatelessWidget {
  final String text;
  const _TableCell(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(padding: const EdgeInsets.all(12.0), child: Text(text));
  }
}

class _AllocateSubjectForm extends StatefulWidget {
  final VoidCallback onAllocationSaved;
  const _AllocateSubjectForm({required this.onAllocationSaved});

  @override
  __AllocateSubjectFormState createState() => __AllocateSubjectFormState();
}

class __AllocateSubjectFormState extends State<_AllocateSubjectForm> {
  final _formKey = GlobalKey<FormState>();

  List<Map<String, dynamic>> _classes = [];
  List<Map<String, dynamic>> _subjects = [];
  List<Map<String, dynamic>> _teachers = [];

  String? _selectedEducationLevel;
  int? _selectedClassId;
  int? _selectedSubjectId;
  int? _selectedTeacherId;

  bool _isLoading = false;
  String? _responseMessage;

  final List<String> _educationLevelOptions = const [
    'Primary',
    'Middle',
    'High',
  ];

  @override
  void initState() {
    super.initState();
    _fetchAllTeachers();
    _selectedEducationLevel = _educationLevelOptions.first;
    _fetchClasses();
  }

  Future<void> _fetchAllTeachers() async {
    try {
      final response = await http.get(Uri.parse(Api.show_teacher));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (mounted) {
          setState(() {
            _teachers = List<Map<String, dynamic>>.from(data['teachers']);
          });
        }
      }
    } catch (e) {
      // Handle error
    }
  }

  Future<void> _fetchClasses() async {
    if (_selectedEducationLevel == null) return;

    setState(() {
      _classes = [];
      _subjects = [];
      _selectedClassId = null;
      _selectedSubjectId = null;
    });

    try {
      final url =
          '${Api.show_class}?education_level=${Uri.encodeComponent(_selectedEducationLevel!)}';
      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (mounted) {
          setState(() {
            _classes = List<Map<String, dynamic>>.from(data['classes'])
                .where(
                  (cls) => cls['education_level'] == _selectedEducationLevel,
                )
                .toList();
          });
        }
      }
    } catch (e) {
      // Handle error
    }
  }

  Future<void> _fetchSubjects() async {
    if (_selectedClassId == null) return;

    setState(() {
      _subjects = [];
      _selectedSubjectId = null;
    });

    try {
      final url = '${Api.show_subject}?class_id=$_selectedClassId';
      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (mounted) {
          setState(() {
            _subjects = List<Map<String, dynamic>>.from(data['subjects']);
          });
        }
      }
    } catch (e) {
      // Handle error
    }
  }

  Future<void> _allocateSubjectToTeacher() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isLoading = true;
      _responseMessage = null;
    });

    try {
      final response = await http.post(
        Uri.parse(Api.add_allocate_teacher),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'teacher_id': _selectedTeacherId.toString(),
          'subject_id': _selectedSubjectId.toString(),
        }),
      );

      final responseData = jsonDecode(response.body);

      if (response.statusCode == 201) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(responseData['message'] ?? 'Allocation successful!'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context); // Close the modal
        widget.onAllocationSaved(); // Refresh the list
      } else {
        setState(() {
          _responseMessage =
              responseData['error'] ?? 'An unknown error occurred.';
        });
      }
    } catch (e) {
      setState(() {
        _responseMessage = 'Connection Error: ${e.toString()}';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
        ),
        padding: const EdgeInsets.all(20),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Handle bar
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 20),
              // Form content
              _buildForm(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildForm() {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Row(
            children: [
              Icon(Icons.assignment_ind, color: Color(0xFF3E8EDE), size: 32),
              SizedBox(width: 16),
              Text(
                "Allocate Subject",
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 30),
          DropdownButtonFormField<String>(
            value: _selectedEducationLevel,
            items: _educationLevelOptions
                .map(
                  (level) => DropdownMenuItem(value: level, child: Text(level)),
                )
                .toList(),
            onChanged: (value) {
              setState(() {
                _selectedEducationLevel = value;
                _fetchClasses();
              });
            },
            decoration: _inputDecoration('Education Level', Icons.school),
            validator: (value) => value == null ? 'Required.' : null,
          ),
          const SizedBox(height: 20),
          DropdownButtonFormField<int>(
            value: _selectedClassId,
            items: _classes
                .map(
                  (cls) => DropdownMenuItem<int>(
                    value: int.tryParse(cls['id'].toString()),
                    child: Text(cls['class_name']),
                  ),
                )
                .toList(),
            onChanged: (value) {
              setState(() {
                _selectedClassId = value;
                _fetchSubjects();
              });
            },
            decoration: _inputDecoration('Class', Icons.class_),
            validator: (value) => value == null ? 'Required.' : null,
          ),
          const SizedBox(height: 20),
          DropdownButtonFormField<int>(
            value: _selectedSubjectId,
            items: _subjects
                .map(
                  (sub) => DropdownMenuItem<int>(
                    value: int.tryParse(sub['id'].toString()),
                    child: Text(sub['subject_name']),
                  ),
                )
                .toList(),
            onChanged: (value) {
              setState(() {
                _selectedSubjectId = value;
              });
            },
            decoration: _inputDecoration('Subject', Icons.book),
            validator: (value) => value == null ? 'Required.' : null,
          ),
          const SizedBox(height: 20),
          DropdownButtonFormField<int>(
            value: _selectedTeacherId,
            items: _teachers
                .map(
                  (teacher) => DropdownMenuItem<int>(
                    value: int.tryParse(teacher['id'].toString()),
                    child: Text(teacher['full_name']),
                  ),
                )
                .toList(),
            onChanged: (value) {
              setState(() {
                _selectedTeacherId = value;
              });
            },
            decoration: _inputDecoration('Teacher', Icons.person),
            validator: (value) => value == null ? 'Required.' : null,
          ),
          const SizedBox(height: 30),
          if (_responseMessage != null) ...[
            Text(
              _responseMessage!,
              style: TextStyle(
                color: Colors.red[700],
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
          ],
          ElevatedButton(
            onPressed: _isLoading ? null : _allocateSubjectToTeacher,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF3E8EDE),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
            child: _isLoading
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(color: Colors.white),
                  )
                : const Text("Allocate Subject"),
          ),
        ],
      ),
    );
  }

  InputDecoration _inputDecoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, color: const Color(0xFF3E8EDE)),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
      filled: true,
      fillColor: Colors.grey[50],
    );
  }
}
