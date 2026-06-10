import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../models/medical_service.dart';

class PdfService {
  static Future<void> printServiceDocument(MedicalService service) async {
    final doc = pw.Document();

    // Load custom Cairo font from assets for Arabic support
    final fontData = await rootBundle.load('assets/fonts/Cairo-Regular.ttf');
    final fontBoldData = await rootBundle.load('assets/fonts/Cairo-Bold.ttf');
    final ttf = pw.Font.ttf(fontData);
    final ttfBold = pw.Font.ttf(fontBoldData);

    doc.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        theme: pw.ThemeData.withFont(
          base: ttf,
          bold: ttfBold,
        ),
        build: (pw.Context context) {
          return pw.Directionality(
            textDirection: pw.TextDirection.rtl,
            child: pw.Container(
              padding: const pw.EdgeInsets.all(20),
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  // Title
                  pw.Center(
                    child: pw.Text(
                      'معهد الكبد القومي - دليل الخدمات الطبية',
                      style: const pw.TextStyle(fontSize: 16, color: PdfColors.blueGrey700),
                    ),
                  ),
                  pw.SizedBox(height: 10),
                  pw.Divider(thickness: 1.5, color: PdfColors.teal700),
                  pw.SizedBox(height: 15),

                  // Service Name
                  pw.Text(
                    service.name,
                    style: pw.TextStyle(fontSize: 22, fontWeight: pw.FontWeight.bold, color: PdfColors.teal800),
                  ),
                  pw.SizedBox(height: 10),

                  // Short Description
                  pw.Text(
                    service.shortDescription,
                    style: const pw.TextStyle(fontSize: 13, color: PdfColors.grey800),
                  ),
                  pw.SizedBox(height: 20),

                  // Sections
                  _buildPdfSection('1. ما هي الخدمة؟', service.description),
                  _buildPdfSection('2. مكان وحجز الخدمة:', service.bookingInfo),
                  _buildPdfSection('3. التحضير الطبي:', service.medicalPrep),
                  _buildPdfSection('4. التحضير الإداري والمستندات والأدوار:', service.adminPrep),
                  _buildPdfSection('5. ماذا يحدث أثناء الإجراء؟', service.duringProcedure),
                  _buildPdfSection('6. ما بعد الإجراء والنتائج:', service.afterProcedure),
                  _buildPdfSection('7. ملاحظات خاصة:', service.specialNotes),

                  pw.Spacer(),
                  pw.Divider(thickness: 0.5, color: PdfColors.grey),
                  pw.SizedBox(height: 5),
                  pw.Center(
                    child: pw.Text(
                      'تمت الطباعة بواسطة تطبيق دليل خدمات معهد الكبد',
                      style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey600),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );

    // Print the document directly
    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => doc.save(),
      name: 'instructions_${service.id}.pdf',
    );
  }

  static pw.Widget _buildPdfSection(String title, String content) {
    if (content.trim().isEmpty) return pw.SizedBox.shrink();
    return pw.Padding(
      padding: const pw.EdgeInsets.only(bottom: 15),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            title,
            style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold, color: PdfColors.teal900),
          ),
          pw.SizedBox(height: 4),
          pw.Text(
            content,
            style: const pw.TextStyle(fontSize: 12, lineSpacing: 1.4),
          ),
        ],
      ),
    );
  }
}
