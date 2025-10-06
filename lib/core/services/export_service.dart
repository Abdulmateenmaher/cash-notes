import 'dart:io' show Platform, Directory, File;
import 'dart:typed_data';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:excel/excel.dart';
import 'package:permission_handler/permission_handler.dart';
import '../database/database_manager.dart';
import '../../features/expenses/domain/entities/expense.dart';
import '../../features/income/data/models/income_model.dart';
import '../../features/accounts/data/models/account_model.dart';
import '../constants/calendars.dart';
import '../utils/date_converter.dart';
import 'permission_service.dart';
import 'settings_service.dart';

class ExportService {
  late final DatabaseManager _databaseManager;

  ExportService() {
    _databaseManager = DatabaseManager();
  }

  /// Get an accessible directory for saving exported files
  Future<Directory> _getAccessibleDirectory() async {
    Directory? saveDir;
    
    try {
      // Try to get the external storage directory (Documents)
      try {
        // For Android, try to access the public Documents directory directly
        if (Platform.isAndroid) {
          // Try the standard Documents path
          final documentsPath = '/storage/emulated/0/Documents';
          final documentsDir = Directory(documentsPath);
          if (await documentsDir.exists()) {
            saveDir = Directory(_sanitizePath(join(documentsPath, 'Cash Notes')));
          } else {
            // If that doesn't work, try alternative paths
            final altPath = '/sdcard/Documents';
            final altDir = Directory(altPath);
            if (await altDir.exists()) {
              saveDir = Directory(_sanitizePath(join(altPath, 'Cash Notes')));
            }
          }
        } else {
          // For other platforms, use the standard approach
          final documentsDir = await getApplicationDocumentsDirectory();
          final parentDir = documentsDir.parent;
          if (parentDir != null) {
            saveDir = Directory(_sanitizePath(join(parentDir.path, 'Documents', 'Cash Notes')));
          }
        }
      } catch (e) {
        print('Error getting public Documents directory: $e');
      }
      
      // If Documents directory is not available, try Downloads directory
      if (saveDir == null) {
        try {
          saveDir = await getDownloadsDirectory();
          if (saveDir != null) {
            saveDir = Directory(_sanitizePath(join(saveDir.path, 'Cash Notes')));
          }
        } catch (e) {
          print('Error getting Downloads directory: $e');
        }
      }
      
      // If still not available, fall back to application documents
      if (saveDir == null) {
        final documentsDir = await getApplicationDocumentsDirectory();
        saveDir = Directory(_sanitizePath(join(documentsDir.path, 'Cash Notes')));
      }
      
      // Create the directory if it doesn't exist
      if (!await saveDir.exists()) {
        await saveDir.create(recursive: true);
      }
      
      print('Export directory: ${saveDir.path}');
    } catch (e) {
      print('Error creating Cash Notes directory: $e');
      // Final fallback to application documents directory
      saveDir = await getApplicationDocumentsDirectory();
    }
    
    return saveDir;
  }
  
  /// Sanitize path to prevent path traversal attacks
  String _sanitizePath(String path) {
    return path
        .replaceAll('..', '')  // Remove double dots
        .replaceAll('/../', '/')  // Remove directory traversal in middle
        .replaceAll('/./', '/')   // Remove current directory references
        .replaceAll('\0', '');    // Remove null bytes
  }

  /// Get user's selected calendar type
  Future<CalendarType> _getUserCalendarType() async {
    return await SettingsService.getCalendar();
  }

  /// Get all accounts as a map of ID to name
  Future<Map<int, String>> _getAccountNames() async {
    final accounts = await _databaseManager.accountsDatabaseHelper.readAllAccounts();
    final accountMap = <int, String>{};
    
    for (final account in accounts) {
      final accountModel = AccountModel.fromMap(account);
      accountMap[accountModel.id ?? 0] = accountModel.name;
    }
    
    return accountMap;
  }

  /// Format date according to user's calendar preference with 12-hour time
  String _formatDate(DateTime date, CalendarType calendarType) {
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

  /// Export expenses and income data to PDF
  Future<String> exportToPDF() async {
    try {
      print('Starting PDF export...');
      
      // Request storage permission
      final hasPermission = await PermissionService.requestStoragePermission();
      print('Storage permission granted: $hasPermission');
      
      if (!hasPermission) {
        throw Exception('Storage permission is required to export files. Please grant permission in app settings.');
      }
      
      // Get user settings
      print('Getting user settings...');
      final calendarType = await _getUserCalendarType();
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
      print('Creating PDF document...');
      final pdf = pw.Document();
      print('PDF document created');
      
      // Add title page
      print('Adding title page to PDF...');
      pdf.addPage(
        pw.Page(
          build: (pw.Context context) => pw.Column(
            children: [
              pw.Text(
                'Financial Report',
                style: pw.TextStyle(
                  fontSize: 24,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              pw.SizedBox(height: 20),
              pw.Text('Exported on: ${_formatDate(DateTime.now(), calendarType)}'),
              pw.SizedBox(height: 40),
              if (expenses.isNotEmpty) ...[
                pw.Text(
                  'Expenses',
                  style: pw.TextStyle(
                    fontSize: 18,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                pw.SizedBox(height: 10),
                _buildExpensesTable(expenses, accountNames, calendarType),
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
                  style: pw.TextStyle(
                    fontSize: 18,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                pw.SizedBox(height: 10),
                _buildIncomeTable(incomes, accountNames, calendarType),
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
              // Add developer information
              pw.Text(
                'Generated by Cash Notes',
                style: pw.TextStyle(
                  fontSize: 12,
                  color: PdfColors.grey,
                ),
              ),
              pw.Text(
                'Developed by Abdulmatin Maher',
                style: pw.TextStyle(
                  fontSize: 12,
                  color: PdfColors.grey,
                ),
              ),
            ],
          ),
        ),
      );
      
      print('Title page added to PDF');
      
      print('PDF document created successfully');
      
      // Get accessible directory for saving
      print('Getting accessible directory for saving...');
      final saveDir = await _getAccessibleDirectory();
      print('Got accessible directory: ${saveDir.path}');
      
      final fileName = 'financial_report_${DateTime.now().millisecondsSinceEpoch}.pdf';
      final filePath = join(saveDir.path, fileName);
      print('Saving PDF to: $filePath');
      
      final file = File(filePath);
      
      // Save PDF file
      print('Generating PDF bytes...');
      final pdfBytes = await pdf.save();
      print('PDF bytes generated: ${pdfBytes.length} bytes');
      
      print('Writing PDF file to disk...');
      await file.writeAsBytes(pdfBytes);
      print('PDF file saved successfully');
      
      return filePath;
    } catch (e, stackTrace) {
      print('Error in exportToPDF: $e');
      print('Stack trace: $stackTrace');
      throw Exception('Failed to export PDF: $e');
    }
  }

  /// Export expenses and income data to Excel
  Future<String> exportToExcel() async {
    try {
      print('Starting Excel export...');
      
      // Request storage permission
      final hasPermission = await PermissionService.requestStoragePermission();
      print('Storage permission granted: $hasPermission');
      
      if (!hasPermission) {
        throw Exception('Storage permission is required to export files. Please grant permission in app settings.');
      }
      
      print('Getting user settings...');
      final calendarType = await _getUserCalendarType();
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
      print('Creating Excel workbook...');
      final excel = Excel.createExcel();
      print('Excel workbook created');
      
      // Create Expenses sheet
      print('Adding expenses to Excel sheet...');
      final expenseSheet = excel['Expenses'];
      _addExpensesToSheet(expenseSheet, expenses, accountNames, calendarType);
      print('Added expenses to sheet');
      
      // Create Income sheet
      print('Adding income to Excel sheet...');
      final incomeSheet = excel['Income'];
      _addIncomeToSheet(incomeSheet, incomes, accountNames, calendarType);
      print('Added income to sheet');
      
      // Add a summary sheet with developer information
      print('Adding summary sheet...');
      final summarySheet = excel['Summary'];
      summarySheet.appendRow(['Financial Report Summary']);
      summarySheet.appendRow([]);
      summarySheet.appendRow(['Report Generated On:', _formatDate(DateTime.now(), calendarType)]);
      summarySheet.appendRow([]);
      summarySheet.appendRow(['Total Expenses:', expenses.length.toString()]);
      summarySheet.appendRow(['Total Income:', incomes.length.toString()]);
      summarySheet.appendRow([]);
      summarySheet.appendRow(['', 'Generated by Cash Notes']);
      summarySheet.appendRow(['', 'Developed by Abdulmatin Maher']);
      
      // Get accessible directory for saving
      print('Getting accessible directory for saving...');
      final saveDir = await _getAccessibleDirectory();
      print('Got accessible directory: ${saveDir.path}');
      
      final fileName = 'financial_report_${DateTime.now().millisecondsSinceEpoch}.xlsx';
      final filePath = join(saveDir.path, fileName);
      print('Saving Excel to: $filePath');
      
      // Save Excel file
      print('Generating Excel bytes...');
      final bytes = excel.save();
      print('Excel bytes generated: ${bytes?.length} bytes');
      
      if (bytes != null) {
        print('Writing Excel file to disk...');
        final file = File(filePath);
        await file.writeAsBytes(bytes);
        print('Excel file saved successfully');
      } else {
        throw Exception('Failed to generate Excel file - no data bytes generated');
      }
      
      return filePath;
    } catch (e, stackTrace) {
      print('Error in exportToExcel: $e');
      print('Stack trace: $stackTrace');
      throw Exception('Failed to export Excel: $e');
    }
  }

  /// Export data to CSV format
  Future<String> exportToCSV() async {
    try {
      print('Starting CSV export...');
      
      // Request storage permission
      final hasPermission = await PermissionService.requestStoragePermission();
      print('Storage permission granted: $hasPermission');
      
      if (!hasPermission) {
        throw Exception('Storage permission is required to export files. Please grant permission in app settings.');
      }
      
      // Get user settings
      print('Getting user settings...');
      final calendarType = await _getUserCalendarType();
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
      print('Creating CSV content...');
      final csvContent = StringBuffer();
      
      // Add header for expenses
      csvContent.writeln('Expenses');
      csvContent.writeln('Row,Title,Amount,Date,Category,Account');
      
      // Add expense data
      print('Adding expense data to CSV...');
      for (int i = 0; i < expenses.length; i++) {
        final expense = expenses[i];
        csvContent.writeln(
            '${i + 1},' // Row number instead of ID
            '${expense.title},'
            '${expense.amount},'
            '${_formatDate(expense.date, calendarType)},' // Formatted date
            '${expense.category},'
            '${accountNames[expense.accountId] ?? 'Unknown Account'}'); // Account name instead of ID
      }
      
      // Add separator
      csvContent.writeln();
      
      // Add header for income
      csvContent.writeln('Income');
      csvContent.writeln('Row,Title,Amount,Date,Category,Account');
      
      // Add income data
      print('Adding income data to CSV...');
      for (int i = 0; i < incomes.length; i++) {
        final income = incomes[i];
        csvContent.writeln(
            '${i + 1},' // Row number instead of ID
            '${income.title},'
            '${income.amount},'
            '${_formatDate(income.date, calendarType)},' // Formatted date
            '${income.category},'
            '${accountNames[income.accountId] ?? 'Unknown Account'}'); // Account name instead of ID
      }
      
      // Add developer information
      csvContent.writeln();
      csvContent.writeln('Generated by Cash Notes');
      csvContent.writeln('Developed by Abdulmatin Maher');
      
      print('CSV content generated: ${csvContent.length} characters');
      
      // Get accessible directory for saving
      print('Getting accessible directory for saving...');
      final saveDir = await _getAccessibleDirectory();
      print('Got accessible directory: ${saveDir.path}');
      
      final fileName = 'financial_report_${DateTime.now().millisecondsSinceEpoch}.csv';
      final filePath = join(saveDir.path, fileName);
      print('Saving CSV to: $filePath');
      
      print('Writing CSV file to disk...');
      final file = File(filePath);
      await file.writeAsString(csvContent.toString());
      print('CSV file saved successfully');
      
      return filePath;
    } catch (e, stackTrace) {
      print('Error in exportToCSV: $e');
      print('Stack trace: $stackTrace');
      throw Exception('Failed to export CSV: $e');
    }
  }

  /// Build expenses table for PDF
  pw.Widget _buildExpensesTable(List<Expense> expenses, Map<int, String> accountNames, CalendarType calendarType) {
    // Handle empty data
    if (expenses.isEmpty) {
      return pw.Text('No expenses data available');
    }
    
    return pw.Table.fromTextArray(
      headers: ['Row', 'Title', 'Amount', 'Date', 'Category', 'Account'],
      data: List<List<String>>.generate(
        expenses.length,
        (index) => [
          '${index + 1}', // Row number instead of ID
          expenses[index].title,
          expenses[index].amount.toString(),
          _formatDate(expenses[index].date, calendarType), // Formatted date
          expenses[index].category,
          accountNames[expenses[index].accountId] ?? 'Unknown Account', // Account name instead of ID
        ],
      ),
      border: null,
      headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold),
      headerDecoration: pw.BoxDecoration(
        borderRadius: pw.BorderRadius.all(pw.Radius.circular(2)),
        color: PdfColors.grey300,
      ),
      cellAlignment: pw.Alignment.centerLeft,
    );
  }

  /// Build income table for PDF
  pw.Widget _buildIncomeTable(List<IncomeModel> incomes, Map<int, String> accountNames, CalendarType calendarType) {
    // Handle empty data
    if (incomes.isEmpty) {
      return pw.Text('No income data available');
    }
    
    return pw.Table.fromTextArray(
      headers: ['Row', 'Title', 'Amount', 'Date', 'Category', 'Account'],
      data: List<List<String>>.generate(
        incomes.length,
        (index) => [
          '${index + 1}', // Row number instead of ID
          incomes[index].title,
          incomes[index].amount.toString(),
          _formatDate(incomes[index].date, calendarType), // Formatted date
          incomes[index].category,
          accountNames[incomes[index].accountId] ?? 'Unknown Account', // Account name instead of ID
        ],
      ),
      border: null,
      headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold),
      headerDecoration: pw.BoxDecoration(
        borderRadius: pw.BorderRadius.all(pw.Radius.circular(2)),
        color: PdfColors.grey300,
      ),
      cellAlignment: pw.Alignment.centerLeft,
    );
  }

  /// Add expenses data to Excel sheet
  void _addExpensesToSheet(Sheet sheet, List<Expense> expenses, Map<int, String> accountNames, CalendarType calendarType) {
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
  void _addIncomeToSheet(Sheet sheet, List<IncomeModel> incomes, Map<int, String> accountNames, CalendarType calendarType) {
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
}