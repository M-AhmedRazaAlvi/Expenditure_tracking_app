import 'dart:io';
import 'dart:typed_data';

import 'package:path_provider/path_provider.dart';
import 'package:pdf/widgets.dart' as pw;

class PdfExportHelper {
  static Future<Uint8List> generateAnalyticsPdf({
    required String title,
    required List<Map<String, String>> data,
  }) async {
    final pdf = pw.Document();
    pdf.addPage(
      pw.Page(
        build: (pw.Context context) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text(title, style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold)),
            pw.SizedBox(height: 16),
            ...data.map((row) => pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Text(row['label'] ?? '', style: pw.TextStyle(fontSize: 14)),
                    pw.Text(row['value'] ?? '', style: pw.TextStyle(fontSize: 14)),
                  ],
                )),
          ],
        ),
      ),
    );
    return pdf.save();
  }

  static Future<String> savePdf(Uint8List pdfBytes, String fileName) async {
    final directory = await getExternalStorageDirectory();
    final downloadsDir = Directory("${directory!.parent.parent.parent.parent.path}/Download");
    if (!downloadsDir.existsSync()) {
      downloadsDir.createSync(recursive: true);
    }
    final file = File("${downloadsDir.path}/$fileName");
    await file.writeAsBytes(pdfBytes);
    return file.path;
  }
}
