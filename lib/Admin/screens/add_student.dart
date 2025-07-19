import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../api/api.dart';
import '../../scaffold/admin_drawer.dart';

class AddStudentScreen extends StatefulWidget {
  const AddStudentScreen({super.key});

  @override
  State<AddStudentScreen> createState() => _AddStudentScreenState();
}

class _AddStudentScreenState extends State<AddStudentScreen> {
  final _formKey = GlobalKey<FormState>();
  final _studentIdController = TextEditingController();
  final _fullNameController = TextEditingController();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  final _parentPhoneController = TextEditingController();
  final _dobController = TextEditingController();

  List<Map<String, dynamic>> _students = [];
  bool _isLoadingStudents = false;
  final List<String> _educationLevels = const ['Primary', 'Middle', 'High'];
  String? _selectedEducationLevel;
  List<Map<String, dynamic>> _classes = [];
  int? _selectedClassId;
  String? _selectedClassName;

  @override
  void initState() {
    super.initState();
    _selectedEducationLevel = null;
  }

  Future<void> _fetchClassesForFilter() async {
    setState(() {
      _classes = [];
      _selectedClassId = null;
      _students = [];
    });

    if (_selectedEducationLevel == null) return;

    try {
      String url =
          '${Api.show_class}?education_level=${Uri.encodeComponent(_selectedEducationLevel!)}';
      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        setState(() {
          _classes = List<Map<String, dynamic>>.from(data['classes'])
              .where((cls) => cls['education_level'] == _selectedEducationLevel)
              .toList();
        });
      }
    } catch (e) {
      setState(() => _classes = []);
    }
  }

  Future<void> _fetchStudents() async {
    if (_selectedClassId == null) {
      setState(() => _students = []);
      return;
    }

    setState(() => _isLoadingStudents = true);

    try {
      final response = await http.get(
        Uri.parse('${Api.show_student}?class_id=$_selectedClassId'),
      );
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        setState(() {
          _students = List<Map<String, dynamic>>.from(data['students']);
        });
      }
    } catch (e) {
      // Handle error
    } finally {
      setState(() => _isLoadingStudents = false);
    }
  }

  void _showCreateStudentBottomSheet() {
    _studentIdController.clear();
    _fullNameController.clear();
    _usernameController.clear();
    _passwordController.clear();
    _parentPhoneController.clear();
    _dobController.clear();

    String? modalEducationLevel;
    int? modalClassId;
    String? modalSelectedGender;
    List<Map<String, dynamic>> modalClasses = [];
    String? modalResponseMessage;
    bool modalIsLoading = false;

    Future<List<Map<String, dynamic>>> fetchClassesForModal(
      String level,
    ) async {
      try {
        final url =
            '${Api.show_class}?education_level=${Uri.encodeComponent(level)}';
        final response = await http.get(Uri.parse(url));
        if (response.statusCode == 200) {
          final data = jsonDecode(response.body);
          return List<Map<String, dynamic>>.from(
            data['classes'],
          ).where((cls) => cls['education_level'] == level).toList();
        }
      } catch (e) {
        // Handle error if needed
      }
      return [];
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) => Container(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
            left: 20,
            right: 20,
            top: 20,
          ),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFF3E8EDE).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.person_add,
                        color: Color(0xFF3E8EDE),
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 16),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Add Student",
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF1A1A1A),
                            ),
                          ),
                          Text(
                            "Register a new student",
                            style: TextStyle(fontSize: 14, color: Colors.grey),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 30),
                Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      DropdownButtonFormField<String>(
                        value: modalEducationLevel,
                        items: _educationLevels
                            .map(
                              (level) => DropdownMenuItem(
                                value: level,
                                child: Text(level),
                              ),
                            )
                            .toList(),
                        onChanged: (value) async {
                          if (value != null) {
                            setModalState(() {
                              modalEducationLevel = value;
                              modalClassId = null;
                              modalClasses = [];
                            });
                            final classes = await fetchClassesForModal(value);
                            setModalState(() => modalClasses = classes);
                          }
                        },
                        decoration: InputDecoration(
                          labelText: "Education Level",
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        validator: (v) =>
                            v == null ? 'Please select a level' : null,
                      ),
                      const SizedBox(height: 20),
                      DropdownButtonFormField<int>(
                        value: modalClassId,
                        items: modalClasses
                            .map(
                              (cls) => DropdownMenuItem<int>(
                                value: cls['id'],
                                child: Text(cls['class_name']),
                              ),
                            )
                            .toList(),
                        onChanged: (value) =>
                            setModalState(() => modalClassId = value),
                        decoration: InputDecoration(
                          labelText: "Class",
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        validator: (v) =>
                            v == null ? 'Please select a class' : null,
                      ),
                      const SizedBox(height: 20),
                      TextFormField(
                        controller: _studentIdController,
                        decoration: InputDecoration(
                          labelText: "Student ID",
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        validator: (v) => v == null || v.isEmpty
                            ? 'Student ID is required'
                            : null,
                      ),
                      const SizedBox(height: 20),
                      TextFormField(
                        controller: _fullNameController,
                        decoration: InputDecoration(
                          labelText: "Full Name",
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        validator: (v) => v == null || v.isEmpty
                            ? 'Full Name is required'
                            : null,
                      ),
                      const SizedBox(height: 20),
                      TextFormField(
                        controller: _usernameController,
                        decoration: InputDecoration(
                          labelText: "Username",
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        validator: (v) => v == null || v.isEmpty
                            ? 'Username is required'
                            : null,
                      ),
                      const SizedBox(height: 20),
                      TextFormField(
                        controller: _passwordController,
                        obscureText: true,
                        decoration: InputDecoration(
                          labelText: "Password",
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        validator: (v) => v == null || v.isEmpty
                            ? 'Password is required'
                            : null,
                      ),
                      const SizedBox(height: 20),
                      DropdownButtonFormField<String>(
                        value: modalSelectedGender,
                        items: const [
                          DropdownMenuItem(value: 'Male', child: Text('Male')),
                          DropdownMenuItem(
                            value: 'Female',
                            child: Text('Female'),
                          ),
                        ],
                        onChanged: (value) =>
                            setModalState(() => modalSelectedGender = value),
                        decoration: InputDecoration(
                          labelText: "Gender",
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        validator: (v) =>
                            v == null ? 'Gender is required' : null,
                      ),
                      const SizedBox(height: 20),
                      TextFormField(
                        controller: _dobController,
                        readOnly: true,
                        decoration: InputDecoration(
                          labelText: "Date of Birth",
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        onTap: () async {
                          final picked = await showDatePicker(
                            context: context,
                            initialDate: DateTime(2010),
                            firstDate: DateTime(1990),
                            lastDate: DateTime.now(),
                          );
                          if (picked != null) {
                            _dobController.text =
                                "${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}";
                          }
                        },
                      ),
                      const SizedBox(height: 20),
                      TextFormField(
                        controller: _parentPhoneController,
                        decoration: InputDecoration(
                          labelText: "Parent Phone (Optional)",
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      if (modalResponseMessage != null)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 16.0),
                          child: Text(
                            modalResponseMessage!,
                            style: TextStyle(
                              color:
                                  modalResponseMessage!.toLowerCase().contains(
                                    "success",
                                  )
                                  ? Colors.green
                                  : Colors.red,
                            ),
                          ),
                        ),
                      const SizedBox(height: 20),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: modalIsLoading
                                  ? null
                                  : () => Navigator.of(context).pop(),
                              child: const Text("Cancel"),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            flex: 2,
                            child: ElevatedButton.icon(
                              icon: modalIsLoading
                                  ? Container()
                                  : const Icon(Icons.person_add),
                              label: modalIsLoading
                                  ? const SizedBox(
                                      height: 20,
                                      width: 20,
                                      child: CircularProgressIndicator(
                                        color: Colors.white,
                                      ),
                                    )
                                  : const Text("Add Student"),
                              onPressed: modalIsLoading
                                  ? null
                                  : () async {
                                      if (_formKey.currentState!.validate()) {
                                        setModalState(() {
                                          modalIsLoading = true;
                                          modalResponseMessage = null;
                                        });

                                        try {
                                          final response = await http.post(
                                            Uri.parse(Api.add_student),
                                            headers: {
                                              'Content-Type':
                                                  'application/json',
                                            },
                                            body: jsonEncode({
                                              'class_id': modalClassId
                                                  .toString(),
                                              'student_id': _studentIdController
                                                  .text
                                                  .trim(),
                                              'full_name': _fullNameController
                                                  .text
                                                  .trim(),
                                              'username': _usernameController
                                                  .text
                                                  .trim(),
                                              'password': _passwordController
                                                  .text
                                                  .trim(),
                                              'gender': modalSelectedGender,
                                              'date_of_birth':
                                                  _dobController.text
                                                      .trim()
                                                      .isEmpty
                                                  ? null
                                                  : _dobController.text.trim(),
                                              'parent_phone':
                                                  _parentPhoneController.text
                                                      .trim(),
                                            }),
                                          );

                                          final data = jsonDecode(
                                            response.body,
                                          );
                                          setModalState(
                                            () => modalResponseMessage =
                                                data['message'] ??
                                                data['error'],
                                          );

                                          if (response.statusCode == 201) {
                                            if (modalClassId ==
                                                _selectedClassId) {
                                              await _fetchStudents();
                                            }
                                            Navigator.pop(context);
                                          }
                                        } catch (e) {
                                          setModalState(
                                            () => modalResponseMessage =
                                                'Connection Error: ${e.toString()}',
                                          );
                                        } finally {
                                          setModalState(
                                            () => modalIsLoading = false,
                                          );
                                        }
                                      }
                                    },
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Students'),
        backgroundColor: const Color(0xFF3E8EDE),
        foregroundColor: Colors.white,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16.0),
            child: ElevatedButton.icon(
              onPressed: _showCreateStudentBottomSheet,
              icon: const Icon(Icons.person_add),
              label: const Text("Add Student"),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: const Color(0xFF3E8EDE),
              ),
            ),
          ),
        ],
      ),
      drawer: const AdminDrawer(),
      body: Column(
        children: [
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
                  items: _educationLevels
                      .map(
                        (level) =>
                            DropdownMenuItem(value: level, child: Text(level)),
                      )
                      .toList(),
                  onChanged: (value) {
                    setState(() {
                      _selectedEducationLevel = value;
                    });
                    _fetchClassesForFilter();
                  },
                  decoration: InputDecoration(
                    labelText: 'Filter by Education Level',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<int>(
                  value: _selectedClassId,
                  items: _classes
                      .map(
                        (cls) => DropdownMenuItem<int>(
                          value: cls['id'],
                          child: Text(cls['class_name']),
                        ),
                      )
                      .toList(),
                  onChanged: (value) {
                    setState(() {
                      _selectedClassId = value;
                      if (value != null) {
                        _selectedClassName = _classes.firstWhere(
                          (c) => c['id'] == value,
                        )['class_name'];
                      }
                    });
                    _fetchStudents();
                  },
                  decoration: InputDecoration(
                    labelText: 'Filter by Class',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: _selectedClassId == null
                ? Center(
                    child: Text(
                      "Please select a class to view students.",
                      style: TextStyle(color: Colors.grey[600], fontSize: 16),
                    ),
                  )
                : _isLoadingStudents
                ? const Center(child: CircularProgressIndicator())
                : _students.isEmpty
                ? Center(
                    child: Text(
                      "No students found for $_selectedClassName.",
                      style: TextStyle(color: Colors.grey[600], fontSize: 16),
                    ),
                  )
                : SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.grey[200]!),
                      ),
                      child: Table(
                        columnWidths: const {
                          0: FlexColumnWidth(2),
                          1: FlexColumnWidth(3),
                          2: FlexColumnWidth(1),
                        },
                        children: [
                          TableRow(
                            decoration: BoxDecoration(
                              color: const Color(0xFF3E8EDE).withOpacity(0.1),
                              borderRadius: const BorderRadius.vertical(
                                top: Radius.circular(12),
                              ),
                            ),
                            children: const [
                              TableCell(
                                child: Padding(
                                  padding: EdgeInsets.all(12),
                                  child: Text(
                                    "Student ID",
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFF3E8EDE),
                                    ),
                                  ),
                                ),
                              ),
                              TableCell(
                                child: Padding(
                                  padding: EdgeInsets.all(12),
                                  child: Text(
                                    "Full Name",
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFF3E8EDE),
                                    ),
                                  ),
                                ),
                              ),
                              TableCell(
                                child: Padding(
                                  padding: EdgeInsets.all(12),
                                  child: Text(
                                    "Actions",
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFF3E8EDE),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          ..._students.map(
                            (student) => TableRow(
                              decoration: BoxDecoration(
                                border: Border(
                                  bottom: BorderSide(color: Colors.grey[200]!),
                                ),
                              ),
                              children: [
                                TableCell(
                                  child: Padding(
                                    padding: const EdgeInsets.all(12),
                                    child: Text(student['student_id'] ?? ''),
                                  ),
                                ),
                                TableCell(
                                  child: Padding(
                                    padding: const EdgeInsets.all(12),
                                    child: Text(student['full_name'] ?? ''),
                                  ),
                                ),
                                TableCell(
                                  child: PopupMenuButton<String>(
                                    onSelected: (value) async {
                                      if (value == 'view') {
                                        _showStudentDetailsDialog(student);
                                      } else if (value == 'edit') {
                                        _showEditStudentDialog(student);
                                      } else if (value == 'delete') {
                                        _confirmDeleteStudent(student);
                                      }
                                    },
                                    itemBuilder: (context) => [
                                      PopupMenuItem(
                                        value: 'view',
                                        child: Row(
                                          children: const [
                                            Icon(Icons.visibility, size: 20),
                                            SizedBox(width: 8),
                                            Text('View Details'),
                                          ],
                                        ),
                                      ),
                                      PopupMenuItem(
                                        value: 'edit',
                                        child: Row(
                                          children: const [
                                            Icon(Icons.edit, size: 20),
                                            SizedBox(width: 8),
                                            Text('Edit'),
                                          ],
                                        ),
                                      ),
                                      PopupMenuItem(
                                        value: 'delete',
                                        child: Row(
                                          children: const [
                                            Icon(
                                              Icons.delete,
                                              color: Colors.red,
                                              size: 20,
                                            ),
                                            SizedBox(width: 8),
                                            Text('Delete'),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  void _showStudentDetailsDialog(Map<String, dynamic> student) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Student Details'),
        content: SingleChildScrollView(
          child: ListBody(
            children: <Widget>[
              _buildDetailRow('Student ID', student['student_id']),
              _buildDetailRow('Full Name', student['full_name']),
              _buildDetailRow('Username', student['username']),
              _buildDetailRow('Gender', student['gender']),
              _buildDetailRow('Date of Birth', student['date_of_birth']),
              _buildDetailRow('Parent Phone', student['parent_phone']),
              _buildDetailRow('Class', student['class_name']),
              _buildDetailRow('Education Level', student['education_level']),
            ],
          ),
        ),
        actions: [
          TextButton(
            child: const Text('Close'),
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
    );
  }

  void _showEditStudentDialog(Map<String, dynamic> student) {
    final _editStudentIdController = TextEditingController(text: student['student_id']);
    final _editFullNameController = TextEditingController(text: student['full_name']);
    final _editUsernameController = TextEditingController(text: student['username']);
    final _editPasswordController = TextEditingController(); // Start empty for optional
    final _editParentPhoneController = TextEditingController(text: student['parent_phone']);
    final _editDobController = TextEditingController(text: student['date_of_birth']);
    String? _editGender = student['gender'];
    int? _editClassId = student['class_id'];
    bool _editLoading = false;
    String? _editError;
    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) => AlertDialog(
            title: const Text('Edit Student'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: _editStudentIdController,
                    decoration: const InputDecoration(labelText: 'Student ID'),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _editFullNameController,
                    decoration: const InputDecoration(labelText: 'Full Name'),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _editUsernameController,
                    decoration: const InputDecoration(labelText: 'Username'),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _editPasswordController,
                    decoration: const InputDecoration(labelText: 'Password (leave blank to keep current)'),
                    obscureText: true,
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    value: _editGender,
                    items: ['Male', 'Female']
                        .map((g) => DropdownMenuItem(
                              value: g,
                              child: Text(g),
                            ))
                        .toList(),
                    onChanged: (value) {
                      setState(() {
                        _editGender = value;
                      });
                    },
                    decoration: const InputDecoration(labelText: 'Gender'),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _editDobController,
                    decoration: const InputDecoration(labelText: 'Date of Birth (YYYY-MM-DD)'),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _editParentPhoneController,
                    decoration: const InputDecoration(labelText: 'Parent Phone'),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<int>(
                    value: _editClassId,
                    items: _classes.map((cls) => DropdownMenuItem<int>(
                          value: cls['id'],
                          child: Text('${cls['class_name']} (${cls['education_level']})'),
                        )).toList(),
                    onChanged: (value) {
                      setState(() {
                        _editClassId = value;
                      });
                    },
                    decoration: const InputDecoration(labelText: 'Class'),
                  ),
                  if (_editError != null) ...[
                    const SizedBox(height: 12),
                    Text(_editError!, style: const TextStyle(color: Colors.red)),
                  ],
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: _editLoading ? null : () => Navigator.pop(context),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: _editLoading
                    ? null
                    : () async {
                        setState(() => _editLoading = true);
                        try {
                          final Map<String, dynamic> body = {
                            'id': student['id'],
                            'student_id': _editStudentIdController.text.trim(),
                            'full_name': _editFullNameController.text.trim(),
                            'username': _editUsernameController.text.trim(),
                            'gender': _editGender,
                            'date_of_birth': _editDobController.text.trim(),
                            'parent_phone': _editParentPhoneController.text.trim(),
                            'class_id': _editClassId,
                          };
                          if (_editPasswordController.text.trim().isNotEmpty) {
                            body['password'] = _editPasswordController.text.trim();
                          }
                          final response = await http.post(
                            Uri.parse(Api.update_student),
                            headers: {
                              'Content-Type': 'application/json',
                              'Accept': 'application/json',
                            },
                            body: jsonEncode(body),
                          );
                          final data = jsonDecode(response.body);
                          if (response.statusCode == 200 && data['success'] == true) {
                            Navigator.pop(context);
                            await _fetchStudents();
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Student updated successfully'), backgroundColor: Colors.green),
                            );
                          } else {
                            setState(() => _editError = data['error'] ?? 'Update failed');
                          }
                        } catch (e) {
                          setState(() => _editError = 'Connection error');
                        } finally {
                          setState(() => _editLoading = false);
                        }
                      },
                child: _editLoading
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                      )
                    : const Text('Save'),
              ),
            ],
          ),
        );
      },
    );
  }

  void _confirmDeleteStudent(Map<String, dynamic> student) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Student'),
        content: Text('Are you sure you want to delete student "${student['full_name']}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirm == true) {
      try {
        final response = await http.post(
          Uri.parse(Api.delete_student),
          headers: {
            'Content-Type': 'application/json',
            'Accept': 'application/json',
          },
          body: jsonEncode({'id': student['id']}),
        );
        final data = jsonDecode(response.body);
        if (response.statusCode == 200 && data['success'] == true) {
          await _fetchStudents();
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Student deleted successfully'), backgroundColor: Colors.green),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(data['error'] ?? 'Delete failed'), backgroundColor: Colors.red),
          );
        }
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Connection error'), backgroundColor: Colors.red),
        );
      }
    }
  }

  Widget _buildDetailRow(String title, dynamic value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('$title: ', style: const TextStyle(fontWeight: FontWeight.bold)),
          Expanded(child: Text(value?.toString() ?? 'N/A')),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _studentIdController.dispose();
    _fullNameController.dispose();
    _usernameController.dispose();
    _passwordController.dispose();
    _parentPhoneController.dispose();
    _dobController.dispose();
    super.dispose();
  }
}
