import 'package:flutter/material.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart' as p;
import 'package:url_launcher/url_launcher.dart';
import 'package:intl/intl.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const NamanMathsPrivateApp());
}

// ============================================================================
// 1. APP THEME & CLEAN 4-TAB NAVIGATION
// ============================================================================
class NamanMathsPrivateApp extends StatelessWidget {
  const NamanMathsPrivateApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Naman Maths Classes',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF0D254C)),
        useMaterial3: true,
      ),
      home: const MainShell(),
    );
  }
}

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    final screens = [
      const AttendanceScreen(),
      const MonthlyCalendarScreen(),
      const StudentsScreen(),
      const FeesAndBillScreen(),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Naman Maths Classes', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
            Text('+91 78987 84312 • Private Coaching Manager', style: TextStyle(fontSize: 11, color: Colors.amber)),
          ],
        ),
        backgroundColor: const Color(0xFF0D254C),
        foregroundColor: Colors.white,
      ),
      body: screens[_currentIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (i) => setState(() => _currentIndex = i),
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        destinations: const [
          NavigationDestination(icon: Icon(Icons.fact_check), label: 'Attendance'),
          NavigationDestination(icon: Icon(Icons.calendar_month), label: 'Calendar'),
          NavigationDestination(icon: Icon(Icons.groups), label: 'Students'),
          NavigationDestination(icon: Icon(Icons.receipt_long), label: 'Fees & Bill'),
        ],
      ),
    );
  }
}

// ============================================================================
// 2. DATA MODELS
// ============================================================================
class Student {
  final int? id;
  final String rollNo;
  final String name;
  final String studentClass;
  final String batchTime;
  final String parentName;
  final String whatsappNumber;
  final double totalFees;
  final double paidFees;
  final String paymentStatus; // 'Full Paid', 'Pending', 'Unpaid'
  final String joinDate;

  Student({
    this.id,
    required this.rollNo,
    required this.name,
    required this.studentClass,
    required this.batchTime,
    required this.parentName,
    required this.whatsappNumber,
    required this.totalFees,
    required this.paidFees,
    required this.paymentStatus,
    required this.joinDate,
  });

  double get pendingFees => (totalFees - paidFees) < 0 ? 0 : (totalFees - paidFees);

  Map<String, dynamic> toMap() => {
        'id': id,
        'rollNo': rollNo,
        'name': name,
        'studentClass': studentClass,
        'batchTime': batchTime,
        'parentName': parentName,
        'whatsappNumber': whatsappNumber,
        'totalFees': totalFees,
        'paidFees': paidFees,
        'paymentStatus': paymentStatus,
        'joinDate': joinDate,
      };

  factory Student.fromMap(Map<String, dynamic> m) => Student(
        id: m['id'],
        rollNo: m['rollNo'] ?? '',
        name: m['name'] ?? '',
        studentClass: m['studentClass'] ?? '',
        batchTime: m['batchTime'] ?? '',
        parentName: m['parentName'] ?? '',
        whatsappNumber: m['whatsappNumber'] ?? '',
        totalFees: (m['totalFees'] as num?)?.toDouble() ?? 0.0,
        paidFees: (m['paidFees'] as num?)?.toDouble() ?? 0.0,
        paymentStatus: m['paymentStatus'] ?? 'Pending',
        joinDate: m['joinDate'] ?? '',
      );
}

class FeeBill {
  final int? id;
  final String billNo;
  final int studentId;
  final String studentName;
  final String studentClass;
  final double amountPaid;
  final double totalFees;
  final double remainingDue;
  final String paymentMode; // Cash, UPI, Bank
  final String statusMark; // 'Full Payment' or 'Pending Payment'
  final String date;
  final String remarks;

  FeeBill({
    this.id,
    required this.billNo,
    required this.studentId,
    required this.studentName,
    required this.studentClass,
    required this.amountPaid,
    required this.totalFees,
    required this.remainingDue,
    required this.paymentMode,
    required this.statusMark,
    required this.date,
    required this.remarks,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'billNo': billNo,
        'studentId': studentId,
        'studentName': studentName,
        'studentClass': studentClass,
        'amountPaid': amountPaid,
        'totalFees': totalFees,
        'remainingDue': remainingDue,
        'paymentMode': paymentMode,
        'statusMark': statusMark,
        'date': date,
        'remarks': remarks,
      };

  factory FeeBill.fromMap(Map<String, dynamic> m) => FeeBill(
        id: m['id'],
        billNo: m['billNo'] ?? '',
        studentId: m['studentId'],
        studentName: m['studentName'] ?? '',
        studentClass: m['studentClass'] ?? '',
        amountPaid: (m['amountPaid'] as num).toDouble(),
        totalFees: (m['totalFees'] as num).toDouble(),
        remainingDue: (m['remainingDue'] as num).toDouble(),
        paymentMode: m['paymentMode'] ?? 'Cash',
        statusMark: m['statusMark'] ?? 'Pending Payment',
        date: m['date'] ?? '',
        remarks: m['remarks'] ?? '',
      );
}

class AttendanceRecord {
  final int? id;
  final int studentId;
  final String date; // dd-MM-yyyy
  final String monthKey; // MM-yyyy
  final String status; // 'Present' or 'Absent'

  AttendanceRecord({
    this.id,
    required this.studentId,
    required this.date,
    required this.monthKey,
    required this.status,
  });

  factory AttendanceRecord.fromMap(Map<String, dynamic> m) => AttendanceRecord(
        id: m['id'],
        studentId: m['studentId'],
        date: m['date'] ?? '',
        monthKey: m['monthKey'] ?? '',
        status: m['status'] ?? '',
      );
}

// ============================================================================
// 3. OFFLINE SQLITE DATABASE
// ============================================================================
class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    final dbPath = await getDatabasesPath();
    final path = p.join(dbPath, 'naman_maths_private_v3.db');
    _database = await openDatabase(path, version: 1, onCreate: _createDB);
    return _database!;
  }

  Future _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE students (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        rollNo TEXT,
        name TEXT NOT NULL,
        studentClass TEXT NOT NULL,
        batchTime TEXT NOT NULL,
        parentName TEXT NOT NULL,
        whatsappNumber TEXT NOT NULL,
        totalFees REAL NOT NULL,
        paidFees REAL NOT NULL,
        paymentStatus TEXT NOT NULL,
        joinDate TEXT NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE attendance (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        studentId INTEGER NOT NULL,
        date TEXT NOT NULL,
        monthKey TEXT NOT NULL,
        status TEXT NOT NULL,
        UNIQUE(studentId, date)
      )
    ''');
    await db.execute('''
      CREATE TABLE fee_bills (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        billNo TEXT NOT NULL,
        studentId INTEGER NOT NULL,
        studentName TEXT NOT NULL,
        studentClass TEXT NOT NULL,
        amountPaid REAL NOT NULL,
        totalFees REAL NOT NULL,
        remainingDue REAL NOT NULL,
        paymentMode TEXT NOT NULL,
        statusMark TEXT NOT NULL,
        date TEXT NOT NULL,
        remarks TEXT
      )
    ''');
  }

  // Students
  Future<int> insertStudent(Student s) async => (await database).insert('students', s.toMap());
  Future<List<Student>> getAllStudents() async =>
      (await (await database).query('students', orderBy: 'name ASC')).map((e) => Student.fromMap(e)).toList();
  Future<int> updateStudent(Student s) async =>
      (await database).update('students', s.toMap(), where: 'id = ?', whereArgs: [s.id]);
  Future<int> deleteStudent(int id) async {
    final db = await database;
    await db.delete('attendance', where: 'studentId = ?', whereArgs: [id]);
    await db.delete('fee_bills', where: 'studentId = ?', whereArgs: [id]);
    return db.delete('students', where: 'id = ?', whereArgs: [id]);
  }

  // Attendance
  Future<void> markAttendance(int studentId, String date, String monthKey, String status) async {
    await (await database).insert(
      'attendance',
      {'studentId': studentId, 'date': date, 'monthKey': monthKey, 'status': status},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<Map<int, String>> getAttendanceForDate(String date) async {
    final res = await (await database).query('attendance', where: 'date = ?', whereArgs: [date]);
    return {for (var r in res) r['studentId'] as int: r['status'] as String};
  }

  Future<List<AttendanceRecord>> getAttendanceForMonth(String monthKey) async {
    final res = await (await database).query('attendance', where: 'monthKey = ?', whereArgs: [monthKey]);
    return res.map((e) => AttendanceRecord.fromMap(e)).toList();
  }

  Future<List<AttendanceRecord>> getStudentAttendanceForMonth(int studentId, String monthKey) async {
    final res = await (await database).query(
      'attendance',
      where: 'studentId = ? AND monthKey = ?',
      whereArgs: [studentId, monthKey],
      orderBy: 'date ASC',
    );
    return res.map((e) => AttendanceRecord.fromMap(e)).toList();
  }

  // Bills & Fees
  Future<void> saveBillAndUpdateStudent(FeeBill bill, Student student, double newTotalFees, double newPaidFees, String newStatusMark) async {
    final db = await database;
    await db.insert('fee_bills', bill.toMap());
    await updateStudent(Student(
      id: student.id,
      rollNo: student.rollNo,
      name: student.name,
      studentClass: student.studentClass,
      batchTime: student.batchTime,
      parentName: student.parentName,
      whatsappNumber: student.whatsappNumber,
      totalFees: newTotalFees,
      paidFees: newPaidFees,
      paymentStatus: newStatusMark,
      joinDate: student.joinDate,
    ));
  }

  Future<List<FeeBill>> getAllBills() async =>
      (await (await database).query('fee_bills', orderBy: 'id DESC')).map((e) => FeeBill.fromMap(e)).toList();

  Future<List<FeeBill>> getStudentBills(int studentId) async =>
      (await (await database).query('fee_bills', where: 'studentId = ?', whereArgs: [studentId], orderBy: 'id DESC'))
          .map((e) => FeeBill.fromMap(e))
          .toList();
}

// ============================================================================
// 4. WHATSAPP SERVICE
// ============================================================================
class WhatsAppService {
  static const String instituteName = "Naman Maths Classes";
  static const String ownerPhone = "+91 78987 84312";

  static String _formatPhone(String phone) {
    String cleaned = phone.replaceAll(RegExp(r'[^0-9]'), '');
    if (cleaned.length == 10) cleaned = '91$cleaned';
    return cleaned;
  }

  static Future<bool> sendMessage({required String phoneNumber, required String message}) async {
    final formattedPhone = _formatPhone(phoneNumber);
    final encodedMsg = Uri.encodeComponent(message);
    final Uri whatsappUrl = Uri.parse("https://wa.me/$formattedPhone?text=$encodedMsg");
    if (await canLaunchUrl(whatsappUrl)) {
      return await launchUrl(whatsappUrl, mode: LaunchMode.externalApplication);
    }
    return false;
  }

  static Future<bool> makePhoneCall(String phoneNumber) async {
    final Uri telUrl = Uri.parse("tel:$phoneNumber");
    if (await canLaunchUrl(telUrl)) return await launchUrl(telUrl);
    return false;
  }

  static Future<bool> sendAbsentAlert({required Student student, required String date}) => sendMessage(
        phoneNumber: student.whatsappNumber,
        message: "Namaste *${student.parentName}* ji,\n\n"
            "Aapka ward *${student.name}* (${student.studentClass}) aaj दिनांक *$date* ko *$instituteName* mein *ABSENT* hai.\n\n"
            "Kripya dhyan dein.\n- *$instituteName* ($ownerPhone)",
      );

  static Future<bool> sendPresentAlert({required Student student, required String date}) => sendMessage(
        phoneNumber: student.whatsappNumber,
        message: "Namaste *${student.parentName}* ji,\n\n"
            "Aapka ward *${student.name}* (${student.studentClass}) aaj दिनांक *$date* ko *$instituteName* mein *PRESENT* hai.\n\n"
            "- *$instituteName* ($ownerPhone)",
      );

  static Future<bool> sendFeeBillOnWhatsApp({required Student student, required FeeBill bill}) => sendMessage(
        phoneNumber: student.whatsappNumber,
        message: "🧾 *FEE PAYMENT BILL / RECEIPT*\n"
            "*$instituteName* ($ownerPhone)\n"
            "==============================\n"
            "Bill No: *${bill.billNo}*\n"
            "Date: ${bill.date}\n"
            "Student: *${bill.studentName}* (${bill.studentClass})\n"
            "Total Fees: ₹${bill.totalFees.toStringAsFixed(0)}\n"
            "Amount Paid: *₹${bill.amountPaid.toStringAsFixed(0)}* (${bill.paymentMode})\n"
            "Remaining Due: *₹${bill.remainingDue.toStringAsFixed(0)}*\n"
            "Status: *${bill.statusMark.toUpperCase()}*\n"
            "==============================\n"
            "Dhanyawad! - *$instituteName*",
      );

  static Future<bool> sendPendingReminder({required Student student}) => sendMessage(
        phoneNumber: student.whatsappNumber,
        message: "Namaste *${student.parentName}* ji,\n\n"
            "*$instituteName* ki taraf se reminder: *${student.name}* (${student.studentClass}) ki *₹${student.pendingFees.toStringAsFixed(0)}* fees pending hai.\n\n"
            "Kripya samay par jama kar dein.\n- *$instituteName* ($ownerPhone)",
      );
}

// ============================================================================
// 5. TAB 1: DAILY ATTENDANCE + WHATSAPP ALERT
// ============================================================================
class AttendanceScreen extends StatefulWidget {
  const AttendanceScreen({super.key});

  @override
  State<AttendanceScreen> createState() => _AttendanceScreenState();
}

class _AttendanceScreenState extends State<AttendanceScreen> {
  List<Student> _students = [];
  Map<int, String> _attendanceMap = {};
  DateTime _selectedDate = DateTime.now();
  String _search = '';
  bool _autoWhatsAppOnAbsent = true;

  String get _dateStr => DateFormat('dd-MM-yyyy').format(_selectedDate);
  String get _monthKey => DateFormat('MM-yyyy').format(_selectedDate);

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final s = await DatabaseHelper.instance.getAllStudents();
    final a = await DatabaseHelper.instance.getAttendanceForDate(_dateStr);
    if (mounted) {
      setState(() {
        _students = s;
        _attendanceMap = a;
      });
    }
  }

  Future<void> _mark(Student student, String status) async {
    if (student.id == null) return;
    await DatabaseHelper.instance.markAttendance(student.id!, _dateStr, _monthKey, status);
    await _loadData();
    if (status == 'Absent' && _autoWhatsAppOnAbsent) {
      await WhatsAppService.sendAbsentAlert(student: student, date: _dateStr);
    }
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _students
        .where((s) =>
            s.name.toLowerCase().contains(_search.toLowerCase()) ||
            s.studentClass.toLowerCase().contains(_search.toLowerCase()))
        .toList();

    int pCount = _attendanceMap.values.where((v) => v == 'Present').length;
    int aCount = _attendanceMap.values.where((v) => v == 'Absent').length;

    return Column(
      children: [
        Container(
          color: const Color(0xFF14366E),
          padding: const EdgeInsets.all(12),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  InkWell(
                    onTap: () async {
                      final d = await showDatePicker(
                          context: context,
                          initialDate: _selectedDate,
                          firstDate: DateTime(2024),
                          lastDate: DateTime(2030));
                      if (d != null) {
                        setState(() => _selectedDate = d);
                        _loadData();
                      }
                    },
                    child: Row(
                      children: [
                        const Icon(Icons.calendar_today, color: Colors.amber, size: 18),
                        const SizedBox(width: 6),
                        Text('Date: $_dateStr',
                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ),
                  Text('Total: ${_students.length} | P: $pCount | A: $aCount',
                      style: const TextStyle(color: Colors.amberAccent, fontWeight: FontWeight.bold)),
                ],
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Absent par auto WhatsApp kholein:',
                      style: TextStyle(color: Colors.white70, fontSize: 13)),
                  Switch(
                    value: _autoWhatsAppOnAbsent,
                    activeColor: Colors.greenAccent,
                    onChanged: (v) => setState(() => _autoWhatsAppOnAbsent = v),
                  ),
                ],
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(10),
          child: TextField(
            decoration: InputDecoration(
              hintText: 'Student ka naam ya class search karein...',
              prefixIcon: const Icon(Icons.search),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
              contentPadding: const EdgeInsets.symmetric(vertical: 0),
            ),
            onChanged: (v) => setState(() => _search = v),
          ),
        ),
        Expanded(
          child: filtered.isEmpty
              ? const Center(
                  child: Text('Koi student nahi hai.
Niche "Students" tab mein jakar student add karein.',
                      textAlign: TextAlign.center))
              : ListView.builder(
                  itemCount: filtered.length,
                  itemBuilder: (ctx, i) {
                    final s = filtered[i];
                    final status = _attendanceMap[s.id];
                    return Card(
                      margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      child: ListTile(
                        title: Text(s.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text('${s.studentClass} • ${s.batchTime}'),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _attBtn('P', status == 'Present', Colors.green, () => _mark(s, 'Present')),
                            const SizedBox(width: 6),
                            _attBtn('A', status == 'Absent', Colors.red, () => _mark(s, 'Absent')),
                            IconButton(
                              icon: const Icon(Icons.chat, color: Colors.green),
                              tooltip: 'Send WhatsApp',
                              onPressed: () {
                                if (status == 'Absent') {
                                  WhatsAppService.sendAbsentAlert(student: s, date: _dateStr);
                                } else {
                                  WhatsAppService.sendPresentAlert(student: s, date: _dateStr);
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
    );
  }

  Widget _attBtn(String label, bool active, Color color, VoidCallback onTap) => InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          decoration:
              BoxDecoration(color: active ? color : Colors.grey.shade200, borderRadius: BorderRadius.circular(6)),
          child: Text(label,
              style: TextStyle(fontWeight: FontWeight.bold, color: active ? Colors.white : Colors.black87)),
        ),
      );
}

// ============================================================================
// 6. TAB 2: MONTHLY CALENDAR + HAR STUDENT KA MONTHLY P/A TOTAL
// ============================================================================
class MonthlyCalendarScreen extends StatefulWidget {
  const MonthlyCalendarScreen({super.key});

  @override
  State<MonthlyCalendarScreen> createState() => _MonthlyCalendarScreenState();
}

class _MonthlyCalendarScreenState extends State<MonthlyCalendarScreen> {
  DateTime _focusedMonth = DateTime(DateTime.now().year, DateTime.now().month, 1);
  DateTime _selectedDay = DateTime.now();
  List<Student> _students = [];
  List<AttendanceRecord> _monthRecords = [];

  String get _monthKey => DateFormat('MM-yyyy').format(_focusedMonth);
  String get _monthLabel => DateFormat('MMMM yyyy').format(_focusedMonth);
  String get _selectedDayStr => DateFormat('dd-MM-yyyy').format(_selectedDay);

  @override
  void initState() {
    super.initState();
    _loadMonthData();
  }

  Future<void> _loadMonthData() async {
    final s = await DatabaseHelper.instance.getAllStudents();
    final r = await DatabaseHelper.instance.getAttendanceForMonth(_monthKey);
    if (mounted) {
      setState(() {
        _students = s;
        _monthRecords = r;
      });
    }
  }

  void _changeMonth(int delta) {
    setState(() {
      _focusedMonth = DateTime(_focusedMonth.year, _focusedMonth.month + delta, 1);
      _selectedDay = _focusedMonth;
    });
    _loadMonthData();
  }

  @override
  Widget build(BuildContext context) {
    final daysInMonth = DateUtils.getDaysInMonth(_focusedMonth.year, _focusedMonth.month);
    final firstWeekday = _focusedMonth.weekday % 7; // Sunday = 0

    // Map day string -> {present: count, absent: count}
    final Map<String, Map<String, int>> dayCounts = {};
    for (var rec in _monthRecords) {
      dayCounts.putIfAbsent(rec.date, () => {'P': 0, 'A': 0});
      if (rec.status == 'Present') {
        dayCounts[rec.date]!['P'] = (dayCounts[rec.date]!['P'] ?? 0) + 1;
      } else if (rec.status == 'Absent') {
        dayCounts[rec.date]!['A'] = (dayCounts[rec.date]!['A'] ?? 0) + 1;
      }
    }

    final selectedDayP = dayCounts[_selectedDayStr]?['P'] ?? 0;
    final selectedDayA = dayCounts[_selectedDayStr]?['A'] ?? 0;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Month Selector Header
          Card(
            color: const Color(0xFF0D254C),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    icon: const Icon(Icons.chevron_left, color: Colors.white),
                    onPressed: () => _changeMonth(-1),
                  ),
                  Text(_monthLabel,
                      style: const TextStyle(color: Colors.amber, fontSize: 18, fontWeight: FontWeight.bold)),
                  IconButton(
                    icon: const Icon(Icons.chevron_right, color: Colors.white),
                    onPressed: () => _changeMonth(1),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),

          // Weekday Header
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              Text('Sun', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.red)),
              Text('Mon', style: TextStyle(fontWeight: FontWeight.bold)),
              Text('Tue', style: TextStyle(fontWeight: FontWeight.bold)),
              Text('Wed', style: TextStyle(fontWeight: FontWeight.bold)),
              Text('Thu', style: TextStyle(fontWeight: FontWeight.bold)),
              Text('Fri', style: TextStyle(fontWeight: FontWeight.bold)),
              Text('Sat', style: TextStyle(fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 6),

          // Calendar Grid showing P & A count on each date
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              childAspectRatio: 0.78,
              crossAxisSpacing: 4,
              mainAxisSpacing: 4,
            ),
            itemCount: firstWeekday + daysInMonth,
            itemBuilder: (ctx, idx) {
              if (idx < firstWeekday) return const SizedBox.shrink();
              final dayNum = idx - firstWeekday + 1;
              final cellDate = DateTime(_focusedMonth.year, _focusedMonth.month, dayNum);
              final cellDateStr = DateFormat('dd-MM-yyyy').format(cellDate);
              final p = dayCounts[cellDateStr]?['P'] ?? 0;
              final a = dayCounts[cellDateStr]?['A'] ?? 0;
              final isSelected = cellDateStr == _selectedDayStr;

              return InkWell(
                onTap: () => setState(() => _selectedDay = cellDate),
                child: Container(
                  decoration: BoxDecoration(
                    color: isSelected ? const Color(0xFF0D254C).withOpacity(0.15) : Colors.grey.shade100,
                    border: Border.all(color: isSelected ? const Color(0xFF0D254C) : Colors.grey.shade300, width: isSelected ? 2 : 1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  padding: const EdgeInsets.all(2),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text('$dayNum', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                      if (p > 0 || a > 0) ...[
                        Text('P:$p', style: const TextStyle(fontSize: 9, color: Colors.green, fontWeight: FontWeight.bold)),
                        Text('A:$a', style: const TextStyle(fontSize: 9, color: Colors.red, fontWeight: FontWeight.bold)),
                      ] else
                        const Text('-', style: TextStyle(fontSize: 9, color: Colors.grey)),
                    ],
                  ),
                ),
              );
            },
          ),

          const SizedBox(height: 10),
          // Selected Date Summary Bar
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: Colors.amber.shade100, borderRadius: BorderRadius.circular(8)),
            child: Text(
              'Selected Date ($_selectedDayStr):  Present = $selectedDayP  |  Absent = $selectedDayA',
              style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF0D254C)),
              textAlign: TextAlign.center,
            ),
          ),

          const SizedBox(height: 16),
          Text('$_monthLabel - Har Student Ka Monthly Total',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF0D254C))),
          const SizedBox(height: 8),

          if (_students.isEmpty)
            const Text('Koi student add nahi hai.')
          else
            ..._students.map((st) {
              final stRecs = _monthRecords.where((r) => r.studentId == st.id).toList();
              final pTotal = stRecs.where((r) => r.status == 'Present').length;
              final aTotal = stRecs.where((r) => r.status == 'Absent').length;
              return Card(
                margin: const EdgeInsets.symmetric(vertical: 4),
                child: ListTile(
                  title: Text(st.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text('${st.studentClass} • ${st.batchTime}'),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(color: Colors.green.shade100, borderRadius: BorderRadius.circular(6)),
                        child: Text('P: $pTotal', style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold)),
                      ),
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(color: Colors.red.shade100, borderRadius: BorderRadius.circular(6)),
                        child: Text('A: $aTotal', style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
                      ),
                    ],
                  ),
                ),
              );
            }),
        ],
      ),
    );
  }
}

// ============================================================================
// 7. TAB 3: STUDENTS MANAGEMENT (ADD / EDIT / MONTHLY REPORT / CALL / WA)
// ============================================================================
class StudentsScreen extends StatefulWidget {
  const StudentsScreen({super.key});

  @override
  State<StudentsScreen> createState() => _StudentsScreenState();
}

class _StudentsScreenState extends State<StudentsScreen> {
  List<Student> _students = [];
  String _search = '';

  @override
  void initState() {
    super.initState();
    _loadStudents();
  }

  Future<void> _loadStudents() async {
    final list = await DatabaseHelper.instance.getAllStudents();
    if (mounted) setState(() => _students = list);
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _students
        .where((s) =>
            s.name.toLowerCase().contains(_search.toLowerCase()) ||
            s.studentClass.toLowerCase().contains(_search.toLowerCase()) ||
            s.whatsappNumber.contains(_search))
        .toList();

    return Scaffold(
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(10),
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Student ka naam, class ya number search karein...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                contentPadding: const EdgeInsets.symmetric(vertical: 0),
              ),
              onChanged: (v) => setState(() => _search = v),
            ),
          ),
          Expanded(
            child: filtered.isEmpty
                ? const Center(child: Text('Koi student nahi hai. Niche "+ Add Student" par click karein.'))
                : ListView.builder(
                    itemCount: filtered.length,
                    itemBuilder: (ctx, i) {
                      final s = filtered[i];
                      final isFull = s.paymentStatus == 'Full Paid' || s.pendingFees <= 0;
                      return Card(
                        margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                        child: ListTile(
                          onTap: () async {
                            await Navigator.push(
                                context, MaterialPageRoute(builder: (_) => StudentDetailScreen(student: s)));
                            _loadStudents();
                          },
                          leading: CircleAvatar(
                            backgroundColor: const Color(0xFF0D254C),
                            child: Text(s.name.isNotEmpty ? s.name[0].toUpperCase() : 'S',
                                style: const TextStyle(color: Colors.amber)),
                          ),
                          title: Text(s.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                          subtitle: Text(
                              '${s.studentClass} • ${s.batchTime}
Status: ${isFull ? "FULL PAID" : "PENDING (₹${s.pendingFees.toStringAsFixed(0)})"}'),
                          isThreeLine: true,
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.call, color: Colors.blue),
                                onPressed: () => WhatsAppService.makePhoneCall(s.whatsappNumber),
                              ),
                              IconButton(
                                icon: const Icon(Icons.chat, color: Colors.green),
                                onPressed: () => WhatsAppService.sendMessage(
                                  phoneNumber: s.whatsappNumber,
                                  message: "Namaste *${s.parentName}* ji,
Naman Maths Classes (+91 78987 84312): ",
                                ),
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
          final added =
              await Navigator.push(context, MaterialPageRoute(builder: (_) => const AddEditStudentScreen()));
          if (added == true) _loadStudents();
        },
        backgroundColor: const Color(0xFF0D254C),
        foregroundColor: Colors.white,
        icon: const Icon(Icons.person_add),
        label: const Text('Add Student'),
      ),
    );
  }
}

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
  String _paymentStatus = 'Pending';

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
        text: widget.student != null ? widget.student!.totalFees.toStringAsFixed(0) : '5000');
    _paidFeeController =
        TextEditingController(text: widget.student != null ? widget.student!.paidFees.toStringAsFixed(0) : '0');
    if (widget.student != null) {
      if (_classes.contains(widget.student!.studentClass)) _selectedClass = widget.student!.studentClass;
      _paymentStatus = widget.student!.paymentStatus;
    }
  }

  Future<void> _saveStudent() async {
    if (!_formKey.currentState!.validate()) return;
    final total = double.tryParse(_totalFeeController.text.trim()) ?? 0.0;
    final paid = double.tryParse(_paidFeeController.text.trim()) ?? 0.0;
    final autoRoll = widget.student?.rollNo ?? 'NMC-${DateTime.now().millisecondsSinceEpoch.toString().substring(9)}';

    final student = Student(
      id: widget.student?.id,
      rollNo: autoRoll,
      name: _nameController.text.trim(),
      studentClass: _selectedClass,
      batchTime: _batchController.text.trim(),
      parentName: _parentController.text.trim(),
      whatsappNumber: _phoneController.text.trim(),
      totalFees: total,
      paidFees: paid,
      paymentStatus: _paymentStatus,
      joinDate: widget.student?.joinDate ?? DateFormat('dd-MM-yyyy').format(DateTime.now()),
    );

    if (widget.student == null) {
      await DatabaseHelper.instance.insertStudent(student);
    } else {
      await DatabaseHelper.instance.updateStudent(student);
    }
    if (mounted) Navigator.pop(context, true);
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
                    labelText: 'Student Full Name *', prefixIcon: Icon(Icons.person), border: OutlineInputBorder()),
                validator: (v) => v == null || v.trim().isEmpty ? 'Student name zaroori hai' : null,
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: _selectedClass,
                decoration: const InputDecoration(
                    labelText: 'Class / Course *', prefixIcon: Icon(Icons.school), border: OutlineInputBorder()),
                items: _classes.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                onChanged: (val) => setState(() => _selectedClass = val!),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _batchController,
                decoration: const InputDecoration(
                    labelText: 'Batch Timing (e.g. 4:00 PM - 5:00 PM)',
                    prefixIcon: Icon(Icons.access_time),
                    border: OutlineInputBorder()),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _parentController,
                decoration: const InputDecoration(
                    labelText: 'Parent / Father Name *',
                    prefixIcon: Icon(Icons.family_restroom),
                    border: OutlineInputBorder()),
                validator: (v) => v == null || v.trim().isEmpty ? 'Parent name zaroori hai' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                    labelText: 'Parent WhatsApp Number (10 digits) *',
                    prefixIcon: Icon(Icons.chat, color: Colors.green),
                    border: OutlineInputBorder()),
                validator: (v) => v == null || v.trim().length < 10 ? 'Valid 10-digit WhatsApp number daalein' : null,
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _totalFeeController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                          labelText: 'Total Fees (₹)',
                          prefixIcon: Icon(Icons.currency_rupee),
                          border: OutlineInputBorder()),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextFormField(
                      controller: _paidFeeController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                          labelText: 'Paid Fees (₹)',
                          prefixIcon: Icon(Icons.check_circle_outline),
                          border: OutlineInputBorder()),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: _paymentStatus,
                decoration: const InputDecoration(
                    labelText: 'Payment Status Mark', prefixIcon: Icon(Icons.verified), border: OutlineInputBorder()),
                items: ['Full Paid', 'Pending']
                    .map((st) => DropdownMenuItem(value: st, child: Text(st)))
                    .toList(),
                onChanged: (val) => setState(() => _paymentStatus = val!),
              ),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                onPressed: _saveStudent,
                icon: const Icon(Icons.save),
                label: Text(isEdit ? 'UPDATE STUDENT' : 'SAVE STUDENT',
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF0D254C),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 15)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class StudentDetailScreen extends StatefulWidget {
  final Student student;
  const StudentDetailScreen({super.key, required this.student});

  @override
  State<StudentDetailScreen> createState() => _StudentDetailScreenState();
}

class _StudentDetailScreenState extends State<StudentDetailScreen> {
  late Student _student;
  DateTime _selectedMonth = DateTime(DateTime.now().year, DateTime.now().month, 1);
  List<AttendanceRecord> _monthlyAttendance = [];
  List<FeeBill> _bills = [];

  String get _monthKey => DateFormat('MM-yyyy').format(_selectedMonth);
  String get _monthLabel => DateFormat('MMMM yyyy').format(_selectedMonth);

  @override
  void initState() {
    super.initState();
    _student = widget.student;
    _loadDetails();
  }

  Future<void> _loadDetails() async {
    if (_student.id == null) return;
    final all = await DatabaseHelper.instance.getAllStudents();
    final updated = all.firstWhere((e) => e.id == _student.id, orElse: () => _student);
    final att = await DatabaseHelper.instance.getStudentAttendanceForMonth(_student.id!, _monthKey);
    final bills = await DatabaseHelper.instance.getStudentBills(_student.id!);
    if (mounted) {
      setState(() {
        _student = updated;
        _monthlyAttendance = att;
        _bills = bills;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final pCount = _monthlyAttendance.where((e) => e.status == 'Present').length;
    final aCount = _monthlyAttendance.where((e) => e.status == 'Absent').length;
    final isFullPaid = _student.paymentStatus == 'Full Paid' || _student.pendingFees <= 0;

    return Scaffold(
      appBar: AppBar(
        title: Text(_student.name),
        backgroundColor: const Color(0xFF0D254C),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () async {
              final res = await Navigator.push(
                  context, MaterialPageRoute(builder: (_) => AddEditStudentScreen(student: _student)));
              if (res == true) _loadDetails();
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
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('${_student.studentClass} • ${_student.batchTime}',
                            style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF0D254C))),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: isFullPaid ? Colors.green.shade100 : Colors.orange.shade100,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            isFullPaid ? 'FULL PAYMENT' : 'PENDING PAYMENT',
                            style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: isFullPaid ? Colors.green.shade800 : Colors.orange.shade900),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text('Parent: ${_student.parentName} (${_student.whatsappNumber})'),
                    const Divider(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _statBox('Total Fees', '₹${_student.totalFees.toStringAsFixed(0)}', Colors.black87),
                        _statBox('Paid', '₹${_student.paidFees.toStringAsFixed(0)}', Colors.green),
                        _statBox('Pending', '₹${_student.pendingFees.toStringAsFixed(0)}', Colors.red),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),

            // Month-wise Attendance Viewer for this Student
            Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.chevron_left),
                          onPressed: () {
                            setState(() => _selectedMonth = DateTime(_selectedMonth.year, _selectedMonth.month - 1, 1));
                            _loadDetails();
                          },
                        ),
                        Text('Attendance: $_monthLabel', style: const TextStyle(fontWeight: FontWeight.bold)),
                        IconButton(
                          icon: const Icon(Icons.chevron_right),
                          onPressed: () {
                            setState(() => _selectedMonth = DateTime(_selectedMonth.year, _selectedMonth.month + 1, 1));
                            _loadDetails();
                          },
                        ),
                      ],
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _statBox('Month Present', '$pCount Days', Colors.green),
                        _statBox('Month Absent', '$aCount Days', Colors.red),
                      ],
                    ),
                    const Divider(),
                    if (_monthlyAttendance.isEmpty)
                      const Padding(padding: EdgeInsets.all(8), child: Text('Is mahine koi attendance entry nahi hai.'))
                    else
                      ..._monthlyAttendance.map((rec) => ListTile(
                            dense: true,
                            leading: Icon(rec.status == 'Present' ? Icons.check_circle : Icons.cancel,
                                color: rec.status == 'Present' ? Colors.green : Colors.red, size: 20),
                            title: Text(rec.date),
                            trailing: Text(rec.status,
                                style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: rec.status == 'Present' ? Colors.green : Colors.red)),
                          )),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),
            const Text('Generated Bills History', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 6),
            if (_bills.isEmpty)
              const Text('Abhi koi bill generate nahi hua hai.', style: TextStyle(color: Colors.grey))
            else
              ..._bills.map((b) => Card(
                    child: ListTile(
                      leading: const Icon(Icons.receipt, color: Colors.green),
                      title: Text('${b.billNo} • Paid: ₹${b.amountPaid.toStringAsFixed(0)}'),
                      subtitle: Text('${b.date} • ${b.statusMark} • Due: ₹${b.remainingDue.toStringAsFixed(0)}'),
                      trailing: IconButton(
                        icon: const Icon(Icons.share, color: Colors.green),
                        onPressed: () => WhatsAppService.sendFeeBillOnWhatsApp(student: _student, bill: b),
                      ),
                    ),
                  )),
          ],
        ),
      ),
    );
  }

  Widget _statBox(String label, String val, Color c) => Column(
        children: [
          Text(val, style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: c)),
          Text(label, style: const TextStyle(fontSize: 11, color: Colors.grey)),
        ],
      );
}

// ============================================================================
// 8. TAB 4: BILL GENERATOR & FEES TRACKER (PENDING / FULL PAYMENT MARK)
// ============================================================================
class FeesAndBillScreen extends StatefulWidget {
  const FeesAndBillScreen({super.key});

  @override
  State<FeesAndBillScreen> createState() => _FeesAndBillScreenState();
}

class _FeesAndBillScreenState extends State<FeesAndBillScreen> {
  List<Student> _students = [];
  List<FeeBill> _bills = [];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final s = await DatabaseHelper.instance.getAllStudents();
    final b = await DatabaseHelper.instance.getAllBills();
    if (mounted) {
      setState(() {
        _students = s;
        _bills = b;
      });
    }
  }

  void _showGenerateBillDialog({Student? preselected}) {
    if (_students.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Pehle student add karein!')));
      return;
    }

    Student selectedStudent = preselected ?? _students.first;
    final totalFeeCtrl = TextEditingController(text: selectedStudent.totalFees.toStringAsFixed(0));
    final alreadyPaidCtrl = TextEditingController(text: selectedStudent.paidFees.toStringAsFixed(0));
    final payingNowCtrl = TextEditingController(
      text: selectedStudent.pendingFees > 0 ? selectedStudent.pendingFees.toStringAsFixed(0) : '0',
    );
    final remarksCtrl = TextEditingController();
    String mode = 'UPI';
    String statusMark = selectedStudent.pendingFees <= 0 ? 'Full Payment' : 'Pending Payment';
    bool sendWhatsApp = true;

    void recalculateStatus(StateSetter setDState) {
      final total = double.tryParse(totalFeeCtrl.text.trim()) ?? 0;
      final prevPaid = double.tryParse(alreadyPaidCtrl.text.trim()) ?? 0;
      final nowPay = double.tryParse(payingNowCtrl.text.trim()) ?? 0;
      final rem = total - (prevPaid + nowPay);
      setDState(() {
        statusMark = rem <= 0 ? 'Full Payment' : 'Pending Payment';
      });
    }

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDState) {
          final total = double.tryParse(totalFeeCtrl.text.trim()) ?? 0;
          final prevPaid = double.tryParse(alreadyPaidCtrl.text.trim()) ?? 0;
          final nowPay = double.tryParse(payingNowCtrl.text.trim()) ?? 0;
          final remaining = (total - (prevPaid + nowPay)) < 0 ? 0.0 : (total - (prevPaid + nowPay));

          return AlertDialog(
            title: const Text('Generate Fee Bill'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  DropdownButtonFormField<Student>(
                    value: selectedStudent,
                    decoration: const InputDecoration(labelText: 'Select Student', border: OutlineInputBorder()),
                    items: _students
                        .map((s) => DropdownMenuItem(value: s, child: Text('${s.name} (${s.studentClass})')))
                        .toList(),
                    onChanged: (v) {
                      if (v == null) return;
                      setDState(() {
                        selectedStudent = v;
                        totalFeeCtrl.text = v.totalFees.toStringAsFixed(0);
                        alreadyPaidCtrl.text = v.paidFees.toStringAsFixed(0);
                        payingNowCtrl.text = v.pendingFees > 0 ? v.pendingFees.toStringAsFixed(0) : '0';
                        statusMark = v.pendingFees <= 0 ? 'Full Payment' : 'Pending Payment';
                      });
                    },
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: totalFeeCtrl,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(labelText: 'Total Fees (₹)', border: OutlineInputBorder()),
                          onChanged: (_) => recalculateStatus(setDState),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: TextField(
                          controller: alreadyPaidCtrl,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(labelText: 'Prev Paid (₹)', border: OutlineInputBorder()),
                          onChanged: (_) => recalculateStatus(setDState),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: payingNowCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Abhi Jama Kiya (Kam / Jyada Amount ₹) *',
                      border: OutlineInputBorder(),
                    ),
                    onChanged: (_) => recalculateStatus(setDState),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.all(8),
                    color: Colors.grey.shade100,
                    child: Text(
                      'Remaining Pending Balance: ₹${remaining.toStringAsFixed(0)}',
                      style: TextStyle(
                          fontWeight: FontWeight.bold, color: remaining > 0 ? Colors.red : Colors.green),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  const SizedBox(height: 10),
                  // Explicit Option to Mark Pending Payment or Full Payment
                  DropdownButtonFormField<String>(
                    value: statusMark,
                    decoration: const InputDecoration(
                        labelText: 'Payment Status Mark *', border: OutlineInputBorder()),
                    items: ['Pending Payment', 'Full Payment']
                        .map((m) => DropdownMenuItem(value: m, child: Text(m)))
                        .toList(),
                    onChanged: (v) => setDState(() => statusMark = v!),
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<String>(
                    value: mode,
                    decoration: const InputDecoration(labelText: 'Payment Mode', border: OutlineInputBorder()),
                    items: ['UPI', 'Cash', 'Bank Transfer']
                        .map((m) => DropdownMenuItem(value: m, child: Text(m)))
                        .toList(),
                    onChanged: (v) => setDState(() => mode = v!),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: remarksCtrl,
                    decoration: const InputDecoration(labelText: 'Remarks (Optional)', border: OutlineInputBorder()),
                  ),
                  SwitchListTile(
                    title: const Text('Bill WhatsApp par bhejein', style: TextStyle(fontSize: 13)),
                    value: sendWhatsApp,
                    activeColor: Colors.green,
                    onChanged: (v) => setDState(() => sendWhatsApp = v),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
              ElevatedButton.icon(
                onPressed: () async {
                  if (selectedStudent.id == null) return;
                  final newTotal = double.tryParse(totalFeeCtrl.text.trim()) ?? selectedStudent.totalFees;
                  final prevPaid = double.tryParse(alreadyPaidCtrl.text.trim()) ?? selectedStudent.paidFees;
                  final nowPaying = double.tryParse(payingNowCtrl.text.trim()) ?? 0;
                  final updatedPaid = prevPaid + nowPaying;
                  final remDue = (newTotal - updatedPaid) < 0 ? 0.0 : (newTotal - updatedPaid);
                  final billNo = 'BILL-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}';

                  final bill = FeeBill(
                    billNo: billNo,
                    studentId: selectedStudent.id!,
                    studentName: selectedStudent.name,
                    studentClass: selectedStudent.studentClass,
                    amountPaid: nowPaying,
                    totalFees: newTotal,
                    remainingDue: remDue,
                    paymentMode: mode,
                    statusMark: statusMark,
                    date: DateFormat('dd-MM-yyyy').format(DateTime.now()),
                    remarks: remarksCtrl.text.trim(),
                  );

                  final studentStatus = statusMark == 'Full Payment' ? 'Full Paid' : 'Pending';
                  await DatabaseHelper.instance.saveBillAndUpdateStudent(
                    bill,
                    selectedStudent,
                    newTotal,
                    updatedPaid,
                    studentStatus,
                  );

                  Navigator.pop(ctx);
                  await _loadData();

                  if (sendWhatsApp) {
                    await WhatsAppService.sendFeeBillOnWhatsApp(student: selectedStudent, bill: bill);
                  }
                },
                icon: const Icon(Icons.receipt_long),
                label: const Text('Generate Bill'),
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0D254C), foregroundColor: Colors.white),
              ),
            ],
          );
        },
      ),
    );
  }

  void _showBillPreviewDialog(FeeBill bill, Student? student) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        contentPadding: EdgeInsets.zero,
        content: Container(
          width: 310,
          decoration: BoxDecoration(border: Border.all(color: const Color(0xFF0D254C), width: 2)),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                color: const Color(0xFF0D254C),
                child: const Column(
                  children: [
                    Text('NAMAN MATHS CLASSES',
                        style: TextStyle(color: Colors.amber, fontWeight: FontWeight.bold, fontSize: 16)),
                    Text('+91 78987 84312 • FEE BILL', style: TextStyle(color: Colors.white70, fontSize: 11)),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  children: [
                    _billRow('Bill No', bill.billNo),
                    _billRow('Date', bill.date),
                    _billRow('Student', '${bill.studentName} (${bill.studentClass})'),
                    const Divider(),
                    _billRow('Total Fees', '₹${bill.totalFees.toStringAsFixed(0)}'),
                    _billRow('Amount Paid', '₹${bill.amountPaid.toStringAsFixed(0)} (${bill.paymentMode})'),
                    _billRow('Pending Due', '₹${bill.remainingDue.toStringAsFixed(0)}'),
                    const Divider(),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: bill.statusMark == 'Full Payment' ? Colors.green.shade100 : Colors.orange.shade100,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        bill.statusMark.toUpperCase(),
                        style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: bill.statusMark == 'Full Payment' ? Colors.green.shade900 : Colors.orange.shade900),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Close')),
          if (student != null)
            ElevatedButton.icon(
              onPressed: () {
                Navigator.pop(ctx);
                WhatsAppService.sendFeeBillOnWhatsApp(student: student, bill: bill);
              },
              icon: const Icon(Icons.share),
              label: const Text('Share on WhatsApp'),
              style: ElevatedButton.styleFrom(backgroundColor: Colors.green, foregroundColor: Colors.white),
            ),
        ],
      ),
    );
  }

  Widget _billRow(String k, String v) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('$k:', style: const TextStyle(color: Colors.grey, fontSize: 13)),
            Text(v, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
          ],
        ),
      );

  @override
  Widget build(BuildContext context) {
    final pendingStudents =
        _students.where((s) => s.paymentStatus == 'Pending' || s.pendingFees > 0).toList();
    double totalCollected = _students.fold(0, (sum, s) => sum + s.paidFees);
    double totalPending = _students.fold(0, (sum, s) => sum + s.pendingFees);

    return Scaffold(
      body: DefaultTabController(
        length: 2,
        child: Column(
          children: [
            Container(
              color: const Color(0xFF0D254C),
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  Column(
                    children: [
                      Text('₹${totalCollected.toStringAsFixed(0)}',
                          style: const TextStyle(color: Colors.greenAccent, fontSize: 18, fontWeight: FontWeight.bold)),
                      const Text('Total Paid', style: TextStyle(color: Colors.white70, fontSize: 12)),
                    ],
                  ),
                  Column(
                    children: [
                      Text('₹${totalPending.toStringAsFixed(0)}',
                          style: const TextStyle(color: Colors.amber, fontSize: 18, fontWeight: FontWeight.bold)),
                      const Text('Pending Dues', style: TextStyle(color: Colors.white70, fontSize: 12)),
                    ],
                  ),
                ],
              ),
            ),
            const TabBar(
              labelColor: Color(0xFF0D254C),
              tabs: [Tab(text: 'Generated Bills'), Tab(text: 'Pending Students')],
            ),
            Expanded(
              child: TabBarView(
                children: [
                  // Tab 1: Generated Bills
                  _bills.isEmpty
                      ? const Center(child: Text('Koi bill nahi bana hai.
Niche "+ Generate Bill" dabakar bill banayein.', textAlign: TextAlign.center))
                      : ListView.builder(
                          itemCount: _bills.length,
                          itemBuilder: (ctx, i) {
                            final b = _bills[i];
                            final st = _students.where((s) => s.id == b.studentId).firstOrNull;
                            final isFull = b.statusMark == 'Full Payment';
                            return Card(
                              margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                              child: ListTile(
                                onTap: () => _showBillPreviewDialog(b, st),
                                leading: Icon(Icons.receipt_long, color: isFull ? Colors.green : Colors.orange),
                                title: Text('${b.studentName} • ₹${b.amountPaid.toStringAsFixed(0)}',
                                    style: const TextStyle(fontWeight: FontWeight.bold)),
                                subtitle: Text('${b.billNo} • ${b.date}
${b.statusMark} (Due: ₹${b.remainingDue.toStringAsFixed(0)})'),
                                isThreeLine: true,
                                trailing: st != null
                                    ? IconButton(
                                        icon: const Icon(Icons.chat, color: Colors.green),
                                        onPressed: () => WhatsAppService.sendFeeBillOnWhatsApp(student: st, bill: b),
                                      )
                                    : null,
                              ),
                            );
                          },
                        ),

                  // Tab 2: Pending Payment Students
                  pendingStudents.isEmpty
                      ? const Center(child: Text('Sabhi students ka Full Payment clear hai! 🎉'))
                      : ListView.builder(
                          itemCount: pendingStudents.length,
                          itemBuilder: (ctx, i) {
                            final s = pendingStudents[i];
                            return Card(
                              margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                              child: ListTile(
                                title: Text(s.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                                subtitle: Text('${s.studentClass} • Pending: ₹${s.pendingFees.toStringAsFixed(0)}'),
                                trailing: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    IconButton(
                                      icon: const Icon(Icons.chat, color: Colors.orange),
                                      tooltip: 'Send Reminder',
                                      onPressed: () => WhatsAppService.sendPendingReminder(student: s),
                                    ),
                                    ElevatedButton(
                                      onPressed: () => _showGenerateBillDialog(preselected: s),
                                      style: ElevatedButton.styleFrom(
                                          backgroundColor: const Color(0xFF0D254C), foregroundColor: Colors.white),
                                      child: const Text('Bill'),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                ],
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showGenerateBillDialog(),
        backgroundColor: const Color(0xFF0D254C),
        foregroundColor: Colors.white,
        icon: const Icon(Icons.receipt),
        label: const Text('Generate Bill'),
      ),
    );
  }
}
