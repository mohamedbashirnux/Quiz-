import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../api/api.dart';
import '../../scaffold/admin_drawer.dart';

class AddSubjectsScreen extends StatefulWidget {
  const AddSubjectsScreen({super.key});

  @override
  State<AddSubjectsScreen> createState() => _AddSubjectsScreenState();
}

class _AddSubjectsScreenState extends State<AddSubjectsScreen> {
  final _formKey = GlobalKey<FormState>();
  final _subjectNameController = TextEditingController();
  bool _isLoading = false;
  String? _responseMessage;
  List<Map<String, dynamic>> _subjects = [];
  bool _isLoadingSubjects = true;
  final List<String> _educationLevels = const ['Primary', 'Middle', 'High'];
  String? _selectedEducationLevel;
  List<Map<String, dynamic>> _classes = [];
  int? _selectedClassId;
  String? _selectedClassName;

  @override
  void initState() {
    super.initState();
    _selectedEducationLevel = _educationLevels.first;
    _fetchClasses();
  }

  Future<void> _fetchClasses() async {
    setState(() {
      _selectedClassId = null;
      _classes = [];
    });

    try {
      String url = Api.show_class;
      if (_selectedEducationLevel != null) {
        url +=
            '?education_level=${Uri.encodeComponent(_selectedEducationLevel!)}';
      }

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
      setState(() {
        _classes = [];
      });
    }
  }

  Future<void> _fetchSubjects() async {
    if (_selectedClassId == null) {
      setState(() {
        _subjects = [];
        _isLoadingSubjects = false;
      });
      return;
    }

    setState(() {
      _isLoadingSubjects = true;
      _subjects = []; // Clear existing subjects while loading
    });

    try {
      final response = await http.get(
        Uri.parse('${Api.show_subject}?class_id=$_selectedClassId'),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        setState(() {
          _subjects = List<Map<String, dynamic>>.from(data['subjects']);
          _isLoadingSubjects = false;
        });
      } else {
        setState(() {
          _subjects = [];
          _isLoadingSubjects = false;
        });
      }
    } catch (e) {
      setState(() {
        _subjects = [];
        _isLoadingSubjects = false;
      });
    }
  }

  void _showCreateSubjectBottomSheet() {
    _subjectNameController.clear();
    String? modalEducationLevel = _educationLevels.first;
    List<Map<String, dynamic>> modalClasses = [];
    int? modalClassId;

    Future<List<Map<String, dynamic>>> fetchModalClasses() async {
      try {
        String url = Api.show_class;
        if (modalEducationLevel != null) {
          url +=
              '?education_level=${Uri.encodeComponent(modalEducationLevel!)}';
        }
        final response = await http.get(Uri.parse(url));
        if (response.statusCode == 200) {
          final data = jsonDecode(response.body);
          return List<Map<String, dynamic>>.from(data['classes'])
              .where((cls) => cls['education_level'] == modalEducationLevel)
              .toList();
        }
        return [];
      } catch (e) {
        return [];
      }
    }

    setState(() {
      _responseMessage = null;
      _isLoading = false;
    });

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) {
          // Call fetchModalClasses when the modal opens
          fetchModalClasses().then((classes) {
            setModalState(() {
              modalClasses = classes;
            });
          });

          return Container(
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
            ),
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(context).viewInsets.bottom,
              left: 20,
              right: 20,
              top: 20,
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
                          Icons.book,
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
                              "Add Subject",
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF1A1A1A),
                              ),
                            ),
                            Text(
                              "Create a new subject",
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey,
                              ),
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
                        // Education Level Dropdown
                        DropdownButtonFormField<String>(
                          value: modalEducationLevel,
                          decoration: InputDecoration(
                            labelText: 'Education Level',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            prefixIcon: const Icon(
                              Icons.school,
                              color: Color(0xFF3E8EDE),
                            ),
                          ),
                          items: _educationLevels
                              .map(
                                (level) => DropdownMenuItem(
                                  value: level,
                                  child: Text(level),
                                ),
                              )
                              .toList(),
                          onChanged: (value) async {
                            setModalState(() {
                              modalEducationLevel = value;
                              modalClassId = null;
                              modalClasses = [];
                            });

                            if (value != null) {
                              final classes = await fetchModalClasses();
                              setModalState(() {
                                modalClasses = classes;
                              });
                            }
                          },
                        ),
                        const SizedBox(height: 20),

                        // Class Dropdown
                        DropdownButtonFormField<int>(
                          value: modalClassId,
                          decoration: InputDecoration(
                            labelText: 'Class',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            prefixIcon: const Icon(
                              Icons.class_,
                              color: Color(0xFF3E8EDE),
                            ),
                          ),
                          items: modalClasses
                              .map(
                                (cls) => DropdownMenuItem<int>(
                                  value: int.parse(cls['id'].toString()),
                                  child: Text(cls['class_name'].toString()),
                                ),
                              )
                              .toList(),
                          onChanged: (value) {
                            setModalState(() {
                              modalClassId = value;
                            });
                          },
                          validator: (value) {
                            if (value == null) {
                              return 'Please select a class';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 20),

                        TextFormField(
                          controller: _subjectNameController,
                          decoration: InputDecoration(
                            labelText: "Subject Name",
                            hintText: "Enter subject name",
                            prefixIcon: const Icon(
                              Icons.book,
                              color: Color(0xFF3E8EDE),
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(16),
                              borderSide: BorderSide(color: Colors.grey[300]!),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(16),
                              borderSide: BorderSide(color: Colors.grey[300]!),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(16),
                              borderSide: const BorderSide(
                                color: Color(0xFF3E8EDE),
                                width: 2,
                              ),
                            ),
                            filled: true,
                            fillColor: Colors.grey[50],
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Please enter a subject name';
                            }
                            if (value.length < 2) {
                              return 'Subject name must be at least 2 characters';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 20),
                        if (_responseMessage != null) ...[
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color:
                                  _responseMessage!.toLowerCase().contains(
                                    "success",
                                  )
                                  ? Colors.green[50]
                                  : Colors.red[50],
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color:
                                    _responseMessage!.toLowerCase().contains(
                                      "success",
                                    )
                                    ? Colors.green[300]!
                                    : Colors.red[300]!,
                              ),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  _responseMessage!.toLowerCase().contains(
                                        "success",
                                      )
                                      ? Icons.check_circle_outline
                                      : Icons.error_outline,
                                  color:
                                      _responseMessage!.toLowerCase().contains(
                                        "success",
                                      )
                                      ? Colors.green[700]
                                      : Colors.red[700],
                                  size: 20,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    _responseMessage!,
                                    style: TextStyle(
                                      color:
                                          _responseMessage!
                                              .toLowerCase()
                                              .contains("success")
                                          ? Colors.green[700]
                                          : Colors.red[700],
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 20),
                        ],
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton(
                                onPressed: _isLoading
                                    ? null
                                    : () => Navigator.of(context).pop(),
                                style: OutlinedButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 16,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  side: BorderSide(color: Colors.grey[400]!),
                                ),
                                child: const Text(
                                  "Cancel",
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.grey,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              flex: 2,
                              child: ElevatedButton(
                                onPressed: _isLoading
                                    ? null
                                    : () async {
                                        if (!_formKey.currentState!
                                            .validate()) {
                                          return;
                                        }

                                        setState(() {
                                          _isLoading = true;
                                          _responseMessage = null;
                                        });

                                        try {
                                          final response = await http.post(
                                            Uri.parse(Api.add_subject),
                                            headers: {
                                              'Content-Type':
                                                  'application/json',
                                              'Accept': 'application/json',
                                            },
                                            body: jsonEncode({
                                              'class_id': modalClassId
                                                  .toString(),
                                              'subject_name':
                                                  _subjectNameController.text
                                                      .trim(),
                                            }),
                                          );

                                          final responseData = jsonDecode(
                                            response.body,
                                          );

                                          if (response.statusCode == 201) {
                                            setModalState(() {
                                              _responseMessage =
                                                  "Subject added successfully!";
                                            });
                                            _subjectNameController.clear();

                                            if (mounted) {
                                              ScaffoldMessenger.of(
                                                context,
                                              ).showSnackBar(
                                                const SnackBar(
                                                  content: Text(
                                                    'Subject added successfully',
                                                  ),
                                                  backgroundColor: Colors.green,
                                                ),
                                              );
                                            }

                                            Navigator.pop(context);
                                            await _fetchSubjects();
                                          } else {
                                            setModalState(() {
                                              _responseMessage =
                                                  responseData['error'] ??
                                                  'Failed to add subject';
                                            });
                                          }
                                        } catch (e) {
                                          setModalState(() {
                                            _responseMessage =
                                                "Connection error: ${e.toString()}";
                                          });
                                        } finally {
                                          setModalState(() {
                                            _isLoading = false;
                                          });
                                        }
                                      },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF3E8EDE),
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 16,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  elevation: 2,
                                ),
                                child: _isLoading
                                    ? const SizedBox(
                                        height: 20,
                                        width: 20,
                                        child: CircularProgressIndicator(
                                          color: Colors.white,
                                          strokeWidth: 2,
                                        ),
                                      )
                                    : const Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Icon(Icons.book, size: 20),
                                          SizedBox(width: 8),
                                          Text(
                                            "Add Subject",
                                            style: TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ],
                                      ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  void _showEditSubjectDialog(Map<String, dynamic> subject) {
    final _editSubjectNameController = TextEditingController(
      text: subject['subject_name'],
    );
    int? _editClassId = subject['class_id'];
    bool _editLoading = false;
    String? _editError;
    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) => AlertDialog(
            title: const Text('Edit Subject'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: _editSubjectNameController,
                  decoration: const InputDecoration(labelText: 'Subject Name'),
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<int>(
                  value: _editClassId,
                  items: _classes
                      .map(
                        (cls) => DropdownMenuItem<int>(
                          value: cls['id'],
                          child: Text(
                            '${cls['class_name']} (${cls['education_level']})',
                          ),
                        ),
                      )
                      .toList(),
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
                          final response = await http.post(
                            Uri.parse(Api.update_subject),
                            headers: {
                              'Content-Type': 'application/json',
                              'Accept': 'application/json',
                            },
                            body: jsonEncode({
                              'id': subject['id'],
                              'subject_name': _editSubjectNameController.text
                                  .trim(),
                              'class_id': _editClassId,
                            }),
                          );
                          final data = jsonDecode(response.body);
                          if (response.statusCode == 200 &&
                              data['success'] == true) {
                            Navigator.pop(context);
                            await _fetchSubjects();
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Subject updated successfully'),
                                backgroundColor: Colors.green,
                              ),
                            );
                          } else {
                            setState(
                              () =>
                                  _editError = data['error'] ?? 'Update failed',
                            );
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
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Text('Save'),
              ),
            ],
          ),
        );
      },
    );
  }

  void _confirmDeleteSubject(Map<String, dynamic> subject) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Subject'),
        content: Text(
          'Are you sure you want to delete subject "${subject['subject_name']}"?',
        ),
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
          Uri.parse(Api.delete_subject),
          headers: {
            'Content-Type': 'application/json',
            'Accept': 'application/json',
          },
          body: jsonEncode({'id': subject['id']}),
        );
        final data = jsonDecode(response.body);
        if (response.statusCode == 200 && data['success'] == true) {
          await _fetchSubjects();
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Subject deleted successfully'),
              backgroundColor: Colors.green,
            ),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(data['error'] ?? 'Delete failed'),
              backgroundColor: Colors.red,
            ),
          );
        }
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Connection error'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Subjects'),
        backgroundColor: const Color(0xFF3E8EDE),
        foregroundColor: Colors.white,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16.0),
            child: ElevatedButton.icon(
              onPressed: _showCreateSubjectBottomSheet,
              icon: const Icon(Icons.book),
              label: const Text("Add Subject"),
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
          // Filter Section
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Education Level Dropdown
                DropdownButtonFormField<String>(
                  value: _selectedEducationLevel,
                  decoration: InputDecoration(
                    labelText: 'Education Level',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    prefixIcon: const Icon(
                      Icons.school,
                      color: Color(0xFF3E8EDE),
                    ),
                  ),
                  items: _educationLevels
                      .map(
                        (level) =>
                            DropdownMenuItem(value: level, child: Text(level)),
                      )
                      .toList(),
                  onChanged: (value) {
                    setState(() {
                      _selectedEducationLevel = value;
                      _selectedClassId = null;
                      _classes = [];
                      _subjects = [];
                    });
                    if (value != null) {
                      _fetchClasses();
                    }
                  },
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please select an education level';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                // Class Dropdown
                DropdownButtonFormField<int>(
                  value: _selectedClassId,
                  decoration: InputDecoration(
                    labelText: 'Class',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    prefixIcon: const Icon(
                      Icons.class_,
                      color: Color(0xFF3E8EDE),
                    ),
                  ),
                  items: _classes
                      .map(
                        (cls) => DropdownMenuItem<int>(
                          value: int.parse(cls['id'].toString()),
                          child: Text(cls['class_name'].toString()),
                        ),
                      )
                      .toList(),
                  onChanged: (value) {
                    setState(() {
                      _selectedClassId = value;
                      _selectedClassName = _classes.firstWhere(
                        (cls) => cls['id'] == value,
                      )['class_name'];
                    });
                    _fetchSubjects();
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          // Subjects List
          Expanded(
            child: _selectedClassId == null
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.filter_list,
                          size: 80,
                          color: Colors.grey[400],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          "Select a class to view subjects",
                          style: TextStyle(
                            fontSize: 18,
                            color: Colors.grey[600],
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  )
                : _isLoadingSubjects
                ? const Center(child: CircularProgressIndicator())
                : _subjects.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.book, size: 80, color: Colors.grey[400]),
                        const SizedBox(height: 16),
                        Text(
                          "No subjects found for $_selectedClassName",
                          style: TextStyle(
                            fontSize: 18,
                            color: Colors.grey[600],
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          "Add a subject to get started",
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey[500],
                          ),
                        ),
                      ],
                    ),
                  )
                : SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(16),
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
                                "Subjects for $_selectedClassName",
                                style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF1A1A1A),
                                ),
                              ),
                              const SizedBox(height: 16),
                              Container(
                                decoration: BoxDecoration(
                                  border: Border.all(color: Colors.grey[200]!),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Table(
                                  columnWidths: const {
                                    0: FlexColumnWidth(2), // Subject Name
                                    1: FlexColumnWidth(2), // Class Info
                                    2: FlexColumnWidth(1), // Actions
                                  },
                                  children: [
                                    TableRow(
                                      decoration: BoxDecoration(
                                        color: const Color(
                                          0xFF3E8EDE,
                                        ).withOpacity(0.1),
                                        borderRadius:
                                            const BorderRadius.vertical(
                                              top: Radius.circular(8),
                                            ),
                                      ),
                                      children: const [
                                        TableCell(
                                          child: Padding(
                                            padding: EdgeInsets.all(12),
                                            child: Text(
                                              "Subject Name",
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
                                              "Class",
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
                                    ..._subjects.map(
                                      (subject) => TableRow(
                                        decoration: BoxDecoration(
                                          border: Border(
                                            bottom: BorderSide(
                                              color: Colors.grey[200]!,
                                            ),
                                          ),
                                        ),
                                        children: [
                                          TableCell(
                                            child: Padding(
                                              padding: const EdgeInsets.all(12),
                                              child: Text(
                                                subject['subject_name'],
                                                style: const TextStyle(
                                                  color: Color(0xFF1A1A1A),
                                                  fontWeight: FontWeight.w500,
                                                ),
                                              ),
                                            ),
                                          ),
                                          TableCell(
                                            child: Padding(
                                              padding: const EdgeInsets.all(12),
                                              child: Text(
                                                "${subject['class_name']} (${subject['education_level']})",
                                                style: const TextStyle(
                                                  color: Color(0xFF1A1A1A),
                                                ),
                                              ),
                                            ),
                                          ),
                                          TableCell(
                                            child: Padding(
                                              padding: const EdgeInsets.all(12),
                                              child: PopupMenuButton<String>(
                                                icon: const Icon(
                                                  Icons.more_vert,
                                                  color: Color(0xFF3E8EDE),
                                                ),
                                                onSelected: (value) {
                                                  if (value == 'edit') {
                                                    _showEditSubjectDialog(
                                                      subject,
                                                    );
                                                  } else if (value ==
                                                      'delete') {
                                                    _confirmDeleteSubject(
                                                      subject,
                                                    );
                                                  }
                                                },
                                                itemBuilder: (context) => [
                                                  const PopupMenuItem<String>(
                                                    value: 'edit',
                                                    child: Row(
                                                      children: [
                                                        Icon(
                                                          Icons.edit,
                                                          color: Color(
                                                            0xFF3E8EDE,
                                                          ),
                                                          size: 18,
                                                        ),
                                                        SizedBox(width: 8),
                                                        Text('Edit'),
                                                      ],
                                                    ),
                                                  ),
                                                  const PopupMenuItem<String>(
                                                    value: 'delete',
                                                    child: Row(
                                                      children: [
                                                        Icon(
                                                          Icons.delete,
                                                          color: Colors.red,
                                                          size: 18,
                                                        ),
                                                        SizedBox(width: 8),
                                                        Text('Delete'),
                                                      ],
                                                    ),
                                                  ),
                                                ],
                                              ),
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
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _subjectNameController.dispose();
    super.dispose();
  }
}
