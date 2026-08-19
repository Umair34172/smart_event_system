import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:printing/printing.dart';
import 'package:open_filex/open_filex.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
// import 'package:flutter_html_to_pdf/flutter_html_to_pdf.dart';
import '../models/ certificate_model.dart';

class CertificateHtmlService {

  // ==================== GENERATE PDF ====================

  Future<File> generateCertificatePdf(CertificateModel certificate) async {
    try {
      //  Direct simple PDF generation
      return await _generateSimplePdf(certificate);
    } catch (e) {
      throw Exception("Failed to generate certificate PDF: $e");
    }
  }

  // ==================== SIMPLE PDF WITH FULL DESIGN ====================

  Future<File> _generateSimplePdf(CertificateModel certificate) async {
    final pdf = pw.Document();

    String issueDate = "N/A";
    if (certificate.issueDate != null) {
      issueDate =
      "${certificate.issueDate!.day}/${certificate.issueDate!.month}/${certificate.issueDate!.year}";
    }

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: pw.EdgeInsets.all(30),
        build: (context) {
          return pw.Container(
            decoration: pw.BoxDecoration(
              border: pw.Border.all(
                color: PdfColors.black,
                width: 2,
              ),
            ),
            padding: pw.EdgeInsets.all(40),
            child: pw.Column(
              mainAxisAlignment: pw.MainAxisAlignment.center,
              crossAxisAlignment: pw.CrossAxisAlignment.center,
              children: [
                // Top Border
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.center,
                  children: [
                    pw.Container(width: 80, height: 2, color: PdfColors.black),
                    pw.SizedBox(width: 10),
                    pw.Container(width: 8, height: 8, color: PdfColors.black),
                    pw.SizedBox(width: 10),
                    pw.Container(width: 80, height: 2, color: PdfColors.black),
                    pw.SizedBox(width: 10),
                    pw.Container(width: 8, height: 8, color: PdfColors.black),
                    pw.SizedBox(width: 10),
                    pw.Container(width: 80, height: 2, color: PdfColors.black),
                  ],
                ),
                pw.SizedBox(height: 20),

                // Title
                pw.Text(
                  "CERTIFICATE",
                  style: pw.TextStyle(
                    fontSize: 34,
                    fontWeight: pw.FontWeight.bold,
                    letterSpacing: 10,
                  ),
                ),
                pw.SizedBox(height: 5),
                pw.Text(
                  "OF APPRECIATION",
                  style: pw.TextStyle(
                    fontSize: 20,
                    fontWeight: pw.FontWeight.bold,
                    letterSpacing: 6,
                  ),
                ),
                pw.SizedBox(height: 20),

                // Divider
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.center,
                  children: [
                    pw.Container(width: 50, height: 2, color: PdfColors.black),
                    pw.SizedBox(width: 8),
                    pw.Container(width: 6, height: 6, color: PdfColors.black),
                    pw.SizedBox(width: 8),
                    pw.Container(width: 50, height: 2, color: PdfColors.black),
                  ],
                ),
                pw.SizedBox(height: 20),

                // Presented To
                pw.Text(
                  "THIS CERTIFICATE IS PROUDLY PRESENTED TO",
                  style: pw.TextStyle(
                    fontSize: 13,
                    fontWeight: pw.FontWeight.bold,
                    letterSpacing: 2,
                  ),
                ),
                pw.SizedBox(height: 12),

                // User Name
                pw.Text(
                  certificate.userName,
                  style: pw.TextStyle(
                    fontSize: 36,
                    fontWeight: pw.FontWeight.bold,
                    letterSpacing: 2,
                  ),
                ),
                pw.SizedBox(height: 15),

                // Event Name
                pw.Text(
                  certificate.eventTitle,
                  style: pw.TextStyle(
                    fontSize: 18,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                pw.SizedBox(height: 12),

                // Description
                pw.Padding(
                  padding: pw.EdgeInsets.symmetric(horizontal: 10),
                  child: pw.Text(
                    "Lorem ipsum dolor sit amet adipiscing nonummy nibh euismod tincidunt ut laoreet dolore magna aliquam erat volutpat. Ut wisi enim ad minim veniam, quis nostrud exerci tation ullamcorper suscipit lobortis nisl ut aliquip ex ea commodo consequat.",
                    style: pw.TextStyle(
                      fontSize: 12,
                      height: 1.8,
                    ),
                    textAlign: pw.TextAlign.center,
                  ),
                ),
                pw.SizedBox(height: 25),

                // Signatures
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceEvenly,
                  children: [
                    pw.Column(
                      children: [
                        pw.Container(
                          width: 140,
                          height: 1.5,
                          color: PdfColors.black,
                        ),
                        pw.SizedBox(height: 8),
                        pw.Text(
                          "Lorem Ipsum",
                          style: pw.TextStyle(
                            fontSize: 14,
                            fontWeight: pw.FontWeight.bold,
                          ),
                        ),
                        pw.Text(
                          "MANAGER",
                          style: pw.TextStyle(
                            fontSize: 11,
                            fontWeight: pw.FontWeight.bold,
                            letterSpacing: 2,
                          ),
                        ),
                      ],
                    ),
                    pw.Column(
                      children: [
                        pw.Container(
                          width: 140,
                          height: 1.5,
                          color: PdfColors.black,
                        ),
                        pw.SizedBox(height: 8),
                        pw.Text(
                          "Dolor Sit Amet",
                          style: pw.TextStyle(
                            fontSize: 14,
                            fontWeight: pw.FontWeight.bold,
                          ),
                        ),
                        pw.Text(
                          "DIRECTOR",
                          style: pw.TextStyle(
                            fontSize: 11,
                            fontWeight: pw.FontWeight.bold,
                            letterSpacing: 2,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                pw.SizedBox(height: 20),

                // Award Badge
                pw.Container(
                  padding: pw.EdgeInsets.symmetric(
                    horizontal: 25,
                    vertical: 10,
                  ),
                  decoration: pw.BoxDecoration(
                    border: pw.Border.all(
                      color: PdfColors.black,
                      width: 1.5,
                    ),
                  ),
                  child: pw.Column(
                    children: [
                      pw.Text(
                        "BEST",
                        style: pw.TextStyle(
                          fontSize: 16,
                          fontWeight: pw.FontWeight.bold,
                          letterSpacing: 3,
                        ),
                      ),
                      pw.Text(
                        "2021",
                        style: pw.TextStyle(
                          fontSize: 16,
                          fontWeight: pw.FontWeight.bold,
                          letterSpacing: 3,
                        ),
                      ),
                      pw.Text(
                        "AWARD",
                        style: pw.TextStyle(
                          fontSize: 16,
                          fontWeight: pw.FontWeight.bold,
                          letterSpacing: 3,
                        ),
                      ),
                    ],
                  ),
                ),
                pw.SizedBox(height: 15),

                // Footer
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.center,
                  children: [
                    pw.Text(
                      "Issued on $issueDate",
                      style: pw.TextStyle(fontSize: 12),
                    ),
                  ],
                ),
                pw.SizedBox(height: 4),
                pw.Text(
                  "Iqra University Event Management System",
                  style: pw.TextStyle(
                    fontSize: 10,
                    letterSpacing: 1,
                  ),
                ),
                pw.SizedBox(height: 10),

                // Bottom Border
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.center,
                  children: [
                    pw.Container(width: 50, height: 2, color: PdfColors.black),
                    pw.SizedBox(width: 8),
                    pw.Container(width: 6, height: 6, color: PdfColors.black),
                    pw.SizedBox(width: 8),
                    pw.Container(width: 50, height: 2, color: PdfColors.black),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );

    final directory = await getApplicationDocumentsDirectory();
    final file = File(
      "${directory.path}/Certificate_${certificate.certificateNo}.pdf",
    );
    await file.writeAsBytes(await pdf.save());
    return file;
  }

  // ==================== OPEN PDF ====================

  Future<void> openPdf(File file) async {
    try {
      await OpenFilex.open(file.path);
    } catch (e) {
      throw Exception("Unable to open PDF.");
    }
  }

  // ==================== PRINT PDF ====================

  Future<void> printPdf(File file) async {
    try {
      await Printing.layoutPdf(
        onLayout: (_) async => file.readAsBytes(),
      );
    } catch (e) {
      throw Exception("Unable to print PDF.");
    }
  }

  // ==================== SHARE PDF ====================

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