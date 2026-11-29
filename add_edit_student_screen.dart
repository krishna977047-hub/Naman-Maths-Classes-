import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/student.dart';
import '../services/db_helper.dart';

class AddEditStudentScreen extends StatefulWidget {
  final Student? student;
  const AddEditStudentScreen({super.key, this.student});

  @override
  State<AddEditStudentScreen> createState() => _AddEditStudentScreenState();
}

class _AddEditStudentScreenState extends State<AddEditStudentScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _batchController;
  late TextEditingController _parentController;
  late TextEditingController _phoneController;
  late TextEditingController _totalFeeController;
  late TextEditingController _paidFeeController;
  String _selectedClass = 'Class 10th';

  final List<String> _classes = [
    'Class 8th',
    'Class 9th',
    'Class 10th',
    'Class 11th',
    'Class 12th',
    'Competitive Maths',
  ];

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.student?.name ?? '');
    _batchController = TextEditingController(text: widget.student?.batchTime ?? '4:00 PM - 5:00 PM');
    _parentController = TextEditingController(text: widget.student?.parentName ?? '');
    _phoneController = TextEditingController(text: widget.student?.whatsappNumber ?? '');
    _totalFeeController = TextEditingController(
      text: widget.student != null ? widget.student!.totalFees.toStringAsFixed(0) : '5000',
    );
    _paidFeeController = TextEditingController(
      text: widget.student != null ? widget.student!.paidFees.toStringAsFixed(0) : '0',
    );
    if (widget.student != null && _classes.contains(widget.student!.studentClass)) {
      _selectedClass = widget.student!.studentClass;
    }
  }

  Future<void> _saveStudent() async {
    if (!_formKey.currentState!.validate()) return;

    final student = Student(
      id: widget.student?.id,
      name: _nameController.text.trim(),
      studentClass: _selectedClass,
      batchTime: _batchController.text.trim(),
      parentName: _parentController.text.trim(),
      whatsappNumber: _phoneController.text.trim(),
      totalFees: double.tryParse(_totalFeeController.text.trim()) ?? 0.0,
      paidFees: double.tryParse(_paidFeeController.text.trim()) ?? 0.0,
      joinDate: widget.student?.joinDate ?? DateFormat('dd-MM-yyyy').format(DateTime.now()),
    );

    if (widget.student == null) {
      await DatabaseHelper.instance.insertStudent(student);
    } else {
      await DatabaseHelper.instance.updateStudent(student);
    }

    if (mounted) {
      Navigator.pop(context, true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.student != null;
    return Scaffold(
      appBar: AppBar(
        title: Text(isEdit ? 'Edit Student Details' : 'Add New Student'),
        backgroundColor: const Color(0xFF0D254C),
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Student Full Name *',
                  prefixIcon: Icon(Icons.person),
                  border: OutlineInputBorder(),
                ),
                validator: (v) => v == null || v.trim().isEmpty ? 'Student name zaroori hai' : null,
              ),
              const SizedBox(height: 14),
              DropdownButtonFormField<String>(
                value: _selectedClass,
                decoration: const InputDecoration(
                  labelText: 'Class / Course *',
                  prefixIcon: Icon(Icons.school),
                  border: OutlineInputBorder(),
                ),
                items: _classes.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                onChanged: (val) => setState(() => _selectedClass = val!),
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _batchController,
                decoration: const InputDecoration(
                  labelText: 'Batch Timing (e.g. 4:00 PM - 5:00 PM)',
                  prefixIcon: Icon(Icons.access_time),
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _parentController,
                decoration: const InputDecoration(
                  labelText: 'Parent / Guardian Name *',
                  prefixIcon: Icon(Icons.family_restroom),
                  border: OutlineInputBorder(),
                ),
                validator: (v) => v == null || v.trim().isEmpty ? 'Parent name zaroori hai' : null,
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: 'Parent WhatsApp Number (10 digits) *',
                  prefixIcon: Icon(Icons.chat, color: Colors.green),
                  border: OutlineInputBorder(),
                ),
                validator: (v) {
                  if (v == null || v.trim().length < 10) {
                    return 'Valid 10-digit WhatsApp number daalein';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _totalFeeController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Total Fees (₹)',
                        prefixIcon: Icon(Icons.currency_rupee),
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _paidFeeController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Paid Fees (₹)',
                        prefixIcon: Icon(Icons.check_circle_outline),
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: _saveStudent,
                icon: const Icon(Icons.save),
                label: Text(
                  isEdit ? 'UPDATE STUDENT' : 'SAVE STUDENT',
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF0D254C),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 15),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
