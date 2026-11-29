import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/student.dart';
import '../services/db_helper.dart';
import '../services/whatsapp_service.dart';
import 'add_edit_student_screen.dart';
import 'student_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Student> _students = [];
  Map<int, String> _todayAttendance = {};
  DateTime _selectedDate = DateTime.now();
  String _searchQuery = '';
  bool _autoWhatsAppOnAbsent = true;

  String get _formattedDate => DateFormat('dd-MM-yyyy').format(_selectedDate);

  @override
  void initState() {
    super.initState();
    _refreshData();
  }

  Future<void> _refreshData() async {
    final students = await DatabaseHelper.instance.getAllStudents();
    final attendance = await DatabaseHelper.instance.getAttendanceForDate(_formattedDate);
    setState(() {
      _students = students;
      _todayAttendance = attendance;
    });
  }

  Future<void> _markStudentAttendance(Student student, String status) async {
    if (student.id == null) return;
    await DatabaseHelper.instance.markAttendance(student.id!, _formattedDate, status);
    await _refreshData();

    if (status == 'Absent' && _autoWhatsAppOnAbsent) {
      await WhatsAppService.sendAbsentAlert(
        studentName: student.name,
        parentName: student.parentName,
        studentClass: student.studentClass,
        phoneNumber: student.whatsappNumber,
        date: _formattedDate,
      );
    }
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2024),
      lastDate: DateTime(2030),
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
      _refreshData();
    }
  }

  @override
  Widget build(BuildContext context) {
    final filteredStudents = _students.where((s) {
      return s.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          s.studentClass.toLowerCase().contains(_searchQuery.toLowerCase());
    }).toList();

    int presentCount = _todayAttendance.values.where((v) => v == 'Present').length;
    int absentCount = _todayAttendance.values.where((v) => v == 'Absent').length;

    return Scaffold(
      appBar: AppBar(
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Naman Maths Classes', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
            Text('+91 78987 84312', style: TextStyle(fontSize: 12, color: Colors.amber)),
          ],
        ),
        backgroundColor: const Color(0xFF0D254C),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.calendar_today),
            tooltip: 'Change Date',
            onPressed: _pickDate,
          ),
        ],
      ),
      body: Column(
        children: [
          // Top Summary & Auto-WhatsApp Toggle
          Container(
            color: const Color(0xFF14366E),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Date: $_formattedDate',
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                    ),
                    Text(
                      'Total: ${_students.length} | P: $presentCount | A: $absentCount',
                      style: const TextStyle(color: Colors.amberAccent, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Absent par direct WhatsApp kholein:',
                      style: TextStyle(color: Colors.white70, fontSize: 13),
                    ),
                    Switch(
                      value: _autoWhatsAppOnAbsent,
                      activeColor: Colors.greenAccent,
                      onChanged: (val) => setState(() => _autoWhatsAppOnAbsent = val),
                    ),
                  ],
                ),
              ],
            ),
          ),
          // Search Bar
          Padding(
            padding: const EdgeInsets.all(10),
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Student ka naam ya Class search karein...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                contentPadding: const EdgeInsets.symmetric(vertical: 0),
              ),
              onChanged: (val) => setState(() => _searchQuery = val),
            ),
          ),
          // Student List
          Expanded(
            child: filteredStudents.isEmpty
                ? const Center(
                    child: Text(
                      'Koi student nahi mila.\nNiche "+" button dabakar student add karein.',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 16, color: Colors.grey),
                    ),
                  )
                : ListView.builder(
                    itemCount: filteredStudents.length,
                    itemBuilder: (ctx, index) {
                      final student = filteredStudents[index];
                      final status = _todayAttendance[student.id];

                      return Card(
                        margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                        elevation: 2,
                        child: ListTile(
                          onTap: () async {
                            final res = await Navigator.push(
                              context,
                              MaterialPageRoute(builder: (_) => StudentDetailScreen(student: student)),
                            );
                            if (res == true) _refreshData();
                          },
                          leading: CircleAvatar(
                            backgroundColor: const Color(0xFF0D254C),
                            child: Text(
                              student.name.isNotEmpty ? student.name[0].toUpperCase() : 'S',
                              style: const TextStyle(color: Colors.white),
                            ),
                          ),
                          title: Text(student.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                          subtitle: Text('${student.studentClass} • ${student.batchTime}\nParent: ${student.parentName}'),
                          isThreeLine: true,
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              // Present Button
                              InkWell(
                                onTap: () => _markStudentAttendance(student, 'Present'),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                  decoration: BoxDecoration(
                                    color: status == 'Present' ? Colors.green : Colors.grey.shade200,
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    'P',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: status == 'Present' ? Colors.white : Colors.black87,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 6),
                              // Absent Button
                              InkWell(
                                onTap: () => _markStudentAttendance(student, 'Absent'),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                  decoration: BoxDecoration(
                                    color: status == 'Absent' ? Colors.red : Colors.grey.shade200,
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    'A',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: status == 'Absent' ? Colors.white : Colors.black87,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 6),
                              // Direct WhatsApp Icon
                              IconButton(
                                icon: const Icon(Icons.chat, color: Colors.green),
                                tooltip: 'Send WhatsApp Message',
                                onPressed: () {
                                  if (status == 'Absent') {
                                    WhatsAppService.sendAbsentAlert(
                                      studentName: student.name,
                                      parentName: student.parentName,
                                      studentClass: student.studentClass,
                                      phoneNumber: student.whatsappNumber,
                                      date: _formattedDate,
                                    );
                                  } else {
                                    WhatsAppService.sendPresentAlert(
                                      studentName: student.name,
                                      parentName: student.parentName,
                                      studentClass: student.studentClass,
                                      phoneNumber: student.whatsappNumber,
                                      date: _formattedDate,
                                    );
                                  }
                                },
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final added = await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AddEditStudentScreen()),
          );
          if (added == true) _refreshData();
        },
        backgroundColor: const Color(0xFF0D254C),
        foregroundColor: Colors.white,
        icon: const Icon(Icons.person_add),
        label: const Text('Add Student'),
      ),
    );
  }
}
