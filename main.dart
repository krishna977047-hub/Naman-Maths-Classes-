import 'package:flutter/material.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart' as p;
import 'package:url_launcher/url_launcher.dart';
import 'package:intl/intl.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const NamanMathsProApp());
}

// ============================================================================
// 1. APP THEME & MAIN SHELL
// ============================================================================
class NamanMathsProApp extends StatelessWidget {
  const NamanMathsProApp({super.key});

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

  void _switchTab(int index) {
    setState(() => _currentIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    final screens = [
      DashboardScreen(onSwitchTab: _switchTab),
      const StudentsScreen(),
      const AttendanceScreen(),
      const FeesScreen(),
      const AcademicsScreen(),
      const MoreScreen(),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Naman Maths Classes', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
            Text('+91 78987 84312 • Pro Edition', style: TextStyle(fontSize: 11, color: Colors.amber)),
          ],
        ),
        backgroundColor: const Color(0xFF0D254C),
        foregroundColor: Colors.white,
      ),
      body: screens[_currentIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: _switchTab,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        destinations: const [
          NavigationDestination(icon: Icon(Icons.dashboard), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.groups), label: 'Students'),
          NavigationDestination(icon: Icon(Icons.fact_check), label: 'Attend.'),
          NavigationDestination(icon: Icon(Icons.currency_rupee), label: 'Fees'),
          NavigationDestination(icon: Icon(Icons.menu_book), label: 'Maths'),
          NavigationDestination(icon: Icon(Icons.grid_view), label: 'More'),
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
  final String schoolName;
  final String parentName;
  final String whatsappNumber;
  final String address;
  final double totalFees;
  final double paidFees;
  final String feeDueDate;
  final String joinDate;

  Student({
    this.id,
    required this.rollNo,
    required this.name,
    required this.studentClass,
    required this.batchTime,
    required this.schoolName,
    required this.parentName,
    required this.whatsappNumber,
    required this.address,
    required this.totalFees,
    required this.paidFees,
    required this.feeDueDate,
    required this.joinDate,
  });

  double get pendingFees => (totalFees - paidFees) < 0 ? 0 : (totalFees - paidFees);

  Map<String, dynamic> toMap() => {
        'id': id,
        'rollNo': rollNo,
        'name': name,
        'studentClass': studentClass,
        'batchTime': batchTime,
        'schoolName': schoolName,
        'parentName': parentName,
        'whatsappNumber': whatsappNumber,
        'address': address,
        'totalFees': totalFees,
        'paidFees': paidFees,
        'feeDueDate': feeDueDate,
        'joinDate': joinDate,
      };

  factory Student.fromMap(Map<String, dynamic> m) => Student(
        id: m['id'],
        rollNo: m['rollNo'] ?? '',
        name: m['name'] ?? '',
        studentClass: m['studentClass'] ?? '',
        batchTime: m['batchTime'] ?? '',
        schoolName: m['schoolName'] ?? '',
        parentName: m['parentName'] ?? '',
        whatsappNumber: m['whatsappNumber'] ?? '',
        address: m['address'] ?? '',
        totalFees: (m['totalFees'] as num?)?.toDouble() ?? 0.0,
        paidFees: (m['paidFees'] as num?)?.toDouble() ?? 0.0,
        feeDueDate: m['feeDueDate'] ?? '',
        joinDate: m['joinDate'] ?? '',
      );
}

class FeePayment {
  final int? id;
  final int studentId;
  final String studentName;
  final double amount;
  final String paymentMode;
  final String date;
  final String receiptNo;
  final String remarks;

  FeePayment({
    this.id,
    required this.studentId,
    required this.studentName,
    required this.amount,
    required this.paymentMode,
    required this.date,
    required this.receiptNo,
    required this.remarks,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'studentId': studentId,
        'studentName': studentName,
        'amount': amount,
        'paymentMode': paymentMode,
        'date': date,
        'receiptNo': receiptNo,
        'remarks': remarks,
      };

  factory FeePayment.fromMap(Map<String, dynamic> m) => FeePayment(
        id: m['id'],
        studentId: m['studentId'],
        studentName: m['studentName'] ?? '',
        amount: (m['amount'] as num).toDouble(),
        paymentMode: m['paymentMode'] ?? 'Cash',
        date: m['date'] ?? '',
        receiptNo: m['receiptNo'] ?? '',
        remarks: m['remarks'] ?? '',
      );
}

class TestResult {
  final int? id;
  final int studentId;
  final String studentName;
  final String studentClass;
  final String testTitle;
  final String topic;
  final double marksObtained;
  final double maxMarks;
  final String testDate;

  TestResult({
    this.id,
    required this.studentId,
    required this.studentName,
    required this.studentClass,
    required this.testTitle,
    required this.topic,
    required this.marksObtained,
    required this.maxMarks,
    required this.testDate,
  });

  double get percentage => maxMarks > 0 ? (marksObtained / maxMarks) * 100 : 0;

  Map<String, dynamic> toMap() => {
        'id': id,
        'studentId': studentId,
        'studentName': studentName,
        'studentClass': studentClass,
        'testTitle': testTitle,
        'topic': topic,
        'marksObtained': marksObtained,
        'maxMarks': maxMarks,
        'testDate': testDate,
      };

  factory TestResult.fromMap(Map<String, dynamic> m) => TestResult(
        id: m['id'],
        studentId: m['studentId'],
        studentName: m['studentName'] ?? '',
        studentClass: m['studentClass'] ?? '',
        testTitle: m['testTitle'] ?? '',
        topic: m['topic'] ?? '',
        marksObtained: (m['marksObtained'] as num).toDouble(),
        maxMarks: (m['maxMarks'] as num).toDouble(),
        testDate: m['testDate'] ?? '',
      );
}

class HomeworkNote {
  final int? id;
  final String targetClass;
  final String title;
  final String description;
  final String linkOrFormula;
  final String date;

  HomeworkNote({
    this.id,
    required this.targetClass,
    required this.title,
    required this.description,
    required this.linkOrFormula,
    required this.date,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'targetClass': targetClass,
        'title': title,
        'description': description,
        'linkOrFormula': linkOrFormula,
        'date': date,
      };

  factory HomeworkNote.fromMap(Map<String, dynamic> m) => HomeworkNote(
        id: m['id'],
        targetClass: m['targetClass'] ?? '',
        title: m['title'] ?? '',
        description: m['description'] ?? '',
        linkOrFormula: m['linkOrFormula'] ?? '',
        date: m['date'] ?? '',
      );
}

class LeadEnquiry {
  final int? id;
  final String studentName;
  final String studentClass;
  final String phoneNumber;
  final String status;
  final String notes;
  final String date;

  LeadEnquiry({
    this.id,
    required this.studentName,
    required this.studentClass,
    required this.phoneNumber,
    required this.status,
    required this.notes,
    required this.date,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'studentName': studentName,
        'studentClass': studentClass,
        'phoneNumber': phoneNumber,
        'status': status,
        'notes': notes,
        'date': date,
      };

  factory LeadEnquiry.fromMap(Map<String, dynamic> m) => LeadEnquiry(
        id: m['id'],
        studentName: m['studentName'] ?? '',
        studentClass: m['studentClass'] ?? '',
        phoneNumber: m['phoneNumber'] ?? '',
        status: m['status'] ?? 'New',
        notes: m['notes'] ?? '',
        date: m['date'] ?? '',
      );
}

class ExpenseItem {
  final int? id;
  final String title;
  final String category;
  final double amount;
  final String date;

  ExpenseItem({
    this.id,
    required this.title,
    required this.category,
    required this.amount,
    required this.date,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'title': title,
        'category': category,
        'amount': amount,
        'date': date,
      };

  factory ExpenseItem.fromMap(Map<String, dynamic> m) => ExpenseItem(
        id: m['id'],
        title: m['title'] ?? '',
        category: m['category'] ?? 'Other',
        amount: (m['amount'] as num).toDouble(),
        date: m['date'] ?? '',
      );
}

class BatchSchedule {
  final int? id;
  final String batchName;
  final String timing;
  final String days;
  final String roomOrMode;

  BatchSchedule({
    this.id,
    required this.batchName,
    required this.timing,
    required this.days,
    required this.roomOrMode,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'batchName': batchName,
        'timing': timing,
        'days': days,
        'roomOrMode': roomOrMode,
      };

  factory BatchSchedule.fromMap(Map<String, dynamic> m) => BatchSchedule(
        id: m['id'],
        batchName: m['batchName'] ?? '',
        timing: m['timing'] ?? '',
        days: m['days'] ?? '',
        roomOrMode: m['roomOrMode'] ?? '',
      );
}

class AttendanceRecord {
  final int? id;
  final int studentId;
  final String date;
  final String status;

  AttendanceRecord({this.id, required this.studentId, required this.date, required this.status});

  factory AttendanceRecord.fromMap(Map<String, dynamic> m) => AttendanceRecord(
        id: m['id'],
        studentId: m['studentId'],
        date: m['date'] ?? '',
        status: m['status'] ?? '',
      );
}

// ============================================================================
// 3. OFFLINE SQLITE DATABASE HELPER
// ============================================================================
class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    final dbPath = await getDatabasesPath();
    final path = p.join(dbPath, 'naman_maths_pro_single.db');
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
        schoolName TEXT,
        parentName TEXT NOT NULL,
        whatsappNumber TEXT NOT NULL,
        address TEXT,
        totalFees REAL NOT NULL,
        paidFees REAL NOT NULL,
        feeDueDate TEXT,
        joinDate TEXT NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE attendance (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        studentId INTEGER NOT NULL,
        date TEXT NOT NULL,
        status TEXT NOT NULL,
        UNIQUE(studentId, date)
      )
    ''');
    await db.execute('''
      CREATE TABLE fee_payments (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        studentId INTEGER NOT NULL,
        studentName TEXT NOT NULL,
        amount REAL NOT NULL,
        paymentMode TEXT NOT NULL,
        date TEXT NOT NULL,
        receiptNo TEXT NOT NULL,
        remarks TEXT
      )
    ''');
    await db.execute('''
      CREATE TABLE test_results (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        studentId INTEGER NOT NULL,
        studentName TEXT NOT NULL,
        studentClass TEXT NOT NULL,
        testTitle TEXT NOT NULL,
        topic TEXT NOT NULL,
        marksObtained REAL NOT NULL,
        maxMarks REAL NOT NULL,
        testDate TEXT NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE homework_notes (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        targetClass TEXT NOT NULL,
        title TEXT NOT NULL,
        description TEXT NOT NULL,
        linkOrFormula TEXT,
        date TEXT NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE leads (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        studentName TEXT NOT NULL,
        studentClass TEXT NOT NULL,
        phoneNumber TEXT NOT NULL,
        status TEXT NOT NULL,
        notes TEXT,
        date TEXT NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE expenses (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        category TEXT NOT NULL,
        amount REAL NOT NULL,
        date TEXT NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE batches (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        batchName TEXT NOT NULL,
        timing TEXT NOT NULL,
        days TEXT NOT NULL,
        roomOrMode TEXT NOT NULL
      )
    ''');
  }

  Future<int> insertStudent(Student s) async => (await database).insert('students', s.toMap());
  Future<List<Student>> getAllStudents() async =>
      (await (await database).query('students', orderBy: 'name ASC')).map((e) => Student.fromMap(e)).toList();
  Future<int> updateStudent(Student s) async =>
      (await database).update('students', s.toMap(), where: 'id = ?', whereArgs: [s.id]);
  Future<int> deleteStudent(int id) async {
    final db = await database;
    await db.delete('attendance', where: 'studentId = ?', whereArgs: [id]);
    await db.delete('fee_payments', where: 'studentId = ?', whereArgs: [id]);
    await db.delete('test_results', where: 'studentId = ?', whereArgs: [id]);
    return db.delete('students', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> markAttendance(int studentId, String date, String status) async {
    (await database).insert('attendance', {'studentId': studentId, 'date': date, 'status': status},
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<Map<int, String>> getAttendanceForDate(String date) async {
    final res = await (await database).query('attendance', where: 'date = ?', whereArgs: [date]);
    return {for (var r in res) r['studentId'] as int: r['status'] as String};
  }

  Future<List<AttendanceRecord>> getStudentAttendanceHistory(int studentId) async =>
      (await (await database).query('attendance', where: 'studentId = ?', whereArgs: [studentId], orderBy: 'id DESC'))
          .map((e) => AttendanceRecord.fromMap(e))
          .toList();

  Future<void> recordFeePayment(FeePayment payment, Student student) async {
    final db = await database;
    await db.insert('fee_payments', payment.toMap());
    await updateStudent(Student(
      id: student.id,
      rollNo: student.rollNo,
      name: student.name,
      studentClass: student.studentClass,
      batchTime: student.batchTime,
      schoolName: student.schoolName,
      parentName: student.parentName,
      whatsappNumber: student.whatsappNumber,
      address: student.address,
      totalFees: student.totalFees,
      paidFees: student.paidFees + payment.amount,
      feeDueDate: student.feeDueDate,
      joinDate: student.joinDate,
    ));
  }

  Future<List<FeePayment>> getAllFeePayments() async =>
      (await (await database).query('fee_payments', orderBy: 'id DESC')).map((e) => FeePayment.fromMap(e)).toList();

  Future<List<FeePayment>> getStudentFeePayments(int studentId) async =>
      (await (await database).query('fee_payments', where: 'studentId = ?', whereArgs: [studentId], orderBy: 'id DESC'))
          .map((e) => FeePayment.fromMap(e))
          .toList();

  Future<int> insertTestResult(TestResult r) async => (await database).insert('test_results', r.toMap());
  Future<List<TestResult>> getAllTestResults() async =>
      (await (await database).query('test_results', orderBy: 'id DESC')).map((e) => TestResult.fromMap(e)).toList();
  Future<List<TestResult>> getStudentTestResults(int studentId) async =>
      (await (await database).query('test_results', where: 'studentId = ?', whereArgs: [studentId], orderBy: 'id DESC'))
          .map((e) => TestResult.fromMap(e))
          .toList();

  Future<int> insertHomework(HomeworkNote h) async => (await database).insert('homework_notes', h.toMap());
  Future<List<HomeworkNote>> getAllHomework() async =>
      (await (await database).query('homework_notes', orderBy: 'id DESC')).map((e) => HomeworkNote.fromMap(e)).toList();
  Future<int> deleteHomework(int id) async => (await database).delete('homework_notes', where: 'id = ?', whereArgs: [id]);

  Future<int> insertLead(LeadEnquiry l) async => (await database).insert('leads', l.toMap());
  Future<List<LeadEnquiry>> getAllLeads() async =>
      (await (await database).query('leads', orderBy: 'id DESC')).map((e) => LeadEnquiry.fromMap(e)).toList();

  Future<int> insertExpense(ExpenseItem e) async => (await database).insert('expenses', e.toMap());
  Future<List<ExpenseItem>> getAllExpenses() async =>
      (await (await database).query('expenses', orderBy: 'id DESC')).map((e) => ExpenseItem.fromMap(e)).toList();
  Future<int> deleteExpense(int id) async => (await database).delete('expenses', where: 'id = ?', whereArgs: [id]);

  Future<int> insertBatch(BatchSchedule b) async => (await database).insert('batches', b.toMap());
  Future<List<BatchSchedule>> getAllBatches() async =>
      (await (await database).query('batches', orderBy: 'id ASC')).map((e) => BatchSchedule.fromMap(e)).toList();
  Future<int> deleteBatch(int id) async => (await database).delete('batches', where: 'id = ?', whereArgs: [id]);
}

// ============================================================================
// 4. WHATSAPP & CALL SERVICE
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
            "Aapka ward *${student.name}* (Class: ${student.studentClass}, Roll: ${student.rollNo}) aaj दिनांक *$date* ko *$instituteName* mein *ABSENT* hai.\n\n"
            "Kripya dhyan dein.\n- *$instituteName* ($ownerPhone)",
      );

  static Future<bool> sendPresentAlert({required Student student, required String date}) => sendMessage(
        phoneNumber: student.whatsappNumber,
        message: "Namaste *${student.parentName}* ji,\n\n"
            "Aapka ward *${student.name}* (Class: ${student.studentClass}) aaj दिनांक *$date* ko *$instituteName* mein *PRESENT* hai.\n\n"
            "- *$instituteName* ($ownerPhone)",
      );

  static Future<bool> sendFeeReceipt({required Student student, required FeePayment payment}) => sendMessage(
        phoneNumber: student.whatsappNumber,
        message: "🧾 *DIGITAL FEE RECEIPT*\n*$instituteName* ($ownerPhone)\n"
            "------------------------\n"
            "Receipt No: *${payment.receiptNo}*\nDate: ${payment.date}\n"
            "Student: *${student.name}* (${student.studentClass})\n"
            "Paid Amount: *₹${payment.amount.toStringAsFixed(0)}* (${payment.paymentMode})\n"
            "Total Fees: ₹${student.totalFees.toStringAsFixed(0)} | Balance Due: *₹${student.pendingFees.toStringAsFixed(0)}*\n"
            "------------------------\nDhanyawad! - *$instituteName*",
      );

  static Future<bool> sendFeeReminder({required Student student}) {
    final dueInfo = student.feeDueDate.isNotEmpty ? " (Due Date: ${student.feeDueDate})" : "";
    return sendMessage(
      phoneNumber: student.whatsappNumber,
      message: "Namaste *${student.parentName}* ji,\n\n"
          "*$instituteName* ki taraf se reminder: *${student.name}* (${student.studentClass}) ki *₹${student.pendingFees.toStringAsFixed(0)}* fees pending hai$dueInfo.\n\n"
          "Kripya samay par fees jama kar dein.\n- *$instituteName* ($ownerPhone)",
    );
  }

  static Future<bool> sendTestScoreCard({required Student student, required TestResult result}) => sendMessage(
        phoneNumber: student.whatsappNumber,
        message: "📊 *MATHS TEST REPORT CARD*\n*$instituteName*\n"
            "------------------------\n"
            "Student: *${student.name}* (${student.studentClass})\n"
            "Test: *${result.testTitle}* (${result.topic})\nDate: ${result.testDate}\n"
            "Marks: *${result.marksObtained.toStringAsFixed(1)} / ${result.maxMarks.toStringAsFixed(0)}*\n"
            "Percentage: *${result.percentage.toStringAsFixed(1)}%*\n"
            "------------------------\n- *$instituteName* ($ownerPhone)",
      );

  static Future<bool> sendHomeworkToStudent({required Student student, required HomeworkNote hw}) {
    final extra = hw.linkOrFormula.isNotEmpty ? "\nFormula/Link: ${hw.linkOrFormula}" : "";
    return sendMessage(
      phoneNumber: student.whatsappNumber,
      message: "📚 *MATHS HOMEWORK & NOTES*\n*$instituteName* (${hw.date})\n"
          "Class: *${hw.targetClass}*\nTopic: *${hw.title}*\n\n"
          "${hw.description}$extra\n\n- *$instituteName* ($ownerPhone)",
    );
  }

  static Future<bool> sendAdmissionWelcome({required Student student}) => sendMessage(
        phoneNumber: student.whatsappNumber,
        message: "🎉 *WELCOME TO $instituteName* 🎉\n\n"
            "Namaste *${student.parentName}* ji,\n*${student.name}* ka admission confirm ho gaya hai!\n\n"
            "• Roll No: *${student.rollNo}*\n• Class: *${student.studentClass}*\n• Batch: *${student.batchTime}*\n"
            "• Total Fees: ₹${student.totalFees.toStringAsFixed(0)} | Paid: ₹${student.paidFees.toStringAsFixed(0)} | Due: ₹${student.pendingFees.toStringAsFixed(0)}\n\n"
            "Contact: *$ownerPhone*",
      );
}

// ============================================================================
// 5. HOME DASHBOARD SCREEN
// ============================================================================
class DashboardScreen extends StatefulWidget {
  final Function(int) onSwitchTab;
  const DashboardScreen({super.key, required this.onSwitchTab});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  List<Student> _students = [];
  Map<int, String> _todayAtt = {};
  List<ExpenseItem> _expenses = [];
  List<LeadEnquiry> _leads = [];
  final String _today = DateFormat('dd-MM-yyyy').format(DateTime.now());

  @override
  void initState() {
    super.initState();
    _loadDashboard();
  }

  Future<void> _loadDashboard() async {
    final s = await DatabaseHelper.instance.getAllStudents();
    final a = await DatabaseHelper.instance.getAttendanceForDate(_today);
    final e = await DatabaseHelper.instance.getAllExpenses();
    final l = await DatabaseHelper.instance.getAllLeads();
    if (mounted) {
      setState(() {
        _students = s;
        _todayAtt = a;
        _expenses = e;
        _leads = l;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    double totalFees = _students.fold(0, (sum, s) => sum + s.totalFees);
    double collectedFees = _students.fold(0, (sum, s) => sum + s.paidFees);
    double pendingFees = _students.fold(0, (sum, s) => sum + s.pendingFees);
    double totalExpense = _expenses.fold(0, (sum, e) => sum + e.amount);
    int presentToday = _todayAtt.values.where((v) => v == 'Present').length;
    int absentToday = _todayAtt.values.where((v) => v == 'Absent').length;
    int activeLeads = _leads.where((l) => l.status != 'Admitted' && l.status != 'Closed').length;

    return RefreshIndicator(
      onRefresh: _loadDashboard,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: const LinearGradient(colors: [Color(0xFF0D254C), Color(0xFF1D4E9E)]),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  const CircleAvatar(
                    radius: 28,
                    backgroundColor: Colors.amber,
                    child: Text('∑π',
                        style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF0D254C))),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Naman Maths Classes',
                            style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                        const Text('Owner: +91 78987 84312', style: TextStyle(color: Colors.amber, fontSize: 13)),
                        Text('Today: $_today', style: const TextStyle(color: Colors.white70, fontSize: 12)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: 1.55,
              children: [
                _kpiCard('Total Students', '${_students.length}', Icons.groups, Colors.indigo, () => widget.onSwitchTab(1)),
                _kpiCard('Today Attendance', 'P: $presentToday | A: $absentToday', Icons.fact_check, Colors.teal,
                    () => widget.onSwitchTab(2)),
                _kpiCard('Fees Collected', '₹${collectedFees.toStringAsFixed(0)}', Icons.account_balance_wallet,
                    Colors.green, () => widget.onSwitchTab(3)),
                _kpiCard('Pending Dues', '₹${pendingFees.toStringAsFixed(0)}', Icons.pending_actions,
                    Colors.red.shade700, () => widget.onSwitchTab(3)),
                _kpiCard('Active Enquiries', '$activeLeads Leads', Icons.person_search, Colors.deepPurple,
                    () => widget.onSwitchTab(5)),
                _kpiCard('Net Profit', '₹${(collectedFees - totalExpense).toStringAsFixed(0)}', Icons.trending_up,
                    Colors.blue.shade800, () => widget.onSwitchTab(5)),
              ],
            ),
            const SizedBox(height: 18),
            const Text('Quick Actions', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            GridView.count(
              crossAxisCount: 3,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
              childAspectRatio: 1.05,
              children: [
                _quickActionBtn('Add Student', Icons.person_add, const Color(0xFF0D254C), () async {
                  final res =
                      await Navigator.push(context, MaterialPageRoute(builder: (_) => const AddEditStudentScreen()));
                  if (res == true) _loadDashboard();
                }),
                _quickActionBtn('Attendance', Icons.how_to_reg, Colors.green.shade700, () => widget.onSwitchTab(2)),
                _quickActionBtn('Collect Fee', Icons.currency_rupee, Colors.orange.shade800, () => widget.onSwitchTab(3)),
                _quickActionBtn('Test Marks', Icons.quiz, Colors.purple.shade700, () => widget.onSwitchTab(4)),
                _quickActionBtn('Homework', Icons.menu_book, Colors.blue.shade700, () => widget.onSwitchTab(4)),
                _quickActionBtn('Notice Blast', Icons.campaign, Colors.teal.shade700, () => widget.onSwitchTab(5)),
              ],
            ),
            const SizedBox(height: 16),
            if (pendingFees > 0)
              Card(
                color: Colors.red.shade50,
                child: ListTile(
                  leading: const Icon(Icons.warning_amber_rounded, color: Colors.red, size: 32),
                  title: Text('₹${pendingFees.toStringAsFixed(0)} Fees Pending Hai'),
                  subtitle: Text('Total Expected: ₹${totalFees.toStringAsFixed(0)}'),
                  trailing: ElevatedButton(
                    onPressed: () => widget.onSwitchTab(3),
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white),
                    child: const Text('Collect'),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _kpiCard(String title, String value, IconData icon, Color color, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Card(
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Icon(icon, color: color, size: 24),
                  const Icon(Icons.arrow_forward_ios, size: 12, color: Colors.grey),
                ],
              ),
              Text(value, style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: color)),
              Text(title, style: const TextStyle(fontSize: 12, color: Colors.black54)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _quickActionBtn(String label, IconData icon, Color color, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Card(
        elevation: 1.5,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircleAvatar(backgroundColor: color.withOpacity(0.12), child: Icon(icon, color: color)),
            const SizedBox(height: 6),
            Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600), textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}

// ============================================================================
// 6. STUDENTS SCREEN & ADD/EDIT + DETAIL ID CARD
// ============================================================================
class StudentsScreen extends StatefulWidget {
  const StudentsScreen({super.key});

  @override
  State<StudentsScreen> createState() => _StudentsScreenState();
}

class _StudentsScreenState extends State<StudentsScreen> {
  List<Student> _students = [];
  String _search = '';
  String _selectedClassFilter = 'All';

  final List<String> _filters = [
    'All',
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
    _loadStudents();
  }

  Future<void> _loadStudents() async {
    final list = await DatabaseHelper.instance.getAllStudents();
    if (mounted) setState(() => _students = list);
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _students.where((s) {
      final matchesSearch = s.name.toLowerCase().contains(_search.toLowerCase()) ||
          s.rollNo.toLowerCase().contains(_search.toLowerCase()) ||
          s.whatsappNumber.contains(_search);
      final matchesClass = _selectedClassFilter == 'All' || s.studentClass == _selectedClassFilter;
      return matchesSearch && matchesClass;
    }).toList();

    return Scaffold(
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 6),
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Naam, Roll No ya Mobile search karein...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                contentPadding: const EdgeInsets.symmetric(vertical: 0),
              ),
              onChanged: (v) => setState(() => _search = v),
            ),
          ),
          SizedBox(
            height: 42,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 10),
              itemCount: _filters.length,
              itemBuilder: (ctx, i) {
                final f = _filters[i];
                final isSelected = _selectedClassFilter == f;
                return Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: ChoiceChip(
                    label: Text(f, style: TextStyle(fontSize: 12, color: isSelected ? Colors.white : Colors.black87)),
                    selected: isSelected,
                    selectedColor: const Color(0xFF0D254C),
                    onSelected: (_) => setState(() => _selectedClassFilter = f),
                  ),
                );
              },
            ),
          ),
          Expanded(
            child: filtered.isEmpty
                ? const Center(child: Text('Koi student nahi mila. Niche "+" dabakar add karein.'))
                : ListView.builder(
                    itemCount: filtered.length,
                    itemBuilder: (ctx, i) {
                      final s = filtered[i];
                      return Card(
                        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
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
                          title: Text('${s.name} (${s.rollNo})', style: const TextStyle(fontWeight: FontWeight.bold)),
                          subtitle:
                              Text('${s.studentClass} • ${s.batchTime}\nDue: ₹${s.pendingFees.toStringAsFixed(0)}'),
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
                                  message: "Namaste *${s.parentName}* ji,\nNaman Maths Classes (+91 78987 84312): ",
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
        label: const Text('New Admission'),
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
  late TextEditingController _rollController;
  late TextEditingController _nameController;
  late TextEditingController _batchController;
  late TextEditingController _schoolController;
  late TextEditingController _parentController;
  late TextEditingController _phoneController;
  late TextEditingController _addressController;
  late TextEditingController _totalFeeController;
  late TextEditingController _paidFeeController;
  late TextEditingController _dueDateController;
  String _selectedClass = 'Class 10th';
  bool _sendWelcomeWhatsApp = true;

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
    final autoRoll = 'NMC-${DateTime.now().millisecondsSinceEpoch.toString().substring(9)}';
    _rollController = TextEditingController(text: widget.student?.rollNo ?? autoRoll);
    _nameController = TextEditingController(text: widget.student?.name ?? '');
    _batchController = TextEditingController(text: widget.student?.batchTime ?? '4:00 PM - 5:00 PM');
    _schoolController = TextEditingController(text: widget.student?.schoolName ?? '');
    _parentController = TextEditingController(text: widget.student?.parentName ?? '');
    _phoneController = TextEditingController(text: widget.student?.whatsappNumber ?? '');
    _addressController = TextEditingController(text: widget.student?.address ?? '');
    _totalFeeController = TextEditingController(
        text: widget.student != null ? widget.student!.totalFees.toStringAsFixed(0) : '5000');
    _paidFeeController =
        TextEditingController(text: widget.student != null ? widget.student!.paidFees.toStringAsFixed(0) : '0');
    _dueDateController = TextEditingController(text: widget.student?.feeDueDate ?? '');
    if (widget.student != null && _classes.contains(widget.student!.studentClass)) {
      _selectedClass = widget.student!.studentClass;
    }
  }

  Future<void> _saveStudent() async {
    if (!_formKey.currentState!.validate()) return;
    final student = Student(
      id: widget.student?.id,
      rollNo: _rollController.text.trim(),
      name: _nameController.text.trim(),
      studentClass: _selectedClass,
      batchTime: _batchController.text.trim(),
      schoolName: _schoolController.text.trim(),
      parentName: _parentController.text.trim(),
      whatsappNumber: _phoneController.text.trim(),
      address: _addressController.text.trim(),
      totalFees: double.tryParse(_totalFeeController.text.trim()) ?? 0.0,
      paidFees: double.tryParse(_paidFeeController.text.trim()) ?? 0.0,
      feeDueDate: _dueDateController.text.trim(),
      joinDate: widget.student?.joinDate ?? DateFormat('dd-MM-yyyy').format(DateTime.now()),
    );

    if (widget.student == null) {
      await DatabaseHelper.instance.insertStudent(student);
      if (_sendWelcomeWhatsApp) {
        await WhatsAppService.sendAdmissionWelcome(student: student);
      }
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
        title: Text(isEdit ? 'Edit Student Profile' : 'New Student Admission'),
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
              Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: TextFormField(
                      controller: _rollController,
                      decoration: const InputDecoration(
                          labelText: 'Roll / ID No.', prefixIcon: Icon(Icons.badge), border: OutlineInputBorder()),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 3,
                    child: DropdownButtonFormField<String>(
                      value: _selectedClass,
                      decoration: const InputDecoration(labelText: 'Class *', border: OutlineInputBorder()),
                      items: _classes.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                      onChanged: (val) => setState(() => _selectedClass = val!),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                    labelText: 'Student Full Name *', prefixIcon: Icon(Icons.person), border: OutlineInputBorder()),
                validator: (v) => v == null || v.trim().isEmpty ? 'Student name zaroori hai' : null,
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
                controller: _schoolController,
                decoration: const InputDecoration(
                    labelText: 'School / College Name',
                    prefixIcon: Icon(Icons.account_balance),
                    border: OutlineInputBorder()),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _parentController,
                decoration: const InputDecoration(
                    labelText: 'Father / Parent Name *',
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
              TextFormField(
                controller: _addressController,
                decoration: const InputDecoration(
                    labelText: 'Address / Area', prefixIcon: Icon(Icons.location_on), border: OutlineInputBorder()),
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
              TextFormField(
                controller: _dueDateController,
                decoration: const InputDecoration(
                    labelText: 'Next Fee Due Date (e.g. 10-12-2026)',
                    prefixIcon: Icon(Icons.event),
                    border: OutlineInputBorder()),
              ),
              if (!isEdit)
                SwitchListTile(
                  title: const Text('Admission par Welcome WhatsApp bhejein'),
                  value: _sendWelcomeWhatsApp,
                  activeColor: Colors.green,
                  onChanged: (v) => setState(() => _sendWelcomeWhatsApp = v),
                ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: _saveStudent,
                icon: const Icon(Icons.save),
                label: Text(isEdit ? 'UPDATE STUDENT PROFILE' : 'SAVE & ADMIT STUDENT',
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
  List<AttendanceRecord> _attendanceHistory = [];
  List<FeePayment> _feeHistory = [];
  List<TestResult> _testHistory = [];

  @override
  void initState() {
    super.initState();
    _student = widget.student;
    _loadAllData();
  }

  Future<void> _loadAllData() async {
    if (_student.id == null) return;
    final allStudents = await DatabaseHelper.instance.getAllStudents();
    final updated = allStudents.firstWhere((e) => e.id == _student.id, orElse: () => _student);
    final att = await DatabaseHelper.instance.getStudentAttendanceHistory(_student.id!);
    final fees = await DatabaseHelper.instance.getStudentFeePayments(_student.id!);
    final tests = await DatabaseHelper.instance.getStudentTestResults(_student.id!);
    setState(() {
      _student = updated;
      _attendanceHistory = att;
      _feeHistory = fees;
      _testHistory = tests;
    });
  }

  void _showDigitalIdCard() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        contentPadding: EdgeInsets.zero,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        content: Container(
          width: 310,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFF0D254C), width: 3),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: const BoxDecoration(
                    color: Color(0xFF0D254C), borderRadius: BorderRadius.vertical(top: Radius.circular(12))),
                child: const Column(
                  children: [
                    Text('NAMAN MATHS CLASSES',
                        style: TextStyle(color: Colors.amber, fontWeight: FontWeight.bold, fontSize: 16)),
                    Text('STUDENT IDENTITY CARD',
                        style: TextStyle(color: Colors.white70, fontSize: 11, letterSpacing: 1.2)),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    CircleAvatar(
                      radius: 34,
                      backgroundColor: const Color(0xFF0D254C),
                      child: Text(_student.name.isNotEmpty ? _student.name[0].toUpperCase() : 'S',
                          style: const TextStyle(fontSize: 30, color: Colors.amber, fontWeight: FontWeight.bold)),
                    ),
                    const SizedBox(height: 10),
                    Text(_student.name.toUpperCase(), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    Text('Roll No: ${_student.rollNo}',
                        style: const TextStyle(color: Colors.blueGrey, fontWeight: FontWeight.bold)),
                    const Divider(height: 20),
                    _idRow('Class', _student.studentClass),
                    _idRow('Batch', _student.batchTime),
                    _idRow('Parent', _student.parentName),
                    _idRow('Mobile', _student.whatsappNumber),
                    if (_student.schoolName.isNotEmpty) _idRow('School', _student.schoolName),
                    _idRow('Valid From', _student.joinDate),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(8),
                      color: Colors.grey.shade100,
                      child: const Text('Director: Naman Maths Classes | +91 78987 84312',
                          style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold), textAlign: TextAlign.center),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Close')),
          ElevatedButton.icon(
            onPressed: () {
              Navigator.pop(ctx);
              WhatsAppService.sendAdmissionWelcome(student: _student);
            },
            icon: const Icon(Icons.share),
            label: const Text('Share ID'),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.green, foregroundColor: Colors.white),
          ),
        ],
      ),
    );
  }

  Widget _idRow(String label, String val) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('$label:', style: const TextStyle(color: Colors.grey, fontSize: 13)),
            Flexible(child: Text(val, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13))),
          ],
        ),
      );

  void _showCollectFeeDialog() {
    final amountCtrl =
        TextEditingController(text: _student.pendingFees > 0 ? _student.pendingFees.toStringAsFixed(0) : '');
    final remarksCtrl = TextEditingController();
    String mode = 'UPI';
    bool sendReceipt = true;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Collect Fees & Receipt'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Pending Balance: ₹${_student.pendingFees.toStringAsFixed(0)}',
                    style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                TextField(
                    controller: amountCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Amount Received (₹) *', border: OutlineInputBorder())),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  value: mode,
                  decoration: const InputDecoration(labelText: 'Payment Mode', border: OutlineInputBorder()),
                  items: ['UPI', 'Cash', 'Bank Transfer']
                      .map((m) => DropdownMenuItem(value: m, child: Text(m)))
                      .toList(),
                  onChanged: (v) => setDialogState(() => mode = v!),
                ),
                const SizedBox(height: 10),
                TextField(
                    controller: remarksCtrl,
                    decoration: const InputDecoration(labelText: 'Remarks', border: OutlineInputBorder())),
                SwitchListTile(
                  title: const Text('WhatsApp par Receipt bhejein', style: TextStyle(fontSize: 13)),
                  value: sendReceipt,
                  onChanged: (v) => setDialogState(() => sendReceipt = v),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () async {
                final amt = double.tryParse(amountCtrl.text.trim()) ?? 0;
                if (amt <= 0 || _student.id == null) return;
                final receiptNo = 'REC-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}';
                final payment = FeePayment(
                  studentId: _student.id!,
                  studentName: _student.name,
                  amount: amt,
                  paymentMode: mode,
                  date: DateFormat('dd-MM-yyyy').format(DateTime.now()),
                  receiptNo: receiptNo,
                  remarks: remarksCtrl.text.trim(),
                );
                await DatabaseHelper.instance.recordFeePayment(payment, _student);
                Navigator.pop(ctx);
                await _loadAllData();
                if (sendReceipt) await WhatsAppService.sendFeeReceipt(student: _student, payment: payment);
              },
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0D254C), foregroundColor: Colors.white),
              child: const Text('Save & Receipt'),
            ),
          ],
        ),
      ),
    );
  }

  void _showCustomWhatsAppDialog() {
    final msgCtrl =
        TextEditingController(text: "Namaste *${_student.parentName}* ji,\nNaman Maths Classes se update: ");
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('WhatsApp to ${_student.parentName}'),
        content: TextField(controller: msgCtrl, maxLines: 4, decoration: const InputDecoration(border: OutlineInputBorder())),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton.icon(
            onPressed: () {
              Navigator.pop(ctx);
              WhatsAppService.sendMessage(phoneNumber: _student.whatsappNumber, message: msgCtrl.text);
            },
            icon: const Icon(Icons.send),
            label: const Text('Send'),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.green, foregroundColor: Colors.white),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final presentCount = _attendanceHistory.where((e) => e.status == 'Present').length;
    final absentCount = _attendanceHistory.where((e) => e.status == 'Absent').length;
    final totalDays = presentCount + absentCount;
    final attPercent = totalDays > 0 ? (presentCount / totalDays) * 100 : 0.0;

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: Text(_student.name),
          backgroundColor: const Color(0xFF0D254C),
          foregroundColor: Colors.white,
          actions: [
            IconButton(icon: const Icon(Icons.badge), tooltip: 'ID Card', onPressed: _showDigitalIdCard),
            IconButton(
              icon: const Icon(Icons.edit),
              onPressed: () async {
                final updated = await Navigator.push(
                    context, MaterialPageRoute(builder: (_) => AddEditStudentScreen(student: _student)));
                if (updated == true) _loadAllData();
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
          bottom: const TabBar(
            labelColor: Colors.amber,
            unselectedLabelColor: Colors.white70,
            indicatorColor: Colors.amber,
            tabs: [Tab(text: 'Overview & Fees'), Tab(text: 'Attendance'), Tab(text: 'Maths Tests')],
          ),
        ),
        body: TabBarView(
          children: [
            SingleChildScrollView(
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
                              Text('${_student.studentClass} • Roll: ${_student.rollNo}',
                                  style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF0D254C))),
                              IconButton(
                                icon: const Icon(Icons.call, color: Colors.blue),
                                onPressed: () => WhatsAppService.makePhoneCall(_student.whatsappNumber),
                              ),
                            ],
                          ),
                          Text('Batch: ${_student.batchTime}'),
                          Text('Parent: ${_student.parentName} (${_student.whatsappNumber})'),
                          if (_student.schoolName.isNotEmpty) Text('School: ${_student.schoolName}'),
                          if (_student.address.isNotEmpty) Text('Address: ${_student.address}'),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      ElevatedButton.icon(
                        onPressed: _showCollectFeeDialog,
                        icon: const Icon(Icons.add_card),
                        label: const Text('Collect Fee'),
                        style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF0D254C), foregroundColor: Colors.white),
                      ),
                      ElevatedButton.icon(
                        onPressed: _showCustomWhatsAppDialog,
                        icon: const Icon(Icons.chat),
                        label: const Text('WhatsApp'),
                        style: ElevatedButton.styleFrom(backgroundColor: Colors.green, foregroundColor: Colors.white),
                      ),
                      if (_student.pendingFees > 0)
                        ElevatedButton.icon(
                          onPressed: () => WhatsAppService.sendFeeReminder(student: _student),
                          icon: const Icon(Icons.notifications_active),
                          label: const Text('Fee Reminder'),
                          style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.orange.shade800, foregroundColor: Colors.white),
                        ),
                      OutlinedButton.icon(
                          onPressed: _showDigitalIdCard, icon: const Icon(Icons.badge), label: const Text('ID Card')),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Card(
                    color: Colors.blueGrey.shade50,
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _statCol('Total Fees', '₹${_student.totalFees.toStringAsFixed(0)}', Colors.black87),
                          _statCol('Paid', '₹${_student.paidFees.toStringAsFixed(0)}', Colors.green),
                          _statCol('Pending', '₹${_student.pendingFees.toStringAsFixed(0)}', Colors.red),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  const Text('Fee Receipts History', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  const SizedBox(height: 6),
                  if (_feeHistory.isEmpty)
                    const Text('Koi fee payment record nahi hai.', style: TextStyle(color: Colors.grey))
                  else
                    ..._feeHistory.map((p) => Card(
                          child: ListTile(
                            leading: const Icon(Icons.receipt_long, color: Colors.green),
                            title: Text('₹${p.amount.toStringAsFixed(0)} (${p.paymentMode})'),
                            subtitle: Text('${p.receiptNo} • ${p.date}'),
                            trailing: IconButton(
                              icon: const Icon(Icons.share, color: Colors.green),
                              onPressed: () => WhatsAppService.sendFeeReceipt(student: _student, payment: p),
                            ),
                          ),
                        )),
                ],
              ),
            ),
            SingleChildScrollView(
              padding: const EdgeInsets.all(14),
              child: Column(
                children: [
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _statCol('Present', '$presentCount', Colors.green),
                          _statCol('Absent', '$absentCount', Colors.red),
                          _statCol('Attendance %', '${attPercent.toStringAsFixed(1)}%', const Color(0xFF0D254C)),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  if (_attendanceHistory.isEmpty)
                    const Padding(padding: EdgeInsets.all(20), child: Text('Abhi koi attendance record nahi hai.'))
                  else
                    ..._attendanceHistory.map((rec) => ListTile(
                          leading: Icon(rec.status == 'Present' ? Icons.check_circle : Icons.cancel,
                              color: rec.status == 'Present' ? Colors.green : Colors.red),
                          title: Text('Date: ${rec.date}'),
                          trailing: Text(rec.status.toUpperCase(),
                              style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: rec.status == 'Present' ? Colors.green : Colors.red)),
                        )),
                ],
              ),
            ),
            SingleChildScrollView(
              padding: const EdgeInsets.all(14),
              child: _testHistory.isEmpty
                  ? const Center(
                      child: Padding(
                        padding: EdgeInsets.all(24),
                        child: Text('Is student ke abhi tak koi test marks add nahi hue hain.', textAlign: TextAlign.center),
                      ),
                    )
                  : Column(
                      children: _testHistory
                          .map((t) => Card(
                                child: ListTile(
                                  leading: CircleAvatar(
                                    backgroundColor: const Color(0xFF0D254C),
                                    child: Text('${t.percentage.toStringAsFixed(0)}%',
                                        style: const TextStyle(color: Colors.amber, fontSize: 12)),
                                  ),
                                  title: Text('${t.testTitle} (${t.topic})'),
                                  subtitle: Text('Marks: ${t.marksObtained}/${t.maxMarks} • Date: ${t.testDate}'),
                                  trailing: IconButton(
                                    icon: const Icon(Icons.chat, color: Colors.green),
                                    onPressed: () => WhatsAppService.sendTestScoreCard(student: _student, result: t),
                                  ),
                                ),
                              ))
                          .toList(),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _statCol(String label, String val, Color color) => Column(
        children: [
          Text(val, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: color)),
          Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
        ],
      );
}

// ============================================================================
// 7. ATTENDANCE SCREEN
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
  String _classFilter = 'All';
  bool _autoWhatsAppOnAbsent = true;

  String get _dateStr => DateFormat('dd-MM-yyyy').format(_selectedDate);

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
    await DatabaseHelper.instance.markAttendance(student.id!, _dateStr, status);
    await _loadData();
    if (status == 'Absent' && _autoWhatsAppOnAbsent) {
      await WhatsAppService.sendAbsentAlert(student: student, date: _dateStr);
    }
  }

  Future<void> _markAllPresent(List<Student> targetList) async {
    for (var s in targetList) {
      if (s.id != null) await DatabaseHelper.instance.markAttendance(s.id!, _dateStr, 'Present');
    }
    _loadData();
  }

  @override
  Widget build(BuildContext context) {
    final list = _classFilter == 'All' ? _students : _students.where((s) => s.studentClass == _classFilter).toList();
    int pCount = list.where((s) => _attendanceMap[s.id] == 'Present').length;
    int aCount = list.where((s) => _attendanceMap[s.id] == 'Absent').length;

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
                        const Icon(Icons.calendar_month, color: Colors.amber, size: 20),
                        const SizedBox(width: 6),
                        Text('Date: $_dateStr',
                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ),
                  Text('P: $pCount  |  A: $aCount',
                      style: const TextStyle(color: Colors.amberAccent, fontWeight: FontWeight.bold)),
                ],
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Absent par auto WhatsApp:', style: TextStyle(color: Colors.white70, fontSize: 13)),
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
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          child: Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<String>(
                  value: _classFilter,
                  decoration: const InputDecoration(
                      labelText: 'Filter by Class',
                      border: OutlineInputBorder(),
                      contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 8)),
                  items: ['All', 'Class 8th', 'Class 9th', 'Class 10th', 'Class 11th', 'Class 12th', 'Competitive Maths']
                      .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                      .toList(),
                  onChanged: (v) => setState(() => _classFilter = v!),
                ),
              ),
              const SizedBox(width: 8),
              ElevatedButton(
                onPressed: list.isEmpty ? null : () => _markAllPresent(list),
                style: ElevatedButton.styleFrom(backgroundColor: Colors.green, foregroundColor: Colors.white),
                child: const Text('All Present'),
              ),
            ],
          ),
        ),
        Expanded(
          child: list.isEmpty
              ? const Center(child: Text('Is class mein koi student nahi hai.'))
              : ListView.builder(
                  itemCount: list.length,
                  itemBuilder: (ctx, i) {
                    final s = list[i];
                    final status = _attendanceMap[s.id];
                    return Card(
                      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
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
// 8. FEES SCREEN
// ============================================================================
class FeesScreen extends StatefulWidget {
  const FeesScreen({super.key});

  @override
  State<FeesScreen> createState() => _FeesScreenState();
}

class _FeesScreenState extends State<FeesScreen> {
  List<Student> _students = [];
  List<FeePayment> _payments = [];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final s = await DatabaseHelper.instance.getAllStudents();
    final p = await DatabaseHelper.instance.getAllFeePayments();
    if (mounted) {
      setState(() {
        _students = s;
        _payments = p;
      });
    }
  }

  void _openCollectDialog(Student student) {
    final amtCtrl =
        TextEditingController(text: student.pendingFees > 0 ? student.pendingFees.toStringAsFixed(0) : '');
    final remCtrl = TextEditingController();
    String mode = 'UPI';
    bool sendWa = true;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDState) => AlertDialog(
          title: Text('Fee Collection: ${student.name}'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Pending: ₹${student.pendingFees.toStringAsFixed(0)}',
                  style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),
              TextField(
                  controller: amtCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Amount (₹)', border: OutlineInputBorder())),
              const SizedBox(height: 10),
              DropdownButtonFormField<String>(
                value: mode,
                decoration: const InputDecoration(labelText: 'Mode', border: OutlineInputBorder()),
                items: ['UPI', 'Cash', 'Bank Transfer']
                    .map((m) => DropdownMenuItem(value: m, child: Text(m)))
                    .toList(),
                onChanged: (v) => setDState(() => mode = v!),
              ),
              const SizedBox(height: 10),
              TextField(
                  controller: remCtrl,
                  decoration: const InputDecoration(labelText: 'Remarks', border: OutlineInputBorder())),
              SwitchListTile(
                title: const Text('Send WhatsApp Receipt', style: TextStyle(fontSize: 13)),
                value: sendWa,
                onChanged: (v) => setDState(() => sendWa = v),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () async {
                final amt = double.tryParse(amtCtrl.text.trim()) ?? 0;
                if (amt <= 0 || student.id == null) return;
                final pay = FeePayment(
                  studentId: student.id!,
                  studentName: student.name,
                  amount: amt,
                  paymentMode: mode,
                  date: DateFormat('dd-MM-yyyy').format(DateTime.now()),
                  receiptNo: 'REC-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}',
                  remarks: remCtrl.text.trim(),
                );
                await DatabaseHelper.instance.recordFeePayment(pay, student);
                Navigator.pop(ctx);
                await _loadData();
                if (sendWa) {
                  final updatedStudent = _students.firstWhere((e) => e.id == student.id, orElse: () => student);
                  await WhatsAppService.sendFeeReceipt(student: updatedStudent, payment: pay);
                }
              },
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0D254C), foregroundColor: Colors.white),
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final dueStudents = _students.where((s) => s.pendingFees > 0).toList();
    double totalCollected = _students.fold(0, (sum, s) => sum + s.paidFees);
    double totalDue = _students.fold(0, (sum, s) => sum + s.pendingFees);

    return DefaultTabController(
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
                    const Text('Total Collected', style: TextStyle(color: Colors.white70, fontSize: 12)),
                  ],
                ),
                Column(
                  children: [
                    Text('₹${totalDue.toStringAsFixed(0)}',
                        style: const TextStyle(color: Colors.amber, fontSize: 18, fontWeight: FontWeight.bold)),
                    const Text('Pending Dues', style: TextStyle(color: Colors.white70, fontSize: 12)),
                  ],
                ),
              ],
            ),
          ),
          const TabBar(
            labelColor: Color(0xFF0D254C),
            tabs: [Tab(text: 'Pending Dues'), Tab(text: 'All Receipts')],
          ),
          Expanded(
            child: TabBarView(
              children: [
                dueStudents.isEmpty
                    ? const Center(child: Text('Sabhi students ki fees clear hai! 🎉'))
                    : ListView.builder(
                        itemCount: dueStudents.length,
                        itemBuilder: (ctx, i) {
                          final s = dueStudents[i];
                          return Card(
                            margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                            child: ListTile(
                              title: Text(s.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                              subtitle: Text('${s.studentClass} • Due: ₹${s.pendingFees.toStringAsFixed(0)}'),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    icon: const Icon(Icons.chat, color: Colors.orange),
                                    onPressed: () => WhatsAppService.sendFeeReminder(student: s),
                                  ),
                                  ElevatedButton(
                                    onPressed: () => _openCollectDialog(s),
                                    style: ElevatedButton.styleFrom(
                                        backgroundColor: const Color(0xFF0D254C), foregroundColor: Colors.white),
                                    child: const Text('Pay'),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                _payments.isEmpty
                    ? const Center(child: Text('Abhi koi receipt generate nahi hui hai.'))
                    : ListView.builder(
                        itemCount: _payments.length,
                        itemBuilder: (ctx, i) {
                          final p = _payments[i];
                          return Card(
                            margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                            child: ListTile(
                              leading: const Icon(Icons.receipt, color: Colors.green),
                              title: Text('${p.studentName} - ₹${p.amount.toStringAsFixed(0)}'),
                              subtitle: Text('${p.receiptNo} • ${p.date} (${p.paymentMode})'),
                            ),
                          );
                        },
                      ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================================
// 9. ACADEMICS SCREEN (MATHS TESTS & HOMEWORK/FORMULA BANK)
// ============================================================================
class AcademicsScreen extends StatefulWidget {
  const AcademicsScreen({super.key});

  @override
  State<AcademicsScreen> createState() => _AcademicsScreenState();
}

class _AcademicsScreenState extends State<AcademicsScreen> {
  List<Student> _students = [];
  List<TestResult> _results = [];
  List<HomeworkNote> _homeworks = [];

  @override
  void initState() {
    super.initState();
    _loadAll();
  }

  Future<void> _loadAll() async {
    final s = await DatabaseHelper.instance.getAllStudents();
    final r = await DatabaseHelper.instance.getAllTestResults();
    final h = await DatabaseHelper.instance.getAllHomework();
    if (mounted) {
      setState(() {
        _students = s;
        _results = r;
        _homeworks = h;
      });
    }
  }

  void _showAddTestDialog() {
    if (_students.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Pehle student add karein!')));
      return;
    }
    Student selectedStudent = _students.first;
    final titleCtrl = TextEditingController(text: 'Weekly Maths Test');
    final topicCtrl = TextEditingController(text: 'Trigonometry / Algebra');
    final marksCtrl = TextEditingController();
    final maxCtrl = TextEditingController(text: '50');
    bool sendWa = true;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDState) => AlertDialog(
          title: const Text('Add Maths Test Marks'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<Student>(
                  value: selectedStudent,
                  decoration: const InputDecoration(labelText: 'Select Student', border: OutlineInputBorder()),
                  items: _students
                      .map((s) => DropdownMenuItem(value: s, child: Text('${s.name} (${s.studentClass})')))
                      .toList(),
                  onChanged: (v) => setDState(() => selectedStudent = v!),
                ),
                const SizedBox(height: 10),
                TextField(
                    controller: titleCtrl,
                    decoration: const InputDecoration(labelText: 'Test Name', border: OutlineInputBorder())),
                const SizedBox(height: 10),
                TextField(
                    controller: topicCtrl,
                    decoration: const InputDecoration(labelText: 'Maths Chapter / Topic', border: OutlineInputBorder())),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                          controller: marksCtrl,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(labelText: 'Marks Got', border: OutlineInputBorder())),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                          controller: maxCtrl,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(labelText: 'Out Of', border: OutlineInputBorder())),
                    ),
                  ],
                ),
                SwitchListTile(
                  title: const Text('Parent ko WhatsApp Scorecard bhejein', style: TextStyle(fontSize: 13)),
                  value: sendWa,
                  onChanged: (v) => setDState(() => sendWa = v),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () async {
                final got = double.tryParse(marksCtrl.text.trim()) ?? 0;
                final max = double.tryParse(maxCtrl.text.trim()) ?? 50;
                if (selectedStudent.id == null) return;
                final res = TestResult(
                  studentId: selectedStudent.id!,
                  studentName: selectedStudent.name,
                  studentClass: selectedStudent.studentClass,
                  testTitle: titleCtrl.text.trim(),
                  topic: topicCtrl.text.trim(),
                  marksObtained: got,
                  maxMarks: max,
                  testDate: DateFormat('dd-MM-yyyy').format(DateTime.now()),
                );
                await DatabaseHelper.instance.insertTestResult(res);
                Navigator.pop(ctx);
                await _loadAll();
                if (sendWa) await WhatsAppService.sendTestScoreCard(student: selectedStudent, result: res);
              },
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0D254C), foregroundColor: Colors.white),
              child: const Text('Save Marks'),
            ),
          ],
        ),
      ),
    );
  }

  void _showAddHomeworkDialog() {
    String targetClass = 'Class 10th';
    final titleCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    final formulaCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDState) => AlertDialog(
          title: const Text('Add Homework / Formula Sheet'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<String>(
                  value: targetClass,
                  decoration: const InputDecoration(labelText: 'Class', border: OutlineInputBorder()),
                  items: ['Class 8th', 'Class 9th', 'Class 10th', 'Class 11th', 'Class 12th', 'Competitive Maths']
                      .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                      .toList(),
                  onChanged: (v) => setDState(() => targetClass = v!),
                ),
                const SizedBox(height: 10),
                TextField(
                    controller: titleCtrl,
                    decoration: const InputDecoration(labelText: 'Chapter / Topic Title *', border: OutlineInputBorder())),
                const SizedBox(height: 10),
                TextField(
                    controller: descCtrl,
                    maxLines: 3,
                    decoration:
                        const InputDecoration(labelText: 'Homework Questions / Notes *', border: OutlineInputBorder())),
                const SizedBox(height: 10),
                TextField(
                    controller: formulaCtrl,
                    decoration:
                        const InputDecoration(labelText: 'Key Formula / PDF Link (Optional)', border: OutlineInputBorder())),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () async {
                if (titleCtrl.text.trim().isEmpty) return;
                await DatabaseHelper.instance.insertHomework(HomeworkNote(
                  targetClass: targetClass,
                  title: titleCtrl.text.trim(),
                  description: descCtrl.text.trim(),
                  linkOrFormula: formulaCtrl.text.trim(),
                  date: DateFormat('dd-MM-yyyy').format(DateTime.now()),
                ));
                Navigator.pop(ctx);
                _loadAll();
              },
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0D254C), foregroundColor: Colors.white),
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }

  void _shareHomeworkSheet(HomeworkNote hw) {
    final classStudents = _students.where((s) => s.studentClass == hw.targetClass).toList();
    showModalBottomSheet(
      context: context,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Share "${hw.title}" (${hw.targetClass}) on WhatsApp:',
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 10),
            if (classStudents.isEmpty)
              const Text('Is class mein koi student add nahi hai.')
            else
              Flexible(
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: classStudents.length,
                  itemBuilder: (c, i) {
                    final s = classStudents[i];
                    return ListTile(
                      title: Text(s.name),
                      subtitle: Text(s.whatsappNumber),
                      trailing: ElevatedButton.icon(
                        onPressed: () => WhatsAppService.sendHomeworkToStudent(student: s, hw: hw),
                        icon: const Icon(Icons.send, size: 16),
                        label: const Text('Send'),
                        style: ElevatedButton.styleFrom(backgroundColor: Colors.green, foregroundColor: Colors.white),
                      ),
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Column(
        children: [
          const TabBar(
            labelColor: Color(0xFF0D254C),
            tabs: [Tab(text: 'Maths Test Results'), Tab(text: 'Homework & Formula Bank')],
          ),
          Expanded(
            child: TabBarView(
              children: [
                Scaffold(
                  body: _results.isEmpty
                      ? const Center(child: Text('Koi test result nahi hai. Niche button se marks add karein.'))
                      : ListView.builder(
                          itemCount: _results.length,
                          itemBuilder: (ctx, i) {
                            final r = _results[i];
                            return Card(
                              margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                              child: ListTile(
                                leading: CircleAvatar(
                                  backgroundColor: const Color(0xFF0D254C),
                                  child: Text('${r.percentage.toStringAsFixed(0)}%',
                                      style: const TextStyle(color: Colors.amber, fontSize: 12)),
                                ),
                                title: Text('${r.studentName} (${r.studentClass})',
                                    style: const TextStyle(fontWeight: FontWeight.bold)),
                                subtitle: Text('${r.testTitle}: ${r.marksObtained}/${r.maxMarks} • ${r.testDate}'),
                                trailing: IconButton(
                                  icon: const Icon(Icons.chat, color: Colors.green),
                                  onPressed: () {
                                    final st = _students.where((s) => s.id == r.studentId).firstOrNull;
                                    if (st != null) WhatsAppService.sendTestScoreCard(student: st, result: r);
                                  },
                                ),
                              ),
                            );
                          },
                        ),
                  floatingActionButton: FloatingActionButton.extended(
                    onPressed: _showAddTestDialog,
                    backgroundColor: const Color(0xFF0D254C),
                    foregroundColor: Colors.white,
                    icon: const Icon(Icons.add_chart),
                    label: const Text('Add Test Marks'),
                  ),
                ),
                Scaffold(
                  body: _homeworks.isEmpty
                      ? const Center(child: Text('Koi homework ya formula sheet nahi hai.'))
                      : ListView.builder(
                          itemCount: _homeworks.length,
                          itemBuilder: (ctx, i) {
                            final hw = _homeworks[i];
                            return Card(
                              margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                              child: ListTile(
                                title: Text('${hw.title} (${hw.targetClass})',
                                    style: const TextStyle(fontWeight: FontWeight.bold)),
                                subtitle: Text('${hw.description}\n${hw.linkOrFormula}'),
                                isThreeLine: true,
                                trailing: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    IconButton(
                                      icon: const Icon(Icons.share, color: Colors.green),
                                      onPressed: () => _shareHomeworkSheet(hw),
                                    ),
                                    IconButton(
                                      icon: const Icon(Icons.delete, color: Colors.red),
                                      onPressed: () async {
                                        if (hw.id != null) {
                                          await DatabaseHelper.instance.deleteHomework(hw.id!);
                                          _loadAll();
                                        }
                                      },
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                  floatingActionButton: FloatingActionButton.extended(
                    onPressed: _showAddHomeworkDialog,
                    backgroundColor: Colors.teal.shade800,
                    foregroundColor: Colors.white,
                    icon: const Icon(Icons.note_add),
                    label: const Text('Add Homework'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================================
// 10. MORE SCREEN (LEADS, TIMETABLE, EXPENSES, NOTICE BLAST)
// ============================================================================
class MoreScreen extends StatefulWidget {
  const MoreScreen({super.key});

  @override
  State<MoreScreen> createState() => _MoreScreenState();
}

class _MoreScreenState extends State<MoreScreen> {
  List<LeadEnquiry> _leads = [];
  List<BatchSchedule> _batches = [];
  List<ExpenseItem> _expenses = [];
  List<Student> _students = [];

  @override
  void initState() {
    super.initState();
    _loadAll();
  }

  Future<void> _loadAll() async {
    final l = await DatabaseHelper.instance.getAllLeads();
    final b = await DatabaseHelper.instance.getAllBatches();
    final e = await DatabaseHelper.instance.getAllExpenses();
    final s = await DatabaseHelper.instance.getAllStudents();
    if (mounted) {
      setState(() {
        _leads = l;
        _batches = b;
        _expenses = e;
        _students = s;
      });
    }
  }

  void _addLeadDialog() {
    final nameCtrl = TextEditingController();
    final phoneCtrl = TextEditingController();
    final noteCtrl = TextEditingController();
    String sClass = 'Class 10th';

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDState) => AlertDialog(
          title: const Text('New Admission Enquiry'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(labelText: 'Student Name *', border: OutlineInputBorder())),
              const SizedBox(height: 10),
              DropdownButtonFormField<String>(
                value: sClass,
                decoration: const InputDecoration(labelText: 'Class', border: OutlineInputBorder()),
                items: ['Class 8th', 'Class 9th', 'Class 10th', 'Class 11th', 'Class 12th', 'Competitive Maths']
                    .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                    .toList(),
                onChanged: (v) => setDState(() => sClass = v!),
              ),
              const SizedBox(height: 10),
              TextField(
                  controller: phoneCtrl,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(labelText: 'WhatsApp Number *', border: OutlineInputBorder())),
              const SizedBox(height: 10),
              TextField(
                  controller: noteCtrl,
                  decoration: const InputDecoration(labelText: 'Notes (e.g. Demo on Monday)', border: OutlineInputBorder())),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () async {
                if (nameCtrl.text.trim().isEmpty) return;
                await DatabaseHelper.instance.insertLead(LeadEnquiry(
                  studentName: nameCtrl.text.trim(),
                  studentClass: sClass,
                  phoneNumber: phoneCtrl.text.trim(),
                  status: 'Demo Booked',
                  notes: noteCtrl.text.trim(),
                  date: DateFormat('dd-MM-yyyy').format(DateTime.now()),
                ));
                Navigator.pop(ctx);
                _loadAll();
              },
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0D254C), foregroundColor: Colors.white),
              child: const Text('Save Enquiry'),
            ),
          ],
        ),
      ),
    );
  }

  void _addBatchDialog() {
    final nameCtrl = TextEditingController(text: 'Class 10th Maths');
    final timeCtrl = TextEditingController(text: '4:00 PM - 5:00 PM');
    final daysCtrl = TextEditingController(text: 'Mon - Sat');
    final roomCtrl = TextEditingController(text: 'Offline Hall 1');

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Add Batch Timetable'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
                controller: nameCtrl, decoration: const InputDecoration(labelText: 'Batch Name', border: OutlineInputBorder())),
            const SizedBox(height: 8),
            TextField(
                controller: timeCtrl, decoration: const InputDecoration(labelText: 'Timing', border: OutlineInputBorder())),
            const SizedBox(height: 8),
            TextField(
                controller: daysCtrl, decoration: const InputDecoration(labelText: 'Days', border: OutlineInputBorder())),
            const SizedBox(height: 8),
            TextField(
                controller: roomCtrl,
                decoration: const InputDecoration(labelText: 'Room / Mode', border: OutlineInputBorder())),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              await DatabaseHelper.instance.insertBatch(BatchSchedule(
                batchName: nameCtrl.text.trim(),
                timing: timeCtrl.text.trim(),
                days: daysCtrl.text.trim(),
                roomOrMode: roomCtrl.text.trim(),
              ));
              Navigator.pop(ctx);
              _loadAll();
            },
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0D254C), foregroundColor: Colors.white),
            child: const Text('Save Batch'),
          ),
        ],
      ),
    );
  }

  void _addExpenseDialog() {
    final titleCtrl = TextEditingController();
    final amtCtrl = TextEditingController();
    String cat = 'Rent & Electricity';

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDState) => AlertDialog(
          title: const Text('Add Coaching Expense'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<String>(
                value: cat,
                decoration: const InputDecoration(labelText: 'Category', border: OutlineInputBorder()),
                items: ['Rent & Electricity', 'Printing & Notes', 'Staff Salary', 'Marketing', 'Other']
                    .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                    .toList(),
                onChanged: (v) => setDState(() => cat = v!),
              ),
              const SizedBox(height: 10),
              TextField(
                  controller: titleCtrl,
                  decoration: const InputDecoration(labelText: 'Description *', border: OutlineInputBorder())),
              const SizedBox(height: 10),
              TextField(
                  controller: amtCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Amount (₹) *', border: OutlineInputBorder())),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () async {
                final amt = double.tryParse(amtCtrl.text.trim()) ?? 0;
                if (amt <= 0) return;
                await DatabaseHelper.instance.insertExpense(ExpenseItem(
                  title: titleCtrl.text.trim(),
                  category: cat,
                  amount: amt,
                  date: DateFormat('dd-MM-yyyy').format(DateTime.now()),
                ));
                Navigator.pop(ctx);
                _loadAll();
              },
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0D254C), foregroundColor: Colors.white),
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final noticeCtrl = TextEditingController(
      text: "📢 *IMPORTANT NOTICE - NAMAN MATHS CLASSES*\n\nKal sabhi Maths batches apne nirdharit samay par lagenge.\n- Naman Maths Classes (+91 78987 84312)",
    );

    return DefaultTabController(
      length: 4,
      child: Column(
        children: [
          const TabBar(
            isScrollable: true,
            labelColor: Color(0xFF0D254C),
            tabs: [
              Tab(text: 'Enquiries / Leads'),
              Tab(text: 'Batch Timetable'),
              Tab(text: 'Expense Ledger'),
              Tab(text: 'Notice Board'),
            ],
          ),
          Expanded(
            child: TabBarView(
              children: [
                Scaffold(
                  body: _leads.isEmpty
                      ? const Center(child: Text('Koi new enquiry nahi hai.'))
                      : ListView.builder(
                          itemCount: _leads.length,
                          itemBuilder: (ctx, i) {
                            final l = _leads[i];
                            return Card(
                              margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                              child: ListTile(
                                title: Text('${l.studentName} (${l.studentClass})',
                                    style: const TextStyle(fontWeight: FontWeight.bold)),
                                subtitle: Text('${l.phoneNumber} • ${l.status}\n${l.notes}'),
                                isThreeLine: true,
                                trailing: IconButton(
                                  icon: const Icon(Icons.chat, color: Colors.green),
                                  onPressed: () => WhatsAppService.sendMessage(
                                    phoneNumber: l.phoneNumber,
                                    message:
                                        "Namaste ${l.studentName} ji,\n*Naman Maths Classes* (+91 78987 84312) mein aapki ${l.studentClass} ki free demo class book ho gayi hai!",
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                  floatingActionButton: FloatingActionButton.extended(
                    onPressed: _addLeadDialog,
                    backgroundColor: const Color(0xFF0D254C),
                    foregroundColor: Colors.white,
                    icon: const Icon(Icons.person_add_alt_1),
                    label: const Text('Add Enquiry'),
                  ),
                ),
                Scaffold(
                  body: _batches.isEmpty
                      ? const Center(child: Text('Apne coaching ke batches ka timetable add karein.'))
                      : ListView.builder(
                          itemCount: _batches.length,
                          itemBuilder: (ctx, i) {
                            final b = _batches[i];
                            return Card(
                              margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                              child: ListTile(
                                leading: const Icon(Icons.schedule, color: Color(0xFF0D254C)),
                                title: Text(b.batchName, style: const TextStyle(fontWeight: FontWeight.bold)),
                                subtitle: Text('${b.timing} • ${b.days} (${b.roomOrMode})'),
                                trailing: IconButton(
                                  icon: const Icon(Icons.delete, color: Colors.red),
                                  onPressed: () async {
                                    if (b.id != null) {
                                      await DatabaseHelper.instance.deleteBatch(b.id!);
                                      _loadAll();
                                    }
                                  },
                                ),
                              ),
                            );
                          },
                        ),
                  floatingActionButton: FloatingActionButton.extended(
                    onPressed: _addBatchDialog,
                    backgroundColor: const Color(0xFF0D254C),
                    foregroundColor: Colors.white,
                    icon: const Icon(Icons.add),
                    label: const Text('Add Batch'),
                  ),
                ),
                Scaffold(
                  body: _expenses.isEmpty
                      ? const Center(child: Text('Coaching ke kharche (Rent, Bijli, Salary) yahan record karein.'))
                      : ListView.builder(
                          itemCount: _expenses.length,
                          itemBuilder: (ctx, i) {
                            final e = _expenses[i];
                            return Card(
                              margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                              child: ListTile(
                                leading: const Icon(Icons.money_off, color: Colors.red),
                                title: Text('${e.title} - ₹${e.amount.toStringAsFixed(0)}'),
                                subtitle: Text('${e.category} • ${e.date}'),
                                trailing: IconButton(
                                  icon: const Icon(Icons.delete),
                                  onPressed: () async {
                                    if (e.id != null) {
                                      await DatabaseHelper.instance.deleteExpense(e.id!);
                                      _loadAll();
                                    }
                                  },
                                ),
                              ),
                            );
                          },
                        ),
                  floatingActionButton: FloatingActionButton.extended(
                    onPressed: _addExpenseDialog,
                    backgroundColor: Colors.red.shade800,
                    foregroundColor: Colors.white,
                    icon: const Icon(Icons.add),
                    label: const Text('Add Expense'),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Text('Send Holiday / Exam Notice on WhatsApp:',
                          style: TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      TextField(
                          controller: noticeCtrl, maxLines: 4, decoration: const InputDecoration(border: OutlineInputBorder())),
                      const SizedBox(height: 12),
                      Expanded(
                        child: _students.isEmpty
                            ? const Center(child: Text('Students list khali hai.'))
                            : ListView.builder(
                                itemCount: _students.length,
                                itemBuilder: (ctx, i) {
                                  final s = _students[i];
                                  return ListTile(
                                    title: Text(s.name),
                                    subtitle: Text('${s.studentClass} • ${s.whatsappNumber}'),
                                    trailing: ElevatedButton.icon(
                                      onPressed: () => WhatsAppService.sendMessage(
                                          phoneNumber: s.whatsappNumber, message: noticeCtrl.text),
                                      icon: const Icon(Icons.send, size: 16),
                                      label: const Text('Send Notice'),
                                      style: ElevatedButton.styleFrom(
                                          backgroundColor: Colors.green, foregroundColor: Colors.white),
                                    ),
                                  );
                                },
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
    );
  }
}
