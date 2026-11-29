import 'package:flutter/material.dart';
import '../models/student.dart';
import '../services/db_helper.dart';
import '../services/whatsapp_service.dart';
import 'add_edit_student_screen.dart';

class StudentDetailScreen extends StatefulWidget {
  final Student student;
  const StudentDetailScreen({super.key, required this.student});

  @override
  State<StudentDetailScreen> createState() => _StudentDetailScreenState();
}

class _StudentDetailScreenState extends State<StudentDetailScreen> {
  late Student _student;
  List<AttendanceRecord> _history = [];
  final TextEditingController _customMsgController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _student = widget.student;
    _loadHistory();
  }

  Future<void> _loadHistory() async {
    if (_student.id != null) {
      final records = await DatabaseHelper.instance.getStudentAttendanceHistory(_student.id!);
      setState(() => _history = records);
    }
  }

  void _showCustomWhatsAppDialog() {
    _customMsgController.text =
        "Namaste ${_student.parentName} ji,\nNaman Maths Classes se update: ";
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('WhatsApp to ${_student.parentName}'),
        content: TextField(
          controller: _customMsgController,
          maxLines: 4,
          decoration: const InputDecoration(
            border: OutlineInputBorder(),
            hintText: 'Apna message likhein...',
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton.icon(
            onPressed: () {
              Navigator.pop(ctx);
              WhatsAppService.sendMessage(
                phoneNumber: _student.whatsappNumber,
                message: _customMsgController.text,
              );
            },
            icon: const Icon(Icons.send),
            label: const Text('Send WhatsApp'),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.green, foregroundColor: Colors.white),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final presentCount = _history.where((e) => e.status == 'Present').length;
    final absentCount = _history.where((e) => e.status == 'Absent').length;

    return Scaffold(
      appBar: AppBar(
        title: Text(_student.name),
        backgroundColor: const Color(0xFF0D254C),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () async {
              final updated = await Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => AddEditStudentScreen(student: _student)),
              );
              if (updated == true && mounted) {
                Navigator.pop(context, true);
              }
            },
          ),
          IconButton(
            icon: const Icon(Icons.delete),
            onPressed: () async {
              if (_student.id != null) {
                await DatabaseHelper.instance.deleteStudent(_student.id!);
                if (mounted) Navigator.pop(context, true);
              }
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Card(
              elevation: 3,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(_student.name, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 6),
                    Text('Class: ${_student.studentClass}  |  Batch: ${_student.batchTime}'),
                    Text('Parent: ${_student.parentName} (${_student.whatsappNumber})'),
                    Text('Joined: ${_student.joinDate}'),
                    const Divider(height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Total: ₹${_student.totalFees.toStringAsFixed(0)}'),
                        Text('Paid: ₹${_student.paidFees.toStringAsFixed(0)}',
                            style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold)),
                        Text('Due: ₹${_student.pendingFees.toStringAsFixed(0)}',
                            style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _showCustomWhatsAppDialog,
                    icon: const Icon(Icons.chat),
                    label: const Text('Custom WhatsApp'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                if (_student.pendingFees > 0)
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        WhatsAppService.sendFeeReminder(
                          studentName: _student.name,
                          parentName: _student.parentName,
                          phoneNumber: _student.whatsappNumber,
                          pendingAmount: _student.pendingFees,
                        );
                      },
                      icon: const Icon(Icons.currency_rupee),
                      label: const Text('Fee Reminder'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.orange.shade800,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 20),
            Text(
              'Attendance History (Present: $presentCount | Absent: $absentCount)',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            if (_history.isEmpty)
              const Padding(
                padding: EdgeInsets.all(16),
                child: Text('Abhi tak koi attendance record nahi hai.'),
              )
            else
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _history.length,
                itemBuilder: (ctx, i) {
                  final rec = _history[i];
                  final isPresent = rec.status == 'Present';
                  return ListTile(
                    leading: Icon(
                      isPresent ? Icons.check_circle : Icons.cancel,
                      color: isPresent ? Colors.green : Colors.red,
                    ),
                    title: Text('Date: ${rec.date}'),
                    trailing: Text(
                      rec.status.toUpperCase(),
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: isPresent ? Colors.green : Colors.red,
                      ),
                    ),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }
}
