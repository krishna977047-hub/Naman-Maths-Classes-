import 'package:url_launcher/url_launcher.dart';

class WhatsAppService {
  static const String instituteName = "Naman Maths Classes";
  static const String ownerPhone = "+91 78987 84312";

  static String _formatPhone(String phone) {
    String cleaned = phone.replaceAll(RegExp(r'[^0-9]'), '');
    if (cleaned.length == 10) {
      cleaned = '91$cleaned';
    }
    return cleaned;
  }

  static Future<bool> sendMessage({
    required String phoneNumber,
    required String message,
  }) async {
    final formattedPhone = _formatPhone(phoneNumber);
    final encodedMsg = Uri.encodeComponent(message);
    final Uri whatsappUrl = Uri.parse("https://wa.me/$formattedPhone?text=$encodedMsg");

    if (await canLaunchUrl(whatsappUrl)) {
      return await launchUrl(whatsappUrl, mode: LaunchMode.externalApplication);
    } else {
      return false;
    }
  }

  static Future<bool> sendAbsentAlert({
    required String studentName,
    required String parentName,
    required String studentClass,
    required String phoneNumber,
    required String date,
  }) async {
    final String msg =
        "Namaste $parentName ji,\n\n"
        "Aapka ward *$studentName* (Class: $studentClass) aaj दिनांक *$date* ko *$instituteName* mein *ABSENT* hai.\n\n"
        "Kripya dhyan dein.\n"
        "- *$instituteName*\n"
        "Contact: $ownerPhone";

    return sendMessage(phoneNumber: phoneNumber, message: msg);
  }

  static Future<bool> sendPresentAlert({
    required String studentName,
    required String parentName,
    required String studentClass,
    required String phoneNumber,
    required String date,
  }) async {
    final String msg =
        "Namaste $parentName ji,\n\n"
        "Aapka ward *$studentName* (Class: $studentClass) aaj दिनांक *$date* ko *$instituteName* mein *PRESENT* hai.\n\n"
        "- *$instituteName* ($ownerPhone)";

    return sendMessage(phoneNumber: phoneNumber, message: msg);
  }

  static Future<bool> sendFeeReminder({
    required String studentName,
    required String parentName,
    required String phoneNumber,
    required double pendingAmount,
  }) async {
    final String msg =
        "Namaste $parentName ji,\n\n"
        "*$instituteName* ki taraf se reminder: *$studentName* ki *₹${pendingAmount.toStringAsFixed(0)}* fees pending hai. Kripya samay par jama kar dein.\n\n"
        "Dhanyawad!\n"
        "- *$instituteName* ($ownerPhone)";

    return sendMessage(phoneNumber: phoneNumber, message: msg);
  }
}
