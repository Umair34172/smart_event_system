import 'dart:io';

import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:share_plus/share_plus.dart';

import '../models/ certificate_model.dart';

class PdfService {
  Future<File> generateCertificatePdf(
      CertificateModel certificate,
      ) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (context) {
          return pw.Container(
            width: double.infinity,
            decoration: pw.BoxDecoration(
              border: pw.Border.all(
                color: PdfColors.blue900,
                width: 3,
              ),
            ),
            padding: const pw.EdgeInsets.all(35),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.center,
              children: [
                pw.Text(
                  "IQRA UNIVERSITY",
                  style: pw.TextStyle(
                    fontSize: 28,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                pw.SizedBox(height: 8),
                pw.Text(
                  "Certificate of Participation",
                  style: pw.TextStyle(
                    fontSize: 18,
                  ),
                ),
                pw.Divider(),
                pw.SizedBox(height: 35),
                pw.Text(
                  "This Certificate is Proudly Presented To",
                  style: pw.TextStyle(
                    fontSize: 16,
                  ),
                ),
                pw.SizedBox(height: 18),
                pw.Text(
                  certificate.userName,
                  style: pw.TextStyle(
                    fontSize: 30,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                pw.SizedBox(height: 25),
                pw.Text(
                  "For Successfully Participating In",
                  style: pw.TextStyle(
                    fontSize: 16,
                  ),
                ),
                pw.SizedBox(height: 15),
                pw.Text(
                  certificate.eventTitle,
                  textAlign: pw.TextAlign.center,
                  style: pw.TextStyle(
                    fontSize: 24,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                pw.SizedBox(height: 35),
                pw.Text(
                  "Certificate Number",
                  style: pw.TextStyle(
                    fontSize: 13,
                  ),
                ),
                pw.SizedBox(height: 8),
                pw.Text(
                  certificate.certificateNo,
                  style: pw.TextStyle(
                    fontWeight: pw.FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
                pw.SizedBox(height: 35),
                pw.Text(
                  "Issued on "
                      "${certificate.issueDate?.day ?? ''}/"
                      "${certificate.issueDate?.month ?? ''}/"
                      "${certificate.issueDate?.year ?? ''}",
                  style: pw.TextStyle(
                    fontSize: 14,
                  ),
                ),
                pw.Spacer(),
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Column(
                      children: [
                        pw.Container(
                          width: 120,
                          height: 1,
                          color: PdfColors.black,
                        ),
                        pw.SizedBox(height: 5),
                        pw.Text(
                          "Event Organizer",
                        ),
                      ],
                    ),
                    pw.Column(
                      children: [
                        pw.Container(
                          width: 120,
                          height: 1,
                          color: PdfColors.black,
                        ),
                        pw.SizedBox(height: 5),
                        pw.Text(
                          "Director",
                        ),
                      ],
                    ),
                  ],
                ),
                pw.SizedBox(height: 20),
                pw.Text(
                  "Iqra University Event Management System",
                  style: pw.TextStyle(
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );

    try {
      final directory = await getApplicationDocumentsDirectory();
      final file = File(
        "${directory.path}/${certificate.certificateNo}.pdf",
      );
      await file.writeAsBytes(await pdf.save());
      return file;
    } catch (e) {
      throw Exception("Failed to generate certificate PDF.");
    }
  }

  Future<void> openPdf(File file) async {
    try {
      await OpenFilex.open(file.path);
    } catch (e) {
      throw Exception("Unable to open PDF.");
    }
  }

  Future<void> printPdf(File file) async {
    try {
      await Printing.layoutPdf(
        onLayout: (_) async => file.readAsBytes(),
      );
    } catch (e) {
      throw Exception("Unable to print PDF.");
    }
  }

  Future<void> sharePdf(File file) async {
    try {
      await Share.shareXFiles(
        [XFile(file.path)],
        text: "My Event Certificate",
      );
    } catch (e) {
      throw Exception("Unable to share certificate.");
    }
  }
}