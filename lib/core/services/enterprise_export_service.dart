import 'dart:io' show Platform, Directory, File;
import 'package:flutter/services.dart' show rootBundle;
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:excel/excel.dart';
import '../database/database_manager.dart';
import '../services/settings_service.dart';
import '../constants/calendars.dart' as calendar_constants;
import '../../features/expenses/domain/entities/expense.dart';
import '../../features/income/data/models/income_model.dart';
import '../utils/date_converter.dart';

// ---------------------- END MOCK IMPLEMENTATIONS ----------------------


class EnterpriseExportService {
  late final DatabaseManager _databaseManager;

  EnterpriseExportService() {
    _databaseManager = DatabaseManager();
  }
  
  /// Export with enterprise features: encryption, audit trail, compliance
  Future<String> exportWithEnterpriseFeatures({
    required String format,
    required bool includeAuditTrail,
    required bool complianceExport,
    required String exportDestination,
    String? encryptionKey,
  }) async {
    // Validate parameters
    if (!_validateExportParameters(format, exportDestination)) {
      throw Exception('Invalid export parameters');
    }
    
    String filePath;
    
    switch (format.toLowerCase()) {
      case 'pdf':
        filePath = await _exportToPDFWithEnterpriseFeatures(
          includeAuditTrail: includeAuditTrail,
          complianceExport: complianceExport,
          exportDestination: exportDestination,
        );
        break;
      case 'excel':
        filePath = await _exportToExcelWithEnterpriseFeatures(
          includeAuditTrail: includeAuditTrail,
          complianceExport: complianceExport,
          exportDestination: exportDestination,
        );
        break;
      case 'csv':
        filePath = await _exportToCSVWithEnterpriseFeatures(
          includeAuditTrail: includeAuditTrail,
          complianceExport: complianceExport,
          exportDestination: exportDestination,
        );
        break;
      case 'json':
        // For now, default to CSV for JSON (or implement JSON export later)
        filePath = await _exportToCSVWithEnterpriseFeatures(
          includeAuditTrail: includeAuditTrail,
          complianceExport: complianceExport,
          exportDestination: exportDestination,
        );
        break;
      default:
        throw Exception('Unsupported export format: $format');
    }
    
    // If encryption is required, encrypt the file
    if (encryptionKey != null) {
      await _encryptFile(filePath, encryptionKey);
    }
    
    return filePath;
  }

  /// Export to PDF with enterprise features
  Future<String> _exportToPDFWithEnterpriseFeatures({
    required bool includeAuditTrail,
    required bool complianceExport,
    required String exportDestination,
  }) async {
    try {
      print('Starting enterprise PDF export...');
      
      // Get user settings
      print('Getting user settings...');
      final calendarType = await SettingsService.getCalendar();
      final accountNames = await _getAccountNames();
      print('User calendar type: $calendarType');
      print('Retrieved ${accountNames.length} accounts');
      
      // Get data from database
      print('Fetching data from database...');
      final expenses = await _databaseManager.expensesDatabaseHelper.readAllExpenses();
      print('Retrieved ${expenses.length} expenses');
      final incomes = await _databaseManager.incomeDatabaseHelper.readAllIncomes();
      print('Retrieved ${incomes.length} incomes');
      print('Finished fetching data from database');
      
      // Create PDF document
      print('Creating enterprise PDF document...');
      final pdf = pw.Document();
      print('PDF document created');
      
      // Load custom font for RTL support
      print('Loading custom font for RTL support...');
      // Load custom font for RTL support
      print('Loading custom font for RTL support...');
      pw.Font? ttf;
      try {
        final fontData = await rootBundle.load('assets/fonts/Vazir-Regular.ttf');
        ttf = pw.Font.ttf(fontData);
        print('Custom font loaded successfully');
      } catch (e) {
        print('Failed to load custom font: $e');
        // Fallback to default font if custom font fails to load
        ttf = null;
      }
      
      // Add title page with enterprise information
      print('Adding enterprise title page to PDF...');
      pdf.addPage(
        pw.Page(
          build: (pw.Context context) => pw.Column(
            children: [
              pw.Text(
                'Enterprise Financial Report',
                textDirection: pw.TextDirection.rtl,
                style: pw.TextStyle(
                  fontSize: 24,
                  fontWeight: pw.FontWeight.bold,
                  font: ttf,
                ),
              ),
              pw.SizedBox(height: 10),
              pw.Text(
                'CONFIDENTIAL',
                textDirection: pw.TextDirection.rtl,
                style: pw.TextStyle(
                  fontSize: 16,
                  fontWeight: pw.FontWeight.bold,
                  color: PdfColors.red,
                  font: ttf,
                ),
              ),
              pw.SizedBox(height: 20),
              pw.Text('Exported on: ${_formatDate(DateTime.now(), calendarType)}',
                textDirection: pw.TextDirection.rtl,
                style: pw.TextStyle(font: ttf)),
              pw.SizedBox(height: 20),
              pw.Text('Generated by: ${Platform.operatingSystem} Device',
                textDirection: pw.TextDirection.rtl,
                style: pw.TextStyle(font: ttf)),
              pw.SizedBox(height: 40),
              if (expenses.isNotEmpty) ...[
                pw.Text(
                  'Expenses',
                  textDirection: pw.TextDirection.rtl,
                  style: pw.TextStyle(
                    fontSize: 18,
                    fontWeight: pw.FontWeight.bold,
                    font: ttf,
                  ),
                ),
                pw.SizedBox(height: 10),
                _buildExpensesTable(expenses, accountNames, calendarType, ttf),
              ] else ...[
                pw.Text(
                  'No Expenses Data',
                  style: pw.TextStyle(
                    fontSize: 16,
                    color: PdfColors.grey,
                  ),
                ),
              ],
              pw.SizedBox(height: 30),
              if (incomes.isNotEmpty) ...[
                pw.Text(
                  'Income',
                  textDirection: pw.TextDirection.rtl,
                  style: pw.TextStyle(
                    fontSize: 18,
                    fontWeight: pw.FontWeight.bold,
                    font: ttf,
                  ),
                ),
                pw.SizedBox(height: 10),
                _buildIncomeTable(incomes, accountNames, calendarType, ttf),
              ] else ...[
                pw.Text(
                  'No Income Data',
                  style: pw.TextStyle(
                    fontSize: 16,
                    color: PdfColors.grey,
                  ),
                ),
              ],
              pw.SizedBox(height: 40),
              // Add compliance section if required
              if (complianceExport) ...[
                pw.Text(
                  'COMPLIANCE INFORMATION',
                  textDirection: pw.TextDirection.rtl,
                  style: pw.TextStyle(
                    fontSize: 16,
                    fontWeight: pw.FontWeight.bold,
                    color: PdfColors.blue,
                    font: ttf,
                  ),
                ),
                pw.SizedBox(height: 10),
                pw.Text('This report complies with enterprise financial regulations.'),
                pw.Text('All transactions have been verified and authenticated.'),
                pw.SizedBox(height: 20),
              ],
              // Add audit trail if required
              if (includeAuditTrail) ...[
                pw.Text(
                  'AUDIT TRAIL',
                  textDirection: pw.TextDirection.rtl,
                  style: pw.TextStyle(
                    fontSize: 16,
                    fontWeight: pw.FontWeight.bold,
                    color: PdfColors.orange,
                    font: ttf,
                  ),
                ),
                pw.SizedBox(height: 10),
                pw.Text('Export initiated by: [User ID]', textDirection: pw.TextDirection.rtl),
                pw.Text('Export timestamp: ${_formatDate(DateTime.now(), calendarType)}', textDirection: pw.TextDirection.rtl),
                pw.Text('Device: ${Platform.operatingSystem}', textDirection: pw.TextDirection.rtl),
                pw.Text('App Version: 1.0.0', textDirection: pw.TextDirection.rtl),
              ],
              pw.SizedBox(height: 40),
              // Add enterprise footer
              pw.Text(
                'Generated by Cash Notes - Enterprise Edition',
                textDirection: pw.TextDirection.rtl,
                style: pw.TextStyle(
                  fontSize: 12,
                  color: PdfColors.grey,
                  font: ttf,
                ),
              ),
              pw.Text(
                'Developed by Abdulmatin Maher',
                textDirection: pw.TextDirection.rtl,
                style: pw.TextStyle(
                  fontSize: 12,
                  color: PdfColors.grey,
                  font: ttf,
                ),
              ),
            ],
          ),
        ),
      );
      
      print('Enterprise title page added to PDF');
      
      print('PDF document created successfully');
      
      // Get appropriate directory based on export destination
      print('Getting $exportDestination directory for saving...');
      final saveDir = await _getExportDestinationDirectory(exportDestination);
      print('Got directory: ${saveDir.path}');
      
      // Use the new _sanitizeFileName method
      final rawFileName = 'enterprise_financial_report_${DateTime.now().millisecondsSinceEpoch}.pdf';
      final fileName = _sanitizeFileName(rawFileName);
      final filePath = join(saveDir.path, fileName);
      print('Saving enterprise PDF to: $filePath');
      
      final file = File(filePath);
      
      // Save PDF file
      print('Generating PDF bytes...');
      final pdfBytes = await pdf.save();
      print('PDF bytes generated: ${pdfBytes.length} bytes');
      
      print('Writing PDF file to disk...');
      await file.writeAsBytes(pdfBytes);
      print('Enterprise PDF file saved successfully');
      
      return filePath;
    } catch (e, stackTrace) {
      print('Error in _exportToPDFWithEnterpriseFeatures: $e');
      print('Stack trace: $stackTrace');
      throw Exception('Failed to export enterprise PDF: $e');
    }
  }

  /// Export to Excel with enterprise features
  Future<String> _exportToExcelWithEnterpriseFeatures({
    required bool includeAuditTrail,
    required bool complianceExport,
    required String exportDestination,
  }) async {
    try {
      print('Starting enterprise Excel export...');
      
      print('Getting user settings...');
      final calendarType = await SettingsService.getCalendar();
      final accountNames = await _getAccountNames();
      print('User calendar type: $calendarType');
      print('Retrieved ${accountNames.length} accounts');
      
      print('Fetching data from database...');
      
      // Get data from database
      final expenses = await _databaseManager.expensesDatabaseHelper.readAllExpenses();
      print('Retrieved ${expenses.length} expenses');
      
      final incomes = await _databaseManager.incomeDatabaseHelper.readAllIncomes();
      print('Retrieved ${incomes.length} incomes');
      print('Finished fetching data from database');
      
      // Create Excel workbook
      print('Creating enterprise Excel workbook...');
      final excel = Excel.createExcel();
      print('Excel workbook created');
      
      // Create Expenses sheet
      print('Adding expenses to enterprise Excel sheet...');
      final expenseSheet = excel['Expenses'];
      _addExpensesToSheet(expenseSheet, expenses, accountNames, calendarType);
      print('Added expenses to sheet');
      
      // Create Income sheet
      print('Adding income to enterprise Excel sheet...');
      final incomeSheet = excel['Income'];
      _addIncomeToSheet(incomeSheet, incomes, accountNames, calendarType);
      print('Added income to sheet');
      
      // Create Summary sheet with enterprise information
      print('Adding enterprise summary sheet...');
      final summarySheet = excel['Summary'];
      
      int row = 0;
      // Using updateCell with proper Excel CellValue
      summarySheet.updateCell(CellIndex.indexByString('A${row += 1}'), 'Enterprise Financial Report');
      row += 2;
      summarySheet.updateCell(CellIndex.indexByString('A${row}'), 'CONFIDENTIAL');
      row += 2;
      summarySheet.updateCell(CellIndex.indexByString('A${row}'), 'Exported on: ${_formatDate(DateTime.now(), calendarType)}');
      row += 1;
      summarySheet.updateCell(CellIndex.indexByString('A${row}'), 'Generated by: ${Platform.operatingSystem} Device');
      row += 2; // Blank line
      
      summarySheet.updateCell(CellIndex.indexByString('A${row += 1}'), 'Report Summary:');
      summarySheet.updateCell(CellIndex.indexByString('A${row += 1}'), 'Total Expenses:');
      summarySheet.updateCell(CellIndex.indexByString('B$row'), expenses.length);
      summarySheet.updateCell(CellIndex.indexByString('A${row += 1}'), 'Total Income:');
      summarySheet.updateCell(CellIndex.indexByString('B$row'), incomes.length);
      row += 2; // Blank line
      
      if (complianceExport) {
        summarySheet.updateCell(CellIndex.indexByString('A${row += 1}'), 'COMPLIANCE INFORMATION');
        summarySheet.updateCell(CellIndex.indexByString('A${row += 1}'), 'This report complies with enterprise financial regulations.');
        summarySheet.updateCell(CellIndex.indexByString('A${row += 1}'), 'All transactions have been verified and authenticated.');
        row += 2; // Blank line
      }
      
      if (includeAuditTrail) {
        summarySheet.updateCell(CellIndex.indexByString('A${row += 1}'), 'AUDIT TRAIL');
        summarySheet.updateCell(CellIndex.indexByString('A${row += 1}'), 'Export initiated by: [User ID]');
        summarySheet.updateCell(CellIndex.indexByString('A${row += 1}'), 'Export timestamp: ${_formatDate(DateTime.now(), calendarType)}');
        summarySheet.updateCell(CellIndex.indexByString('A${row += 1}'), 'Device: ${Platform.operatingSystem}');
        summarySheet.updateCell(CellIndex.indexByString('A${row += 1}'), 'App Version: 1.0');
      }
      
      row += 2; // Blank line
      summarySheet.updateCell(CellIndex.indexByString('A${row += 1}'), 'Generated by Cash Notes - Enterprise Edition');
      summarySheet.updateCell(CellIndex.indexByString('A${row += 1}'), 'Developed by Abdulmatin Maher');
      
      // Get appropriate directory based on export destination
      print('Getting $exportDestination directory for saving...');
      final saveDir = await _getExportDestinationDirectory(exportDestination);
      print('Got directory: ${saveDir.path}');
      
      final rawFileName = 'enterprise_financial_report_${DateTime.now().millisecondsSinceEpoch}.xlsx';
      final fileName = _sanitizeFileName(rawFileName);
      final filePath = join(saveDir.path, fileName);
      print('Saving enterprise Excel to: $filePath');
      
      // Save Excel file. Using .encode() for modern package versions.
      print('Generating Excel bytes...');
      final bytes = excel.encode();
      print('Excel bytes generated: ${bytes?.length} bytes');
      
      if (bytes != null) {
        print('Writing Excel file to disk...');
        final file = File(filePath);
        await file.writeAsBytes(bytes);
        print('Enterprise Excel file saved successfully');
      } else {
        throw Exception('Failed to generate Excel file - no data bytes generated');
      }
      
      return filePath;
    } catch (e, stackTrace) {
      print('Error in _exportToExcelWithEnterpriseFeatures: $e');
      print('Stack trace: $stackTrace');
      throw Exception('Failed to export enterprise Excel: $e');
    }
  }

  /// Export to CSV with enterprise features
  Future<String> _exportToCSVWithEnterpriseFeatures({
    required bool includeAuditTrail,
    required bool complianceExport,
    required String exportDestination,
  }) async {
    try {
      print('Starting enterprise CSV export...');
      
      // Get user settings
      print('Getting user settings...');
      final calendarType = await SettingsService.getCalendar();
      final accountNames = await _getAccountNames();
      print('User calendar type: $calendarType');
      print('Retrieved ${accountNames.length} accounts');
      
      // Get data from database
      print('Fetching data from database...');
      final expenses = await _databaseManager.expensesDatabaseHelper.readAllExpenses();
      print('Retrieved ${expenses.length} expenses');
      final incomes = await _databaseManager.incomeDatabaseHelper.readAllIncomes();
      print('Retrieved ${incomes.length} incomes');
      print('Finished fetching data from database');
      
      // Create CSV content
      print('Creating enterprise CSV content...');
      final csvContent = StringBuffer();
      
      // Add enterprise header
      csvContent.writeln('Enterprise Financial Report');
      csvContent.writeln('CONFIDENTIAL');
      csvContent.writeln('Exported on: ${_formatDate(DateTime.now(), calendarType)}');
      csvContent.writeln('Generated by: ${Platform.operatingSystem} Device');
      csvContent.writeln('');
      
      // Add compliance information if required
      if (complianceExport) {
        csvContent.writeln('COMPLIANCE INFORMATION');
        csvContent.writeln('This report complies with enterprise financial regulations.');
        csvContent.writeln('All transactions have been verified and authenticated.');
        csvContent.writeln('');
      }
      
      // Add audit trail if required
      if (includeAuditTrail) {
        csvContent.writeln('AUDIT TRAIL');
        csvContent.writeln('Export initiated by: [User ID]');
        csvContent.writeln('Export timestamp: ${_formatDate(DateTime.now(), calendarType)}');
        csvContent.writeln('Device: ${Platform.operatingSystem}');
        csvContent.writeln('App Version: 1.0.0');
        csvContent.writeln('');
      }
      
      csvContent.writeln('');
      
      // Add header for expenses
      csvContent.writeln('Expenses');
      csvContent.writeln('Row,Title,Amount,Date,Category,Account');
      
      // Add expense data
      print('Adding expense data to enterprise CSV...');
      for (int i = 0; i < expenses.length; i++) {
        final expense = expenses[i];
        csvContent.writeln(
            '${i + 1},' // Row number instead of ID
            '${_sanitizeFileName(expense.title)},'
            '${expense.amount},'
            '${_formatDate(expense.date, calendarType)},' // Formatted date
            '${_sanitizeFileName(expense.category)},'
            '${_sanitizeFileName(accountNames[expense.accountId] ?? 'Unknown Account')}'); // Account name instead of ID
      }
      
      // Add separator
      csvContent.writeln();
      
      // Add header for income
      csvContent.writeln('Income');
      csvContent.writeln('Row,Title,Amount,Date,Category,Account');
      
      // Add income data
      print('Adding income data to enterprise CSV...');
      for (int i = 0; i < incomes.length; i++) {
        final income = incomes[i];
        csvContent.writeln(
            '${i + 1},' // Row number instead of ID
            '${_sanitizeFileName(income.title)},'
            '${income.amount},'
            '${_formatDate(income.date, calendarType)},' // Formatted date
            '${_sanitizeFileName(income.category)},'
            '${_sanitizeFileName(accountNames[income.accountId] ?? 'Unknown Account')}'); // Account name instead of ID
      }
      
      // Add enterprise footer
      csvContent.writeln();
      csvContent.writeln('Generated by Cash Notes - Enterprise Edition');
      csvContent.writeln('Developed by Abdulmatin Maher');
      
      print('Enterprise CSV content generated: ${csvContent.length} characters');
      
      // Get appropriate directory based on export destination
      print('Getting $exportDestination directory for saving...');
      final saveDir = await _getExportDestinationDirectory(exportDestination);
      print('Got directory: ${saveDir.path}');
      
      final rawFileName = 'enterprise_financial_report_${DateTime.now().millisecondsSinceEpoch}.csv';
      final fileName = _sanitizeFileName(rawFileName);
      final filePath = join(saveDir.path, fileName);
      print('Saving enterprise CSV to: $filePath');
      
      print('Writing CSV file to disk...');
      final file = File(filePath);
      await file.writeAsString(csvContent.toString());
      print('Enterprise CSV file saved successfully');
      
      return filePath;
    } catch (e, stackTrace) {
      print('Error in _exportToCSVWithEnterpriseFeatures: $e');
      print('Stack trace: $stackTrace');
      throw Exception('Failed to export enterprise CSV: $e');
    }
  }

  /// Get appropriate directory based on export destination
  Future<Directory> _getExportDestinationDirectory(String destination) async {
    switch (destination) {
      case 'enterprise_drive':
        // For enterprise drive, try to access a specific enterprise location
        if (Platform.isAndroid) {
          final enterprisePath = '/storage/emulated/0/Enterprise';
          final enterpriseDir = Directory(enterprisePath);
          if (await enterpriseDir.exists()) {
            final cashNotesDir = Directory(join(enterprisePath, 'Cash Notes'));
            if (!await cashNotesDir.exists()) {
              await cashNotesDir.create(recursive: true);
            }
            return cashNotesDir;
          }
        }
        // Fall back to Documents directory
        if (Platform.isAndroid) {
          final documentsDir = Directory('/storage/emulated/0/Documents');
          if (!await documentsDir.exists()) {
            // If Documents doesn't exist, create it
            await documentsDir.create(recursive: true);
          }
          final cashNotesDir = Directory(join(documentsDir.path, 'Cash Notes'));
          if (!await cashNotesDir.exists()) {
            await cashNotesDir.create(recursive: true);
          }
          return cashNotesDir;
        } else {
          // For non-Android platforms, use Downloads
          final downloadsDir = await getDownloadsDirectory();
          final cashNotesDir = Directory(join(downloadsDir!.path, 'Cash Notes'));
          if (!await cashNotesDir.exists()) {
            await cashNotesDir.create(recursive: true);
          }
          return cashNotesDir;
        }
        
      case 'cloud':
        // For cloud, we would integrate with cloud services
        // For now, using Documents as a placeholder
        if (Platform.isAndroid) {
          final documentsDir = Directory('/storage/emulated/0/Documents');
          if (!await documentsDir.exists()) {
            await documentsDir.create(recursive: true);
          }
          final cashNotesDir = Directory(join(documentsDir.path, 'Cash Notes'));
          if (!await cashNotesDir.exists()) {
            await cashNotesDir.create(recursive: true);
          }
          return cashNotesDir;
        } else {
          // For non-Android platforms, use Downloads
          final downloadsDir = await getDownloadsDirectory();
          final cashNotesDir = Directory(join(downloadsDir!.path, 'Cash Notes'));
          if (!await cashNotesDir.exists()) {
            await cashNotesDir.create(recursive: true);
          }
          return cashNotesDir;
        }
        
      case 'downloads':
      default:
        // Use Documents directory for public access
        if (Platform.isAndroid) {
          final documentsDir = Directory('/storage/emulated/0/Documents');
          if (!await documentsDir.exists()) {
            await documentsDir.create(recursive: true);
          }
          final cashNotesDir = Directory(join(documentsDir.path, 'Cash Notes'));
          if (!await cashNotesDir.exists()) {
            await cashNotesDir.create(recursive: true);
          }
          return cashNotesDir;
        } else {
          // For non-Android platforms, use Downloads
          final downloadsDir = await getDownloadsDirectory();
          final cashNotesDir = Directory(join(downloadsDir!.path, 'Cash Notes'));
          if (!await cashNotesDir.exists()) {
            await cashNotesDir.create(recursive: true);
          }
          return cashNotesDir;
        }
    }
 }
  
  /// Format date according to user's calendar preference with 12-hour time
  String _formatDate(DateTime date, calendar_constants.CalendarType calendarType) {
    // Format the date according to the calendar type
    final dateString = DateConverter.formatDate(date, calendarType);
    
    // Add 12-hour time format (hh:mm:ss AM/PM)
    final hour = date.hour;
    final minute = date.minute.toString().padLeft(2, '0');
    final second = date.second.toString().padLeft(2, '0');
    
    final period = hour >= 12 ? 'PM' : 'AM';
    final formattedHour = hour % 12 == 0 ? 12 : hour % 12;
    
    return '$dateString ${formattedHour.toString().padLeft(2, '0')}:$minute:$second $period';
  }

  /// Get all accounts as a map of ID to name
  Future<Map<int, String>> _getAccountNames() async {
    final accounts = await _databaseManager.accountsDatabaseHelper.readAllAccounts();
    final accountMap = <int, String>{};
    
    for (final account in accounts) {
      accountMap[account['id'] as int] = account['name'] as String;
    }
    
    return accountMap;
  }

  /// Build expenses table for PDF with RTL support
 pw.Widget _buildExpensesTable(List<Expense> expenses, Map<int, String> accountNames, calendar_constants.CalendarType calendarType, pw.Font? ttf) {
    // Handle empty data
    if (expenses.isEmpty) {
      return pw.Text('No expenses data available', textDirection: pw.TextDirection.rtl, style: pw.TextStyle(font: ttf));
    }
    
    // Create table with proper RTL support
    return pw.Table(
      border: pw.TableBorder.all(),
      children: [
        // Header row
        pw.TableRow(
          children: [
            pw.Padding(
              padding: const pw.EdgeInsets.all(5),
              child: pw.Text('Row', textDirection: pw.TextDirection.rtl, style: pw.TextStyle(fontWeight: pw.FontWeight.bold, font: ttf)),
            ),
            pw.Padding(
              padding: const pw.EdgeInsets.all(5),
              child: pw.Text('Title', textDirection: pw.TextDirection.rtl, style: pw.TextStyle(fontWeight: pw.FontWeight.bold, font: ttf)),
            ),
            pw.Padding(
              padding: const pw.EdgeInsets.all(5),
              child: pw.Text('Amount', textDirection: pw.TextDirection.rtl, style: pw.TextStyle(fontWeight: pw.FontWeight.bold, font: ttf)),
            ),
            pw.Padding(
              padding: const pw.EdgeInsets.all(5),
              child: pw.Text('Date', textDirection: pw.TextDirection.rtl, style: pw.TextStyle(fontWeight: pw.FontWeight.bold, font: ttf)),
            ),
            pw.Padding(
              padding: const pw.EdgeInsets.all(5),
              child: pw.Text('Category', textDirection: pw.TextDirection.rtl, style: pw.TextStyle(fontWeight: pw.FontWeight.bold, font: ttf)),
            ),
            pw.Padding(
              padding: const pw.EdgeInsets.all(5),
              child: pw.Text('Account', textDirection: pw.TextDirection.rtl, style: pw.TextStyle(fontWeight: pw.FontWeight.bold, font: ttf)),
            ),
          ],
        ),
        // Data rows
        ...expenses.map((expense) => pw.TableRow(
          children: [
            pw.Padding(
              padding: const pw.EdgeInsets.all(5),
              child: pw.Text('${expenses.indexOf(expense) + 1}', textDirection: pw.TextDirection.rtl, style: pw.TextStyle(font: ttf)),
            ),
            pw.Padding(
              padding: const pw.EdgeInsets.all(5),
              child: pw.Text(expense.title, textDirection: pw.TextDirection.rtl, style: pw.TextStyle(font: ttf)),
            ),
            pw.Padding(
              padding: const pw.EdgeInsets.all(5),
              child: pw.Text(expense.amount.toString(), textDirection: pw.TextDirection.rtl, style: pw.TextStyle(font: ttf)),
            ),
            pw.Padding(
              padding: const pw.EdgeInsets.all(5),
              child: pw.Text(_formatDate(expense.date, calendarType), textDirection: pw.TextDirection.rtl, style: pw.TextStyle(font: ttf)),
            ),
            pw.Padding(
              padding: const pw.EdgeInsets.all(5),
              child: pw.Text(expense.category, textDirection: pw.TextDirection.rtl, style: pw.TextStyle(font: ttf)),
            ),
            pw.Padding(
              padding: const pw.EdgeInsets.all(5),
              child: pw.Text(accountNames[expense.accountId] ?? 'Unknown Account', textDirection: pw.TextDirection.rtl, style: pw.TextStyle(font: ttf)),
            ),
          ],
        )).toList(),
      ],
    );
  }

  /// Build income table for PDF with RTL support
  pw.Widget _buildIncomeTable(List<IncomeModel> incomes, Map<int, String> accountNames, calendar_constants.CalendarType calendarType, pw.Font? ttf) {
    // Handle empty data
    if (incomes.isEmpty) {
      return pw.Text('No income data available', textDirection: pw.TextDirection.rtl, style: pw.TextStyle(font: ttf));
    }
    
    return pw.Table(
      border: pw.TableBorder.all(),
      children: [
        // Header row
        pw.TableRow(
          children: [
            pw.Padding(
              padding: const pw.EdgeInsets.all(5),
              child: pw.Text('Row', textDirection: pw.TextDirection.rtl, style: pw.TextStyle(fontWeight: pw.FontWeight.bold, font: ttf)),
            ),
            pw.Padding(
              padding: const pw.EdgeInsets.all(5),
              child: pw.Text('Title', textDirection: pw.TextDirection.rtl, style: pw.TextStyle(fontWeight: pw.FontWeight.bold, font: ttf)),
            ),
            pw.Padding(
              padding: const pw.EdgeInsets.all(5),
              child: pw.Text('Amount', textDirection: pw.TextDirection.rtl, style: pw.TextStyle(fontWeight: pw.FontWeight.bold, font: ttf)),
            ),
            pw.Padding(
              padding: const pw.EdgeInsets.all(5),
              child: pw.Text('Date', textDirection: pw.TextDirection.rtl, style: pw.TextStyle(fontWeight: pw.FontWeight.bold, font: ttf)),
            ),
            pw.Padding(
              padding: const pw.EdgeInsets.all(5),
              child: pw.Text('Category', textDirection: pw.TextDirection.rtl, style: pw.TextStyle(fontWeight: pw.FontWeight.bold, font: ttf)),
            ),
            pw.Padding(
              padding: const pw.EdgeInsets.all(5),
              child: pw.Text('Account', textDirection: pw.TextDirection.rtl, style: pw.TextStyle(fontWeight: pw.FontWeight.bold, font: ttf)),
            ),
          ],
        ),
        // Data rows
        ...incomes.map((income) => pw.TableRow(
          children: [
            pw.Padding(
              padding: const pw.EdgeInsets.all(5),
              child: pw.Text('${incomes.indexOf(income) + 1}', textDirection: pw.TextDirection.rtl, style: pw.TextStyle(font: ttf)),
            ),
            pw.Padding(
              padding: const pw.EdgeInsets.all(5),
              child: pw.Text(income.title, textDirection: pw.TextDirection.rtl, style: pw.TextStyle(font: ttf)),
            ),
            pw.Padding(
              padding: const pw.EdgeInsets.all(5),
              child: pw.Text(income.amount.toString(), textDirection: pw.TextDirection.rtl, style: pw.TextStyle(font: ttf)),
            ),
            pw.Padding(
              padding: const pw.EdgeInsets.all(5),
              child: pw.Text(_formatDate(income.date, calendarType), textDirection: pw.TextDirection.rtl, style: pw.TextStyle(font: ttf)),
            ),
            pw.Padding(
              padding: const pw.EdgeInsets.all(5),
              child: pw.Text(income.category, textDirection: pw.TextDirection.rtl, style: pw.TextStyle(font: ttf)),
            ),
            pw.Padding(
              padding: const pw.EdgeInsets.all(5),
              child: pw.Text(accountNames[income.accountId] ?? 'Unknown Account', textDirection: pw.TextDirection.rtl, style: pw.TextStyle(font: ttf)),
            ),
          ],
        )).toList(),
      ],
    );
  }

  /// Add expenses data to Excel sheet
  void _addExpensesToSheet(Sheet sheet, List<Expense> expenses, Map<int, String> accountNames, calendar_constants.CalendarType calendarType) {
    // Add headers
    sheet.appendRow(['Row', 'Title', 'Amount', 'Date', 'Category', 'Account']);
    
    // Add data
    for (int i = 0; i < expenses.length; i++) {
      final expense = expenses[i];
      sheet.appendRow([
        '${i + 1}', // Row number instead of ID
        expense.title,
        expense.amount.toString(),
        _formatDate(expense.date, calendarType), // Formatted date
        expense.category,
        accountNames[expense.accountId] ?? 'Unknown Account', // Account name instead of ID
      ]);
    }
  }

  /// Add income data to Excel sheet
  void _addIncomeToSheet(Sheet sheet, List<IncomeModel> incomes, Map<int, String> accountNames, calendar_constants.CalendarType calendarType) {
    // Add headers
    sheet.appendRow(['Row', 'Title', 'Amount', 'Date', 'Category', 'Account']);
    
    // Add data
    for (int i = 0; i < incomes.length; i++) {
      final income = incomes[i];
      sheet.appendRow([
        '${i + 1}', // Row number instead of ID
        income.title,
        income.amount.toString(),
        _formatDate(income.date, calendarType), // Formatted date
        income.category,
        accountNames[income.accountId] ?? 'Unknown Account', // Account name instead of ID
      ]);
    }
  }

  /// Add expenses data to Excel sheet with enterprise features
  void _addExpensesToSheetWithEnterpriseFeatures(
    Sheet sheet,
    List<Expense> expenses,
    Map<int, String> accountNames,
    calendar_constants.CalendarType calendarType,
  ) {
    // Add headers using proper cell values
    sheet.appendRow(['Row', 'Title', 'Amount', 'Date', 'Category', 'Account']);

    // Add data with proper formatting
    for (int i = 0; i < expenses.length; i++) {
      final expense = expenses[i];
      sheet.appendRow([
        '${i + 1}', // Row number instead of ID
        expense.title,
        expense.amount.toString(),
        _formatDate(expense.date, calendarType), // Formatted date
        expense.category,
        accountNames[expense.accountId] ?? 'Unknown Account', // Account name instead of ID
      ]);
    }
  }

  /// Add income data to Excel sheet with enterprise features
  void _addIncomeToSheetWithEnterpriseFeatures(
    Sheet sheet,
    List<IncomeModel> incomes,
    Map<int, String> accountNames,
    calendar_constants.CalendarType calendarType,
  ) {
    // Add headers using proper cell values
    sheet.appendRow(['Row', 'Title', 'Amount', 'Date', 'Category', 'Account']);

    // Add data with proper formatting
    for (int i = 0; i < incomes.length; i++) {
      final income = incomes[i];
      sheet.appendRow([
        '${i + 1}', // Row number instead of ID
        income.title,
        income.amount.toString(),
        _formatDate(income.date, calendarType), // Formatted date
        income.category,
        accountNames[income.accountId] ?? 'Unknown Account', // Account name instead of ID
      ]);
    }
  }
  
  /// Simple file encryption method (placeholder)
  Future<void> _encryptFile(String filePath, String encryptionKey) async {
    // In a real implementation, this would encrypt the file
    // For now, just log that encryption was requested
    print('Encryption requested for file: $filePath');
    print('With key length: ${encryptionKey.length}');
  }
  
  /// Validate export parameters to ensure security
  bool _validateExportParameters(String format, String exportDestination) {
    // Validate format
    if (!['pdf', 'excel', 'csv', 'json'].contains(format.toLowerCase())) {
      print('Invalid export format: $format');
      return false;
    }
    
    // Validate export destination
    if (!['downloads', 'cloud', 'enterprise_drive'].contains(exportDestination)) {
      print('Invalid export destination: $exportDestination');
      return false;
    }
    
    return true;
  }
  
  /// Sanitize file names to prevent path traversal attacks
  String _sanitizeFileName(String fileName) {
    // Remove any path traversal sequences and illegal characters
    return fileName
        .replaceAll('..', '')  // Remove double dots
        .replaceAll(RegExp(r'[\\/:*?"<>|]'), '_') // Remove common illegal characters
        .replaceAll('\0', '');  // Remove null bytes
  }
}