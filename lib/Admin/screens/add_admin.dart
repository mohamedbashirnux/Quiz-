import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../api/api.dart';
import '../../scaffold/admin_drawer.dart';

class AddAdminScreen extends StatefulWidget {
  const AddAdminScreen({super.key});

  @override
  State<AddAdminScreen> createState() => _AddAdminScreenState();
}

class _AddAdminScreenState extends State<AddAdminScreen> {
  final _formKey = GlobalKey<FormState>();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false;
  bool _obscurePassword = true;
  String? _responseMessage;
  List<Map<String, dynamic>> _admins = [];
  bool _isLoadingAdmins = true;

  @override
  void initState() {
    super.initState();
    _fetchAdmins();
  }

  Future<void> _fetchAdmins() async {
    try {
      final response = await http.get(Uri.parse(Api.showadmin));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        setState(() {
          _admins = List<Map<String, dynamic>>.from(data['admins']);
          _isLoadingAdmins = false;
        });
      }
    } catch (e) {
      setState(() {
        _isLoadingAdmins = false;
      });
    }
  }

  void _showCreateAdminBottomSheet() {
    _usernameController.clear();
    _passwordController.clear();
    setState(() {
      _responseMessage = null;
      _isLoading = false;
      _obscurePassword = true;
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
                        Icons.admin_panel_settings,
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
                            "Create New Admin",
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF1A1A1A),
                            ),
                          ),
                          Text(
                            "Add a new administrator to the system",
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
                      // Username Field
                      TextFormField(
                        controller: _usernameController,
                        decoration: InputDecoration(
                          labelText: "Username",
                          hintText: "Enter admin username",
                          prefixIcon: const Icon(
                            Icons.person_outline,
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
                            return 'Please enter a username';
                          }
                          if (value.length < 3) {
                            return 'Username must be at least 3 characters';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 20),

                      // Password Field
                      TextFormField(
                        controller: _passwordController,
                        obscureText: _obscurePassword,
                        decoration: InputDecoration(
                          labelText: "Password",
                          hintText: "Enter admin password",
                          prefixIcon: const Icon(
                            Icons.lock_outline,
                            color: Color(0xFF3E8EDE),
                          ),
                          suffixIcon: IconButton(
                            icon: Icon(
                              _obscurePassword
                                  ? Icons.visibility_off
                                  : Icons.visibility,
                              color: Colors.grey[600],
                            ),
                            onPressed: () {
                              setModalState(() {
                                _obscurePassword = !_obscurePassword;
                              });
                            },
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
                            return 'Please enter a password';
                          }
                          if (value.length < 6) {
                            return 'Password must be at least 6 characters';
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
                                    ) ||
                                    _responseMessage!.toLowerCase().contains(
                                      "created",
                                    )
                                ? Colors.green[50]
                                : Colors.red[50],
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color:
                                  _responseMessage!.toLowerCase().contains(
                                        "success",
                                      ) ||
                                      _responseMessage!.toLowerCase().contains(
                                        "created",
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
                                        ) ||
                                        _responseMessage!
                                            .toLowerCase()
                                            .contains("created")
                                    ? Icons.check_circle_outline
                                    : Icons.error_outline,
                                color:
                                    _responseMessage!.toLowerCase().contains(
                                          "success",
                                        ) ||
                                        _responseMessage!
                                            .toLowerCase()
                                            .contains("created")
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
                                                .contains("success") ||
                                            _responseMessage!
                                                .toLowerCase()
                                                .contains("created")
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
                                      await _createAdmin();
                                      setModalState(
                                        () {},
                                      ); // Update modal state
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
                                        Icon(
                                          Icons.admin_panel_settings,
                                          size: 20,
                                        ),
                                        SizedBox(width: 8),
                                        Text(
                                          "Create Admin",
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

  Future<void> _createAdmin() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final response = await http.post(
        Uri.parse(Api.addadmin),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode({
          'username': _usernameController.text.trim(),
          'password': _passwordController.text.trim(),
        }),
      );

      final responseData = jsonDecode(response.body);

      if (response.statusCode == 201) {
        setState(() {
          _responseMessage = "Admin created successfully!";
        });
        _usernameController.clear();
        _passwordController.clear();

        // Show snackbar
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Admin created successfully'),
              backgroundColor: Colors.green,
            ),
          );
        }

        // Refresh admin list
        await _fetchAdmins();

        // Close modal after delay
        Future.delayed(const Duration(seconds: 2), () {
          if (mounted) {
            Navigator.pop(context);
          }
        });
      } else {
        setState(() {
          _responseMessage = responseData['error'] ?? 'Failed to create admin';
        });
      }
    } catch (e) {
      setState(() {
        _responseMessage = "Connection error: ${e.toString()}";
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Management'),
        backgroundColor: const Color(0xFF3E8EDE),
        foregroundColor: Colors.white,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16.0),
            child: ElevatedButton.icon(
              onPressed: _showCreateAdminBottomSheet,
              icon: const Icon(Icons.admin_panel_settings),
              label: const Text("Add Admin"),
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
      body: _isLoadingAdmins
          ? const Center(child: CircularProgressIndicator())
          : _admins.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.admin_panel_settings,
                    size: 80,
                    color: Colors.grey[400],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    "No administrators found",
                    style: TextStyle(
                      fontSize: 18,
                      color: Colors.grey[600],
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    "Create your first administrator to get started",
                    style: TextStyle(fontSize: 14, color: Colors.grey[500]),
                  ),
                ],
              ),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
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
                    child: Table(
                      columnWidths: const {
                        0: FlexColumnWidth(3),
                        1: FlexColumnWidth(1),
                      },
                      children: [
                        // Table Header
                        TableRow(
                          decoration: BoxDecoration(
                            color: const Color(0xFF3E8EDE).withOpacity(0.1),
                            borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(8),
                            ),
                          ),
                          children: const [
                            TableCell(
                              child: Padding(
                                padding: EdgeInsets.all(12),
                                child: Text(
                                  "Username",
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
                        // Table Rows
                        ..._admins.map(
                          (admin) => TableRow(
                            decoration: BoxDecoration(
                              border: Border(
                                bottom: BorderSide(color: Colors.grey[200]!),
                              ),
                            ),
                            children: [
                              TableCell(
                                child: Padding(
                                  padding: const EdgeInsets.all(12),
                                  child: Row(
                                    children: [
                                      CircleAvatar(
                                        radius: 16,
                                        backgroundColor: const Color(
                                          0xFF3E8EDE,
                                        ).withOpacity(0.1),
                                        child: const Icon(
                                          Icons.person,
                                          size: 10,
                                          color: Color(0xFF3E8EDE),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        admin['username'],
                                        style: const TextStyle(
                                          color: Color(0xFF1A1A1A),
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              TableCell(
                                child: Padding(
                                  padding: const EdgeInsets.all(12),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      IconButton(
                                        icon: const Icon(
                                          Icons.edit,
                                          color: Color(0xFF3E8EDE),
                                          size: 18, // smaller icon
                                        ),
                                        onPressed: () async {
                                          final updated = await showDialog<bool>(
                                            context: context,
                                            builder: (context) {
                                              final _editUsernameController =
                                                  TextEditingController(
                                                    text: admin['username'],
                                                  );
                                              final _editPasswordController =
                                                  TextEditingController();
                                              bool _editLoading = false;
                                              String? _editError;
                                              return StatefulBuilder(
                                                builder: (context, setState) => AlertDialog(
                                                  title: const Text(
                                                    'Edit Admin',
                                                  ),
                                                  content: Column(
                                                    mainAxisSize:
                                                        MainAxisSize.min,
                                                    children: [
                                                      TextField(
                                                        controller:
                                                            _editUsernameController,
                                                        decoration:
                                                            const InputDecoration(
                                                              labelText:
                                                                  'Username',
                                                            ),
                                                      ),
                                                      TextField(
                                                        controller:
                                                            _editPasswordController,
                                                        decoration:
                                                            const InputDecoration(
                                                              labelText:
                                                                  'New Password (optional)',
                                                            ),
                                                        obscureText: true,
                                                      ),
                                                      if (_editError !=
                                                          null) ...[
                                                        const SizedBox(
                                                          height: 8,
                                                        ),
                                                        Text(
                                                          _editError!,
                                                          style:
                                                              const TextStyle(
                                                                color:
                                                                    Colors.red,
                                                              ),
                                                        ),
                                                      ],
                                                    ],
                                                  ),
                                                  actions: [
                                                    TextButton(
                                                      onPressed: _editLoading
                                                          ? null
                                                          : () => Navigator.pop(
                                                              context,
                                                              false,
                                                            ),
                                                      child: const Text(
                                                        'Cancel',
                                                      ),
                                                    ),
                                                    ElevatedButton(
                                                      onPressed: _editLoading
                                                          ? null
                                                          : () async {
                                                              setState(
                                                                () =>
                                                                    _editLoading =
                                                                        true,
                                                              );
                                                              try {
                                                                final response = await http.post(
                                                                  Uri.parse(
                                                                    Api.updateadmin,
                                                                  ),
                                                                  headers: {
                                                                    'Content-Type':
                                                                        'application/json',
                                                                    'Accept':
                                                                        'application/json',
                                                                  },
                                                                  body: jsonEncode({
                                                                    'id':
                                                                        admin['admin_id'], // use 'id' for backend compatibility
                                                                    'username':
                                                                        _editUsernameController
                                                                            .text
                                                                            .trim(),
                                                                    if (_editPasswordController
                                                                        .text
                                                                        .trim()
                                                                        .isNotEmpty)
                                                                      'password': _editPasswordController
                                                                          .text
                                                                          .trim(),
                                                                  }),
                                                                );
                                                                final data =
                                                                    jsonDecode(
                                                                      response
                                                                          .body,
                                                                    );
                                                                if (response.statusCode ==
                                                                        200 &&
                                                                    data['success'] ==
                                                                        true) {
                                                                  Navigator.pop(
                                                                    context,
                                                                    true,
                                                                  );
                                                                } else {
                                                                  setState(
                                                                    () => _editError =
                                                                        data['error'] ??
                                                                        'Update failed',
                                                                  );
                                                                }
                                                              } catch (e) {
                                                                setState(
                                                                  () => _editError =
                                                                      'Connection error',
                                                                );
                                                              } finally {
                                                                setState(
                                                                  () =>
                                                                      _editLoading =
                                                                          false,
                                                                );
                                                              }
                                                            },
                                                      child: _editLoading
                                                          ? const SizedBox(
                                                              width: 16,
                                                              height: 16,
                                                              child:
                                                                  CircularProgressIndicator(
                                                                    strokeWidth:
                                                                        2,
                                                                  ),
                                                            )
                                                          : const Text('Save'),
                                                    ),
                                                  ],
                                                ),
                                              );
                                            },
                                          );
                                          if (updated == true)
                                            await _fetchAdmins();
                                        },
                                      ),
                                      SizedBox(width: 4), // spacing yar
                                      IconButton(
                                        icon: const Icon(
                                          Icons.delete,
                                          color: Colors.red,
                                          size: 18, // smaller icon
                                        ),
                                        onPressed: () async {
                                          final confirm = await showDialog<bool>(
                                            context: context,
                                            builder: (context) => AlertDialog(
                                              title: const Text('Delete Admin'),
                                              content: const Text(
                                                'Are you sure you want to delete this admin?',
                                              ),
                                              actions: [
                                                TextButton(
                                                  onPressed: () =>
                                                      Navigator.pop(
                                                        context,
                                                        false,
                                                      ),
                                                  child: const Text('Cancel'),
                                                ),
                                                ElevatedButton(
                                                  onPressed: () =>
                                                      Navigator.pop(
                                                        context,
                                                        true,
                                                      ),
                                                  child: const Text('Delete'),
                                                  style:
                                                      ElevatedButton.styleFrom(
                                                        backgroundColor:
                                                            Colors.red,
                                                      ),
                                                ),
                                              ],
                                            ),
                                          );
                                          if (confirm == true) {
                                            try {
                                              final response = await http.post(
                                                Uri.parse(Api.deleteadmin),
                                                headers: {
                                                  'Content-Type':
                                                      'application/json',
                                                  'Accept': 'application/json',
                                                },
                                                body: jsonEncode(
                                                  {'id': admin['admin_id']},
                                                ), // use 'id' for backend compatibility
                                              );
                                              final data = jsonDecode(
                                                response.body,
                                              );
                                              if (response.statusCode == 200 &&
                                                  data['success'] == true) {
                                                await _fetchAdmins();
                                              } else {
                                                ScaffoldMessenger.of(
                                                  context,
                                                ).showSnackBar(
                                                  SnackBar(
                                                    content: Text(
                                                      data['error'] ??
                                                          'Delete failed',
                                                    ),
                                                    backgroundColor: Colors.red,
                                                  ),
                                                );
                                              }
                                            } catch (e) {
                                              ScaffoldMessenger.of(
                                                context,
                                              ).showSnackBar(
                                                const SnackBar(
                                                  content: Text(
                                                    'Connection error',
                                                  ),
                                                  backgroundColor: Colors.red,
                                                ),
                                              );
                                            }
                                          }
                                        },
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
    );
  }
}
