import 'dart:io' show Platform, Directory, File;
import 'package:flutter/services.dart' show rootBundle;
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:cash_notes/core/utils/date_converter.dart';
import 'package:cash_notes/core/constants/calendars.dart';
import 'package:cash_notes/features/contacts/domain/entities/contact_entity.dart';
import 'package:cash_notes/features/contacts/domain/entities/contact_transaction_entity.dart';

class ContactExportService {
  Future<List<int>> previewReport({
    required ContactEntity contact,
    required List<ContactTransactionEntity> transactions,
    required CalendarType calendarType,
  }) async {
    try {
      final pdf = await _buildPdf(contact, transactions, calendarType);
      final pdfBytes = await pdf.save();
      return pdfBytes;
    } catch (e) {
      throw Exception('Failed to generate PDF preview: $e');
    }
  }

  Future<String> generateContactTransactionReport({
    required ContactEntity contact,
    required List<ContactTransactionEntity> transactions,
    required CalendarType calendarType,
    String? fileName,
    String? saveDirectory,
  }) async {
    try {
      final pdf = await _buildPdf(contact, transactions, calendarType);

      Directory directory;
      if (saveDirectory != null && saveDirectory.isNotEmpty) {
        directory = Directory(saveDirectory);
        if (!await directory.exists()) {
          await directory.create(recursive: true);
        }
      } else {
        directory = await _getAccessibleDirectory();
      }

      final baseName = fileName ??
          'contact_report_${contact.name.replaceAll(' ', '_')}_${DateTime.now().millisecondsSinceEpoch}';
      final safeName = '$baseName.pdf';
      final filePath = join(directory.path, safeName);
      final file = File(filePath);
      final pdfBytes = await pdf.save();
      await file.writeAsBytes(pdfBytes);

      return filePath;
    } catch (e) {
      throw Exception('Failed to generate PDF report: $e');
    }
  }

  Future<List<String>> getAvailableSaveDirectories() async {
    final directories = <String>[];

    try {
      final downloadsDir = await getDownloadsDirectory();
      if (downloadsDir != null) {
        final cashNotesDownloads = Directory(join(downloadsDir.path, 'Cash Notes'));
        if (!await cashNotesDownloads.exists()) {
          await cashNotesDownloads.create(recursive: true);
        }
        directories.add(cashNotesDownloads.path);
      }
    } catch (e) {
      // Ignore errors for individual directories
    }

    try {
      if (Platform.isAndroid) {
        const documentsPath = '/storage/emulated/0/Documents';
        final documentsDir = Directory(documentsPath);
        if (await documentsDir.exists()) {
          final cashNotesDocuments = Directory(join(documentsPath, 'Cash Notes'));
          if (!await cashNotesDocuments.exists()) {
            await cashNotesDocuments.create(recursive: true);
          }
          directories.add(cashNotesDocuments.path);
        }
      } else {
        final documentsDir = await getApplicationDocumentsDirectory();
        final parentDir = documentsDir.parent;
        final cashNotesDocuments = Directory(join(parentDir.path, 'Documents', 'Cash Notes'));
        if (!await cashNotesDocuments.exists()) {
          await cashNotesDocuments.create(recursive: true);
        }
        directories.add(cashNotesDocuments.path);
      }
    } catch (e) {
      // Ignore errors for individual directories
    }

    try {
      final appDocDir = await getApplicationDocumentsDirectory();
      final cashNotesAppDir = Directory(join(appDocDir.path, 'Cash Notes'));
      if (!await cashNotesAppDir.exists()) {
        await cashNotesAppDir.create(recursive: true);
      }
      directories.add(cashNotesAppDir.path);
    } catch (e) {
      // Ignore errors for individual directories
    }

    return directories;
  }

  Future<pw.Document> _buildPdf(
    ContactEntity contact,
    List<ContactTransactionEntity> transactions,
    CalendarType calendarType,
  ) async {
    final pdf = pw.Document();

    pw.Font? ttf;
    try {
      final fontData = await rootBundle.load('assets/fonts/Vazirmatn-Regular.ttf');
      ttf = pw.Font.ttf(fontData);
    } catch (e) {
      ttf = null;
    }

    final totalCredit = transactions
        .where((t) => t.type == 'credit')
        .fold<double>(0.0, (sum, t) => sum + t.amount);
    final totalDebit = transactions
        .where((t) => t.type == 'debit')
        .fold<double>(0.0, (sum, t) => sum + t.amount);

    pdf.addPage(
      pw.Page(
        build: (pw.Context context) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
           children: [
            pw.Text(
              'Transaction Report',
              style: pw.TextStyle(
                fontSize: 24,
                fontWeight: pw.FontWeight.bold,
                font: ttf,
              ),
            ),
            pw.SizedBox(height: 10),
            pw.Row(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                if (contact.imagePath != null && contact.imagePath!.isNotEmpty) ...[
                  _buildContactImage(contact.imagePath!),
                  pw.SizedBox(width: 12),
                ],
                pw.Expanded(
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text(
                        'Contact: ${contact.name}',
                        style: pw.TextStyle(fontSize: 16, font: ttf),
                      ),
                      pw.SizedBox(height: 4),
                      pw.Text(
                        'Balance: ${contact.balance.toStringAsFixed(2)}',
                        style: pw.TextStyle(fontSize: 14, font: ttf),
                      ),
                      if (contact.phone != null && contact.phone!.isNotEmpty) ...[
                        pw.SizedBox(height: 4),
                        pw.Text(
                          'Phone: ${contact.phone!}',
                          style: pw.TextStyle(fontSize: 14, font: ttf),
                        ),
                      ],
                      if (contact.email != null && contact.email!.isNotEmpty) ...[
                        pw.SizedBox(height: 4),
                        pw.Text(
                          'Email: ${contact.email!}',
                          style: pw.TextStyle(fontSize: 14, font: ttf),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
            pw.SizedBox(height: 10),
            pw.Text(
              'Generated: ${_formatDate(DateTime.now(), calendarType)}',
              style: pw.TextStyle(fontSize: 12, color: PdfColors.grey, font: ttf),
            ),
            pw.SizedBox(height: 20),
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Text('Total Credit: $totalCredit', style: pw.TextStyle(font: ttf)),
                pw.Text('Total Debit: $totalDebit', style: pw.TextStyle(font: ttf)),
              ],
            ),
            pw.SizedBox(height: 20),
            if (transactions.isNotEmpty) ...[
              pw.Text('Transactions', style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold, font: ttf)),
              pw.SizedBox(height: 10),
              pw.Table.fromTextArray(
                headers: ['#', 'Type', 'Amount', 'Date', 'Description', 'Image'],
                data: List<List<String>>.generate(
                  transactions.length,
                  (index) {
                    final t = transactions[index];
                    return [
                      '${index + 1}',
                      t.type,
                      t.amount.toStringAsFixed(2),
                      _formatDate(t.date, calendarType),
                      t.description ?? '',
                      t.imagePath != null && t.imagePath!.isNotEmpty ? 'Yes' : 'No',
                    ];
                  },
                ),
                headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold, font: ttf),
                cellAlignment: pw.Alignment.centerLeft,
                cellStyle: pw.TextStyle(font: ttf),
              ),
            ] else ...[
              pw.Text('No transactions found', style: pw.TextStyle(color: PdfColors.grey, font: ttf)),
            ],
            pw.SizedBox(height: 20),
            pw.Text('Generated by Cash Notes', style: pw.TextStyle(fontSize: 10, color: PdfColors.grey, font: ttf)),
          ],
        ),
      ),
    );

    return pdf;
  }

  pw.Widget _buildContactImage(String? imagePath) {
    if (imagePath == null || imagePath.isEmpty) {
      return pw.Container();
    }
    final file = File(imagePath);
    if (!file.existsSync()) {
      return pw.Container();
    }
    return pw.ClipRRect(
      borderRadius: pw.BorderRadius.circular(8),
      child: pw.Image.file(
        file,
        width: 64,
        height: 64,
        fit: pw.BoxFit.cover,
      ),
    );
  }

  Future<Directory> _getAccessibleDirectory() async {
    Directory? saveDir;
    try {
      if (Platform.isAndroid) {
        const documentsPath = '/storage/emulated/0/Documents';
        final documentsDir = Directory(documentsPath);
        if (await documentsDir.exists()) {
          saveDir = Directory(join(documentsPath, 'Cash Notes'));
        } else {
          saveDir = await getDownloadsDirectory();
          if (saveDir != null) {
            saveDir = Directory(join(saveDir.path, 'Cash Notes'));
          }
        }
      } else {
        final documentsDir = await getApplicationDocumentsDirectory();
        saveDir = Directory(join(documentsDir.parent.path, 'Documents', 'Cash Notes'));
      }
      if (!await saveDir!.exists()) {
        await saveDir!.create(recursive: true);
      }
    } catch (e) {
      saveDir = await getApplicationDocumentsDirectory();
    }
    return saveDir!;
  }

  String _formatDate(DateTime date, CalendarType calendarType) {
    final dateString = DateConverter.formatDate(date, calendarType);
    final hour = date.hour;
    final minute = date.minute.toString().padLeft(2, '0');
    final second = date.second.toString().padLeft(2, '0');
    final period = hour >= 12 ? 'PM' : 'AM';
    final formattedHour = hour % 12 == 0 ? 12 : hour % 12;
    return '$dateString ${formattedHour.toString().padLeft(2, '0')}:$minute:$second $period';
  }
}
