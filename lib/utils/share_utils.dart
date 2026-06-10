import 'package:share_plus/share_plus.dart';
import '../models/medical_service.dart';

class ShareUtils {
  static void shareServiceInstructions(MedicalService service) {
    final content = '''
معهد الكبد القومي - خدمة ${service.name}

📌 ما هي الخدمة؟
${service.description}

📅 معلومات الحجز:
${service.bookingInfo}

📋 التحضير الطبي:
${service.medicalPrep}

🧾 التحضير الإداري والمستندات:
${service.adminPrep}

🩺 أثناء الإجراء:
${service.duringProcedure}

⏱️ بعد الإجراء:
${service.afterProcedure}

💡 ملاحظات إضافية:
${service.specialNotes}
''';

    Share.share(
      content,
      subject: 'تعليمات خدمة ${service.name} - معهد الكبد القومي',
    );
  }
}
