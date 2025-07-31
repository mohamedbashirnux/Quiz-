import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../../api/api.dart';
import '../../../scaffold/admin_drawer.dart';

class AddClassScreen extends StatefulWidget {
  const AddClassScreen({super.key});

  @override
  State<AddClassScreen> createState() => _AddClassScreenState();
}

class _AddClassScreenState extends State<AddClassScreen> {
  final _formKey = GlobalKey<FormState>();
  final _classNameController = TextEditingController();
  bool _isLoading = false;
  String? _responseMessage;
  List<Map<String, dynamic>> _classes = [];
  bool _isLoadingClasses = true;
  final List<String> _educationLevelOptions = const [
    'Primary',
    'Middle',
    'High',
  ];
  String? _selectedEducationLevel;
  String? _selectedEducationLevelForCreation;

  @override
  void initState() {
    super.initState();
    _selectedEducationLevel = _educationLevelOptions.first;
    _selectedEducationLevelForCreation = _educationLevelOptions.first;
    _fetchClasses();
  }

  Future<void> _fetchClasses() async {
    setState(() {
      _isLoadingClasses = true;
    });
    try {
      String url = Api.show_class;
      if (_selectedEducationLevel != null) {
        url += '?education_level=$_selectedEducationLevel';
      }
      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        setState(() {
          _classes = List<Map<String, dynamic>>.from(data['classes']);
          _isLoadingClasses = false;
        });
      } else {
        setState(() {
          _isLoadingClasses = false;
        });
      }
    } catch (e) {
      setState(() {
        _isLoadingClasses = false;
      });
    }
  }

  void _showCreateClassBottomSheet() {
    _classNameController.clear();
    setState(() {
      _responseMessage = null;
      _isLoading = false;
      _selectedEducationLevelForCreation = _selectedEducationLevel;
    });

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) => Container(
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

                // Header
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFF3E8EDE).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.class_,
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
                            "Add Class",
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF1A1A1A),
                            ),
                          ),
                          Text(
                            "Create a new class",
                            style: TextStyle(fontSize: 14, color: Colors.grey),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 30),

                // Form
                Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      // Class Name Field
                      TextFormField(
                        controller: _classNameController,
                        decoration: InputDecoration(
                          labelText: "Class Name",
                          hintText: "Enter class name",
                          prefixIcon: const Icon(
                            Icons.class_,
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
                            return 'Please enter a class name';
                          }
                          if (value.length < 2) {
                            return 'Class name must be at least 2 characters';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 20),

                      // Education Level Dropdown
                      DropdownButtonFormField<String>(
                        value: _selectedEducationLevelForCreation,
                        items: _educationLevelOptions
                            .map(
                              (level) => DropdownMenuItem<String>(
                                value: level,
                                child: Text(level),
                              ),
                            )
                            .toList(),
                        onChanged: (value) {
                          setModalState(() {
                            _selectedEducationLevelForCreation = value;
                          });
                        },
                        decoration: InputDecoration(
                          labelText: "Education Level",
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
                          if (value == null) {
                            return 'Please select an education level';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 20),

                      // Error/Success Message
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

                      // Buttons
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
                                      await _createClass();
                                      setModalState(() {});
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
                                        Icon(Icons.class_, size: 20),
                                        SizedBox(width: 8),
                                        Text(
                                          "Add Class",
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
        ),
      ),
    );
  }

  Future<void> _createClass() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedEducationLevelForCreation == null) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final response = await http.post(
        Uri.parse(Api.add_class),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode({
          'class_name': _classNameController.text.trim(),
          'education_level': _selectedEducationLevelForCreation,
        }),
      );

      final responseData = jsonDecode(response.body);

      if (response.statusCode == 201) {
        setState(() {
          _responseMessage = "Class added successfully!";
        });
        _classNameController.clear();

        // Show snackbar
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Class added successfully'),
              backgroundColor: Colors.green,
            ),
          );
        }

        // Refresh class list
        await _fetchClasses();

        // Do NOT close the modal after save
      } else {
        setState(() {
          _responseMessage = responseData['error'] ?? 'Failed to add class';
        });
      }
    } catch (e) {
      setState(() {
        _responseMessage = "Connection error:  ${e.toString()}";
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _showEditClassDialog(Map<String, dynamic> cls) {
    final _editClassNameController = TextEditingController(text: cls['class_name']);
    String? _editEducationLevel = cls['education_level'];
    bool _editLoading = false;
    String? _editError;
    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) => AlertDialog(
            title: const Text('Edit Class'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: _editClassNameController,
                  decoration: const InputDecoration(labelText: 'Class Name'),
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  value: _editEducationLevel,
                  items: _educationLevelOptions
                      .map((level) => DropdownMenuItem<String>(
                            value: level,
                            child: Text(level),
                          ))
                      .toList(),
                  onChanged: (value) {
                    setState(() {
                      _editEducationLevel = value;
                    });
                  },
                  decoration: const InputDecoration(labelText: 'Education Level'),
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
                            Uri.parse(Api.update_class),
                            headers: {
                              'Content-Type': 'application/json',
                              'Accept': 'application/json',
                            },
                            body: jsonEncode({
                              'id': cls['id'],
                              'class_name': _editClassNameController.text.trim(),
                              'education_level': _editEducationLevel,
                            }),
                          );
                          final data = jsonDecode(response.body);
                          if (response.statusCode == 200 && data['success'] == true) {
                            Navigator.pop(context);
                            await _fetchClasses();
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Class updated successfully'), backgroundColor: Colors.green),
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

  void _confirmDeleteClass(Map<String, dynamic> cls) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Class'),
        content: Text('Are you sure you want to delete class "${cls['class_name']}"?'),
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
          Uri.parse(Api.delete_class),
          headers: {
            'Content-Type': 'application/json',
            'Accept': 'application/json',
          },
          body: jsonEncode({'id': cls['id']}),
        );
        final data = jsonDecode(response.body);
        if (response.statusCode == 200 && data['success'] == true) {
          await _fetchClasses();
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Class deleted successfully'), backgroundColor: Colors.green),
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

  @override
  void dispose() {
    _classNameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Classes'),
        backgroundColor: const Color(0xFF3E8EDE),
        foregroundColor: Colors.white,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16.0),
            child: ElevatedButton.icon(
              onPressed: _showCreateClassBottomSheet,
              icon: const Icon(Icons.class_),
              label: const Text("Add Class"),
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
          // Filter Dropdown
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 12.0,
                vertical: 4.0,
              ),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey[300]!),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: _selectedEducationLevel,
                  isExpanded: true,
                  icon: const Icon(
                    Icons.school_outlined,
                    color: Color(0xFF3E8EDE),
                  ),
                  items: _educationLevelOptions.map((String value) {
                    return DropdownMenuItem<String>(
                      value: value,
                      child: Text(value),
                    );
                  }).toList(),
                  onChanged: (newValue) {
                    setState(() {
                      _selectedEducationLevel = newValue;
                      _fetchClasses();
                    });
                  },
                ),
              ),
            ),
          ),
          Expanded(
            child: _isLoadingClasses
                ? const Center(child: CircularProgressIndicator())
                : _classes.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.class_, size: 80, color: Colors.grey[400]),
                        const SizedBox(height: 16),
                        Text(
                          "No classes found for $_selectedEducationLevel",
                          style: TextStyle(
                            fontSize: 18,
                            color: Colors.grey[600],
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          "Create a class in this level to see it here.",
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
                              const Text(
                                "Classes List",
                                style: TextStyle(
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
                                    0: FlexColumnWidth(4),
                                    1: FlexColumnWidth(1),
                                  },
                                  children: [
                                    // Table Header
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
                                              "Class Name",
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
                                              textAlign: TextAlign.center,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    // Table Rows
                                    ..._classes.map(
                                      (cls) => TableRow(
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
                                                cls['class_name'],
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
                                              child: Center(
                                                child: PopupMenuButton<String>(
                                                  icon: const Icon(
                                                    Icons.more_vert,
                                                    color: Color(0xFF3E8EDE),
                                                    size: 20,
                                                  ),
                                                  onSelected: (String value) {
                                                    if (value == 'edit') {
                                                      _showEditClassDialog(cls);
                                                    } else if (value == 'delete') {
                                                      _confirmDeleteClass(cls);
                                                    }
                                                  },
                                                  itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
                                                    const PopupMenuItem<String>(
                                                      value: 'edit',
                                                      child: Row(
                                                        children: [
                                                          Icon(
                                                            Icons.edit,
                                                            color: Color(0xFF3E8EDE),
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
                        const SizedBox(height: 16), // Padding at the bottom
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}