class Student {
  final int? id;
  final String name;
  final String studentClass;
  final String batchTime;
  final String parentName;
  final String whatsappNumber;
  final double totalFees;
  final double paidFees;
  final String joinDate;

  Student({
    this.id,
    required this.name,
    required this.studentClass,
    required this.batchTime,
    required this.parentName,
    required this.whatsappNumber,
    required this.totalFees,
    required this.paidFees,
    required this.joinDate,
  });

  double get pendingFees => totalFees - paidFees;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'studentClass': studentClass,
      'batchTime': batchTime,
      'parentName': parentName,
      'whatsappNumber': whatsappNumber,
      'totalFees': totalFees,
      'paidFees': paidFees,
      'joinDate': joinDate,
    };
  }

  factory Student.fromMap(Map<String, dynamic> map) {
    return Student(
      id: map['id'],
      name: map['name'],
      studentClass: map['studentClass'],
      batchTime: map['batchTime'],
      parentName: map['parentName'],
      whatsappNumber: map['whatsappNumber'],
      totalFees: (map['totalFees'] as num).toDouble(),
      paidFees: (map['paidFees'] as num).toDouble(),
      joinDate: map['joinDate'],
    );
  }
}

class AttendanceRecord {
  final int? id;
  final int studentId;
  final String date;
  final String status; // 'Present' or 'Absent'

  AttendanceRecord({
    this.id,
    required this.studentId,
    required this.date,
    required this.status,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'studentId': studentId,
      'date': date,
      'status': status,
    };
  }

  factory AttendanceRecord.fromMap(Map<String, dynamic> map) {
    return AttendanceRecord(
      id: map['id'],
      studentId: map['studentId'],
      date: map['date'],
      status: map['status'],
    );
  }
}
