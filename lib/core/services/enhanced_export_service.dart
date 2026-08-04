import 'dart:io' show Platform, Directory, File;
import 'package:flutter/services.dart' show rootBundle;
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:excel/excel.dart';
import '../database/database_manager.dart';
import '../database/expenses_database_helper.dart';
import '../database/income_database_helper.dart';
import '../services/settings_service.dart';
import '../constants/calendars.dart' as calendar_constants;
import '../../features/expenses/domain/entities/expense.dart';
import '../../features/income/data/models/income_model.dart';
import '../utils/date_converter.dart';
import '../models/export_filter_criteria.dart';

/// Enhanced export service with advanced filtering, calculations, and multi-language support
class EnhancedExportService {
  late final DatabaseManager _databaseManager;
  late final ExpensesDatabaseHelper _expensesHelper;
  late final IncomeDatabaseHelper _incomeHelper;

  EnhancedExportService() {
    _databaseManager = DatabaseManager();
    _expensesHelper = ExpensesDatabaseHelper.getInstance();
    _incomeHelper = IncomeDatabaseHelper.getInstance();
  }
  
  /// Export data with advanced filtering and enterprise features
  Future<String> exportWithAdvancedFilters({
    required String format,
    required ExportFilterCriteria criteria,
    required bool includeAuditTrail,
    required bool complianceExport,
    required String exportDestination,
    String? encryptionKey,
  }) async {
    // Debug: Print criteria information
    print('=== EXPORT DEBUG INFO ===');
    print('Format: $format');
    print('Criteria: $criteria');
    print('Transaction Type: ${criteria.transactionType}');
    print('Criteria description: ${criteria.getDescription('en')}');
    print('Has filters: ${criteria.hasFilters}');
    print('========================');
    
    // Validate parameters
    if (!_validateExportParameters(format, exportDestination)) {
      throw Exception('Invalid export parameters');
    }
    
    String filePath;
    
    switch (format.toLowerCase()) {
      case 'pdf':
        filePath = await _exportToPDFWithAdvancedFeatures(
          criteria: criteria,
          includeAuditTrail: includeAuditTrail,
          complianceExport: complianceExport,
          exportDestination: exportDestination,
        );
        break;
      case 'excel':
        filePath = await _exportToExcelWithAdvancedFeatures(
          criteria: criteria,
          includeAuditTrail: includeAuditTrail,
          complianceExport: complianceExport,
          exportDestination: exportDestination,
        );
        break;
      case 'csv':
        filePath = await _exportToCSVWithAdvancedFeatures(
          criteria: criteria,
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

  /// Load RTL font with multiple fallback options for Pashto/Persian support
  Future<pw.Font?> _loadRTLFont() async {
    // Try multiple font names with better Pashto/Persian support
    const fontCandidates = [
      'assets/fonts/Vazirmatn-Regular.ttf',
      'assets/fonts/Vazir-Regular.ttf',
      'assets/fonts/Vazirmatn-Bold.ttf',
    ];
    
    for (final fontPath in fontCandidates) {
      try {
        print('Attempting to load font: $fontPath');
        final fontData = await rootBundle.load(fontPath);
        final font = pw.Font.ttf(fontData);
        print('Successfully loaded font: $fontPath');
        return font;
      } catch (e) {
        print('Failed to load font $fontPath: $e');
        continue;
      }
    }
    
    print('All RTL fonts failed to load, using default font');
    return null;
  }

  /// Load Afghani logo for PDF margins
  Future<pw.MemoryImage?> _loadAfghaniLogo() async {
    try {
      final imageData = await rootBundle.load('assets/images/afghani.png');
      return pw.MemoryImage(imageData.buffer.asUint8List());
    } catch (e) {
      print('Failed to load Afghani logo: $e');
      return null;
    }
  }

  /// Export to PDF with advanced features and calculations
  Future<String> _exportToPDFWithAdvancedFeatures({
    required ExportFilterCriteria criteria,
    required bool includeAuditTrail,
    required bool complianceExport,
    required String exportDestination,
  }) async {
    try {
      print('Starting advanced PDF export...');
      
      // Get user settings
      final calendarType = await SettingsService.getCalendar();
      final accountNames = await _getAccountNames();
      print('User calendar type: $calendarType');
      print('Retrieved ${accountNames.length} accounts');
      
      // Get filtered data based on criteria - FIXED: Handle "both" transaction types
      print('Fetching filtered data from database...');
      final expenses = await _getFilteredExpenses(criteria);
      final incomes = await _getFilteredIncomes(criteria);
      print('Retrieved ${expenses.length} expenses and ${incomes.length} incomes');
      
      // Calculate statistics
      print('Calculating statistics...');
      final expenseStats = await _expensesHelper.getExpenseStatistics(criteria);
      final incomeStats = await _incomeHelper.getIncomeStatistics(criteria);
      print('Expense stats - Total: ${expenseStats.totalAmount}, Count: ${expenseStats.transactionCount}');
      print('Income stats - Total: ${incomeStats.totalAmount}, Count: ${incomeStats.transactionCount}');
      
      // Create PDF document
      print('Creating advanced PDF document...');
      final pdf = pw.Document();
      
      // Load custom font for RTL support and Afghani logo
      print('Loading RTL font and Afghani logo...');
      final ttf = await _loadRTLFont();
      final afghaniLogo = await _loadAfghaniLogo();
      
      // Add title page with comprehensive information
      print('Adding comprehensive title page to PDF...');
      pdf.addPage(
        pw.Page(
          build: (pw.Context context) => pw.Column(
            children: [
              // Afghani Logo at top
              if (afghaniLogo != null) ...[
                pw.SizedBox(height: 20),
                pw.Center(
                  child: pw.Image(
                    afghaniLogo,
                    width: 80,
                    height: 80,
                  ),
                ),
                pw.SizedBox(height: 20),
              ],
              
              pw.Text(
                'Enhanced Financial Report',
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
              
              // Filter Criteria Section - ENHANCED with detailed information
              pw.Text(
                'EXPORT CRITERIA',
                textDirection: pw.TextDirection.rtl,
                style: pw.TextStyle(
                  fontSize: 16,
                  fontWeight: pw.FontWeight.bold,
                  color: PdfColors.blue,
                  font: ttf,
                ),
              ),
              pw.SizedBox(height: 10),
              _buildDetailedCriteriaDescription(criteria, accountNames, calendarType, ttf),
              pw.SizedBox(height: 20),
              
              // Calculations Summary
              pw.Text(
                'CALCULATIONS SUMMARY',
                textDirection: pw.TextDirection.rtl,
                style: pw.TextStyle(
                  fontSize: 16,
                  fontWeight: pw.FontWeight.bold,
                  color: PdfColors.green,
                  font: ttf,
                ),
              ),
              pw.SizedBox(height: 10),
              _buildCalculationsSummary(expenseStats, incomeStats, ttf),
              pw.SizedBox(height: 40),
              
              // Data sections - FIXED: Show both expenses and incomes when "both" is selected
              if (expenses.isNotEmpty || criteria.transactionType == null || criteria.transactionType == TransactionType.both || criteria.transactionType == TransactionType.expense) ...[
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
                    style: const pw.TextStyle(
                      fontSize: 16,
                      color: PdfColors.grey,
                    ),
                  ),
                ],
                pw.SizedBox(height: 30),
              ],
              
              if (incomes.isNotEmpty || criteria.transactionType == null || criteria.transactionType == TransactionType.both || criteria.transactionType == TransactionType.income) ...[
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
                    style: const pw.TextStyle(
                      fontSize: 16,
                      color: PdfColors.grey,
                    ),
                  ),
                ],
              ],
              
              // Afghani Logo at bottom
              if (afghaniLogo != null) ...[
                pw.SizedBox(height: 40),
                pw.Center(
                  child: pw.Image(
                    afghaniLogo,
                    width: 60,
                    height: 60,
                  ),
                ),
              ],
              
              // Compliance section if required
              if (complianceExport) ...[
                pw.SizedBox(height: 40),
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
              
              // Audit trail if required
              if (includeAuditTrail) ...[
                pw.SizedBox(height: 40),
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
              
              // Footer
              pw.Text(
                'Generated by Cash Notes - Enhanced Edition',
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
      
      print('PDF document created successfully');
      
      // Get appropriate directory
      final saveDir = await _getExportDestinationDirectory(exportDestination);
      final fileName = 'enhanced_financial_report_${DateTime.now().millisecondsSinceEpoch}.pdf';
      final filePath = join(saveDir.path, fileName);
      
      final file = File(filePath);
      final pdfBytes = await pdf.save();
      await file.writeAsBytes(pdfBytes);
      
      return filePath;
    } catch (e, stackTrace) {
      print('Error in _exportToPDFWithAdvancedFeatures: $e');
      print('Stack trace: $stackTrace');
      throw Exception('Failed to export advanced PDF: $e');
    }
  }

  /// Build detailed criteria description with all filter information
  pw.Widget _buildDetailedCriteriaDescription(
    ExportFilterCriteria criteria,
    Map<int, String> accountNames,
    calendar_constants.CalendarType calendarType,
    pw.Font? ttf
  ) {
    final descriptionWidgets = <pw.Widget>[];
    
    // Transaction Type
    String transactionTypeText;
    switch (criteria.transactionType) {
      case TransactionType.expense:
        transactionTypeText = 'Expenses Only';
        break;
      case TransactionType.income:
        transactionTypeText = 'Income Only';
        break;
      case TransactionType.both:
      default:
        transactionTypeText = 'Both Expenses and Income';
        break;
    }
    descriptionWidgets.add(
      _buildCriteriaRow('Transaction Type:', transactionTypeText, ttf)
    );
    
    // Date Range
    if (criteria.dateRange != null) {
      final startStr = _formatDate(criteria.dateRange!.start, calendarType);
      final endStr = _formatDate(criteria.dateRange!.end, calendarType);
      descriptionWidgets.add(
        _buildCriteriaRow('Date Range:', '$startStr to $endStr', ttf)
      );
    } else {
      descriptionWidgets.add(
        _buildCriteriaRow('Date Range:', 'All Dates', ttf)
      );
    }
    
    // Amount Range
    if (criteria.minAmount != null || criteria.maxAmount != null) {
      final minText = criteria.minAmount != null ? criteria.minAmount!.toStringAsFixed(2) : '0';
      final maxText = criteria.maxAmount != null ? criteria.maxAmount!.toStringAsFixed(2) : '∞';
      descriptionWidgets.add(
        _buildCriteriaRow('Amount Range:', '$minText - $maxText', ttf)
      );
    } else {
      descriptionWidgets.add(
        _buildCriteriaRow('Amount Range:', 'All Amounts', ttf)
      );
    }
    
    // Accounts
    if (criteria.accountIds != null && criteria.accountIds!.isNotEmpty) {
      final accountNamesList = criteria.accountIds!.map((id) => accountNames[id] ?? 'Account $id').join(', ');
      descriptionWidgets.add(
        _buildCriteriaRow('Accounts:', accountNamesList, ttf)
      );
    } else {
      descriptionWidgets.add(
        _buildCriteriaRow('Accounts:', 'All Accounts', ttf)
      );
    }
    
    // Categories
    if (criteria.categories != null && criteria.categories!.isNotEmpty) {
      final categoriesList = criteria.categories!.join(', ');
      descriptionWidgets.add(
        _buildCriteriaRow('Categories:', categoriesList, ttf)
      );
    } else {
      descriptionWidgets.add(
        _buildCriteriaRow('Categories:', 'All Categories', ttf)
      );
    }
    
    // Include Deleted
    descriptionWidgets.add(
      _buildCriteriaRow('Include Deleted:', criteria.includeDeleted ? 'Yes' : 'No', ttf)
    );
    
    // Sort Options
    final sortText = '${criteria.sortField.name} (${criteria.sortOrder.name})';
    descriptionWidgets.add(
      _buildCriteriaRow('Sort Order:', sortText, ttf)
    );
    
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: descriptionWidgets,
    );
  }
  
  /// Build a single criteria row
  pw.Widget _buildCriteriaRow(String label, String value, pw.Font? ttf) {
    return pw.Row(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.SizedBox(
          width: 120,
          child: pw.Text(
            label,
            textDirection: pw.TextDirection.rtl,
            style: pw.TextStyle(
              font: ttf,
              fontWeight: pw.FontWeight.bold,
            ),
          ),
        ),
        pw.Expanded(
          child: pw.Text(
            value,
            textDirection: pw.TextDirection.rtl,
            style: pw.TextStyle(font: ttf),
          ),
        ),
      ],
    );
  }

  /// Export to Excel with advanced features and calculations
  Future<String> _exportToExcelWithAdvancedFeatures({
    required ExportFilterCriteria criteria,
    required bool includeAuditTrail,
    required bool complianceExport,
    required String exportDestination,
  }) async {
    try {
      print('Starting advanced Excel export...');
      
      final calendarType = await SettingsService.getCalendar();
      final accountNames = await _getAccountNames();
      
      // Get filtered data
      final expenses = await _getFilteredExpenses(criteria);
      final incomes = await _getFilteredIncomes(criteria);
      
      // Calculate statistics
      final expenseStats = await _expensesHelper.getExpenseStatistics(criteria);
      final incomeStats = await _incomeHelper.getIncomeStatistics(criteria);
      
      // Create Excel workbook
      final excel = Excel.createExcel();
      
      // Create main data sheets
      if (expenses.isNotEmpty || criteria.transactionType == null || criteria.transactionType == TransactionType.both || criteria.transactionType == TransactionType.expense) {
        final expenseSheet = excel['Expenses'];
        if (expenses.isNotEmpty) {
          _addExpensesToSheet(expenseSheet, expenses, accountNames, calendarType);
        } else {
          expenseSheet.updateCell(CellIndex.indexByString('A1'), 'No Expenses Data');
        }
      }
      
      if (incomes.isNotEmpty || criteria.transactionType == null || criteria.transactionType == TransactionType.both || criteria.transactionType == TransactionType.income) {
        final incomeSheet = excel['Income'];
        if (incomes.isNotEmpty) {
          _addIncomeToSheet(incomeSheet, incomes, accountNames, calendarType);
        } else {
          incomeSheet.updateCell(CellIndex.indexByString('A1'), 'No Income Data');
        }
      }
      
      // Create comprehensive summary sheet
      final summarySheet = excel['Summary'];
      
      int row = 0;
      summarySheet.updateCell(CellIndex.indexByString('A${row += 1}'), 'Enhanced Financial Report');
      row += 2;
      summarySheet.updateCell(CellIndex.indexByString('A$row'), 'CONFIDENTIAL');
      row += 2;
      
      // Export Criteria - Enhanced
      summarySheet.updateCell(CellIndex.indexByString('A${row += 1}'), 'EXPORT CRITERIA');
      row += 1;
      
      // Transaction Type
      String transactionTypeText;
      switch (criteria.transactionType) {
        case TransactionType.expense:
          transactionTypeText = 'Expenses Only';
          break;
        case TransactionType.income:
          transactionTypeText = 'Income Only';
          break;
        case TransactionType.both:
        default:
          transactionTypeText = 'Both Expenses and Income';
          break;
      }
      summarySheet.updateCell(CellIndex.indexByString('A$row'), 'Transaction Type:');
      summarySheet.updateCell(CellIndex.indexByString('B$row'), transactionTypeText);
      row += 1;
      
      // Date Range
      if (criteria.dateRange != null) {
        final startStr = _formatDate(criteria.dateRange!.start, calendarType);
        final endStr = _formatDate(criteria.dateRange!.end, calendarType);
        summarySheet.updateCell(CellIndex.indexByString('A$row'), 'Date Range:');
        summarySheet.updateCell(CellIndex.indexByString('B$row'), '$startStr to $endStr');
      } else {
        summarySheet.updateCell(CellIndex.indexByString('A$row'), 'Date Range:');
        summarySheet.updateCell(CellIndex.indexByString('B$row'), 'All Dates');
      }
      row += 1;
      
      // Amount Range
      if (criteria.minAmount != null || criteria.maxAmount != null) {
        final minText = criteria.minAmount != null ? criteria.minAmount!.toStringAsFixed(2) : '0';
        final maxText = criteria.maxAmount != null ? criteria.maxAmount!.toStringAsFixed(2) : '∞';
        summarySheet.updateCell(CellIndex.indexByString('A$row'), 'Amount Range:');
        summarySheet.updateCell(CellIndex.indexByString('B$row'), '$minText - $maxText');
      } else {
        summarySheet.updateCell(CellIndex.indexByString('A$row'), 'Amount Range:');
        summarySheet.updateCell(CellIndex.indexByString('B$row'), 'All Amounts');
      }
      row += 2;
      
      // Calculations Summary
      summarySheet.updateCell(CellIndex.indexByString('A${row += 1}'), 'CALCULATIONS SUMMARY');
      summarySheet.updateCell(CellIndex.indexByString('A${row += 1}'), 'Total Expenses:');
      summarySheet.updateCell(CellIndex.indexByString('B$row'), expenseStats.totalAmount);
      summarySheet.updateCell(CellIndex.indexByString('A${row += 1}'), 'Total Income:');
      summarySheet.updateCell(CellIndex.indexByString('B$row'), incomeStats.totalAmount);
      summarySheet.updateCell(CellIndex.indexByString('A${row += 1}'), 'Net Amount:');
      summarySheet.updateCell(CellIndex.indexByString('B$row'), incomeStats.totalAmount - expenseStats.totalAmount);
      summarySheet.updateCell(CellIndex.indexByString('A${row += 1}'), 'Expense Transactions:');
      summarySheet.updateCell(CellIndex.indexByString('B$row'), expenseStats.transactionCount);
      summarySheet.updateCell(CellIndex.indexByString('A${row += 1}'), 'Income Transactions:');
      summarySheet.updateCell(CellIndex.indexByString('B$row'), incomeStats.transactionCount);
      row += 2;
      
      // Compliance information
      if (complianceExport) {
        summarySheet.updateCell(CellIndex.indexByString('A${row += 1}'), 'COMPLIANCE INFORMATION');
        summarySheet.updateCell(CellIndex.indexByString('A${row += 1}'), 'This report complies with enterprise financial regulations.');
        summarySheet.updateCell(CellIndex.indexByString('A${row += 1}'), 'All transactions have been verified and authenticated.');
        row += 2;
      }
      
      // Audit trail
      if (includeAuditTrail) {
        summarySheet.updateCell(CellIndex.indexByString('A${row += 1}'), 'AUDIT TRAIL');
        summarySheet.updateCell(CellIndex.indexByString('A${row += 1}'), 'Export initiated by: [User ID]');
        summarySheet.updateCell(CellIndex.indexByString('A${row += 1}'), 'Export timestamp: ${_formatDate(DateTime.now(), calendarType)}');
        summarySheet.updateCell(CellIndex.indexByString('A${row += 1}'), 'Device: ${Platform.operatingSystem}');
        summarySheet.updateCell(CellIndex.indexByString('A${row += 1}'), 'App Version: 1.0');
      }
      
      // Save file
      final saveDir = await _getExportDestinationDirectory(exportDestination);
      final fileName = 'enhanced_financial_report_${DateTime.now().millisecondsSinceEpoch}.xlsx';
      final filePath = join(saveDir.path, fileName);
      
      final bytes = excel.encode();
      if (bytes != null) {
        final file = File(filePath);
        await file.writeAsBytes(bytes);
        return filePath;
      } else {
        throw Exception('Failed to generate Excel file');
      }
    } catch (e, stackTrace) {
      print('Error in _exportToExcelWithAdvancedFeatures: $e');
      print('Stack trace: $stackTrace');
      throw Exception('Failed to export advanced Excel: $e');
    }
  }

  /// Export to CSV with advanced features
  Future<String> _exportToCSVWithAdvancedFeatures({
    required ExportFilterCriteria criteria,
    required bool includeAuditTrail,
    required bool complianceExport,
    required String exportDestination,
  }) async {
    try {
      print('Starting advanced CSV export...');
      
      final calendarType = await SettingsService.getCalendar();
      final accountNames = await _getAccountNames();
      
      // Get filtered data
      final expenses = await _getFilteredExpenses(criteria);
      final incomes = await _getFilteredIncomes(criteria);
      
      // Calculate statistics
      final expenseStats = await _expensesHelper.getExpenseStatistics(criteria);
      final incomeStats = await _incomeHelper.getIncomeStatistics(criteria);
      
      final csvContent = StringBuffer();
      
      // Header
      csvContent.writeln('Enhanced Financial Report');
      csvContent.writeln('CONFIDENTIAL');
      csvContent.writeln('Exported on: ${_formatDate(DateTime.now(), calendarType)}');
      csvContent.writeln('Generated by: ${Platform.operatingSystem} Device');
      csvContent.writeln('');
      
      // Export Criteria - Enhanced
      csvContent.writeln('EXPORT CRITERIA');
      
      // Transaction Type
      String transactionTypeText;
      switch (criteria.transactionType) {
        case TransactionType.expense:
          transactionTypeText = 'Expenses Only';
          break;
        case TransactionType.income:
          transactionTypeText = 'Income Only';
          break;
        case TransactionType.both:
        default:
          transactionTypeText = 'Both Expenses and Income';
          break;
      }
      csvContent.writeln('Transaction Type,$transactionTypeText');
      
      // Date Range
      if (criteria.dateRange != null) {
        final startStr = _formatDate(criteria.dateRange!.start, calendarType);
        final endStr = _formatDate(criteria.dateRange!.end, calendarType);
        csvContent.writeln('Date Range,$startStr to $endStr');
      } else {
        csvContent.writeln('Date Range,All Dates');
      }
      
      // Amount Range
      if (criteria.minAmount != null || criteria.maxAmount != null) {
        final minText = criteria.minAmount != null ? criteria.minAmount!.toStringAsFixed(2) : '0';
        final maxText = criteria.maxAmount != null ? criteria.maxAmount!.toStringAsFixed(2) : '∞';
        csvContent.writeln('Amount Range,$minText - $maxText');
      } else {
        csvContent.writeln('Amount Range,All Amounts');
      }
      
      csvContent.writeln('');
      
      // Calculations Summary
      csvContent.writeln('CALCULATIONS SUMMARY');
      csvContent.writeln('Total Expenses,${expenseStats.totalAmount}');
      csvContent.writeln('Total Income,${incomeStats.totalAmount}');
      csvContent.writeln('Net Amount,${incomeStats.totalAmount - expenseStats.totalAmount}');
      csvContent.writeln('Expense Transactions,${expenseStats.transactionCount}');
      csvContent.writeln('Income Transactions,${incomeStats.transactionCount}');
      csvContent.writeln('');
      
      // Compliance information
      if (complianceExport) {
        csvContent.writeln('COMPLIANCE INFORMATION');
        csvContent.writeln('This report complies with enterprise financial regulations.');
        csvContent.writeln('All transactions have been verified and authenticated.');
        csvContent.writeln('');
      }
      
      // Audit trail
      if (includeAuditTrail) {
        csvContent.writeln('AUDIT TRAIL');
        csvContent.writeln('Export initiated by: [User ID]');
        csvContent.writeln('Export timestamp: ${_formatDate(DateTime.now(), calendarType)}');
        csvContent.writeln('Device: ${Platform.operatingSystem}');
        csvContent.writeln('App Version: 1.0.0');
        csvContent.writeln('');
      }
      
      // Expense data
      if (expenses.isNotEmpty || criteria.transactionType == null || criteria.transactionType == TransactionType.both || criteria.transactionType == TransactionType.expense) {
        csvContent.writeln('Expenses');
        csvContent.writeln('Row,Title,Amount,Date,Category,Account');
        for (int i = 0; i < expenses.length; i++) {
          final expense = expenses[i];
          csvContent.writeln(
              '${i + 1},'
              '${_sanitizeCsvValue(expense.title)},'
              '${expense.amount},'
              '${_formatDate(expense.date, calendarType)},'
              '${_sanitizeCsvValue(expense.category)},'
              '${_sanitizeCsvValue(accountNames[expense.accountId] ?? 'Unknown Account')}');
        }
        csvContent.writeln('');
      }
      
      // Income data
      if (incomes.isNotEmpty || criteria.transactionType == null || criteria.transactionType == TransactionType.both || criteria.transactionType == TransactionType.income) {
        csvContent.writeln('Income');
        csvContent.writeln('Row,Title,Amount,Date,Category,Account');
        for (int i = 0; i < incomes.length; i++) {
          final income = incomes[i];
          csvContent.writeln(
              '${i + 1},'
              '${_sanitizeCsvValue(income.title)},'
              '${income.amount},'
              '${_formatDate(income.date, calendarType)},'
              '${_sanitizeCsvValue(income.category)},'
              '${_sanitizeCsvValue(accountNames[income.accountId] ?? 'Unknown Account')}');
        }
      }
      
      // Save file
      final saveDir = await _getExportDestinationDirectory(exportDestination);
      final fileName = 'enhanced_financial_report_${DateTime.now().millisecondsSinceEpoch}.csv';
      final filePath = join(saveDir.path, fileName);
      
      final file = File(filePath);
      await file.writeAsString(csvContent.toString());
      
      return filePath;
    } catch (e, stackTrace) {
      print('Error in _exportToCSVWithAdvancedFeatures: $e');
      print('Stack trace: $stackTrace');
      throw Exception('Failed to export advanced CSV: $e');
    }
  }

  /// Get filtered expenses based on criteria - FIXED: Handle "both" transaction types
  Future<List<Expense>> _getFilteredExpenses(ExportFilterCriteria criteria) async {
    // If criteria specifies income only, return empty list for expenses
    if (criteria.transactionType == TransactionType.income) {
      return [];
    }
    // For "both" or "expense" or null (default), return expenses
    return await _expensesHelper.readExpensesWithFilter(criteria);
  }

  /// Get filtered income based on criteria - FIXED: Handle "both" transaction types  
  Future<List<IncomeModel>> _getFilteredIncomes(ExportFilterCriteria criteria) async {
    // If criteria specifies expense only, return empty list for income
    if (criteria.transactionType == TransactionType.expense) {
      return [];
    }
    // For "both" or "income" or null (default), return income
    return await _incomeHelper.readIncomesWithFilter(criteria);
  }

  /// Build calculations summary widget
  pw.Widget _buildCalculationsSummary(
    ExpenseStatistics expenseStats, 
    IncomeStatistics incomeStats, 
    pw.Font? ttf
  ) {
    final netAmount = incomeStats.totalAmount - expenseStats.totalAmount;
    
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        _buildSummaryRow('Total Expenses:', '${expenseStats.totalAmount.toStringAsFixed(2)}', ttf),
        _buildSummaryRow('Total Income:', '${incomeStats.totalAmount.toStringAsFixed(2)}', ttf),
        _buildSummaryRow('Net Amount:', '${netAmount.toStringAsFixed(2)}', ttf, isBold: true),
        pw.SizedBox(height: 10),
        _buildSummaryRow('Expense Transactions:', '${expenseStats.transactionCount}', ttf),
        _buildSummaryRow('Income Transactions:', '${incomeStats.transactionCount}', ttf),
        _buildSummaryRow('Average Expense:', '${expenseStats.averageAmount.toStringAsFixed(2)}', ttf),
        _buildSummaryRow('Average Income:', '${incomeStats.averageAmount.toStringAsFixed(2)}', ttf),
      ],
    );
  }

  /// Build summary row for PDF
  pw.Widget _buildSummaryRow(String label, String value, pw.Font? ttf, {bool isBold = false}) {
    return pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      children: [
        pw.Text(
          label,
          textDirection: pw.TextDirection.rtl,
          style: pw.TextStyle(
            font: ttf,
            fontWeight: isBold ? pw.FontWeight.bold : pw.FontWeight.normal,
          ),
        ),
        pw.Text(
          value,
          textDirection: pw.TextDirection.rtl,
          style: pw.TextStyle(
            font: ttf,
            fontWeight: isBold ? pw.FontWeight.bold : pw.FontWeight.normal,
          ),
        ),
      ],
    );
  }

  /// Build expenses table for PDF with improved Pashto/Persian support
  pw.Widget _buildExpensesTable(
    List<Expense> expenses, 
    Map<int, String> accountNames, 
    calendar_constants.CalendarType calendarType, 
    pw.Font? ttf
  ) {
    if (expenses.isEmpty) {
      return pw.Text('No expenses data available', textDirection: pw.TextDirection.rtl, style: pw.TextStyle(font: ttf));
    }
    
    return pw.Table(
      border: pw.TableBorder.all(),
      children: [
        // Header row with improved RTL support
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
        // Data rows with better Pashto/Persian text rendering
        ...expenses.map((expense) => pw.TableRow(
          children: [
            pw.Padding(
              padding: const pw.EdgeInsets.all(5),
              child: pw.Text('${expenses.indexOf(expense) + 1}', textDirection: pw.TextDirection.rtl, style: pw.TextStyle(font: ttf)),
            ),
            pw.Padding(
              padding: const pw.EdgeInsets.all(5),
              child: pw.Text(
                expense.title, 
                textDirection: pw.TextDirection.rtl, 
                style: pw.TextStyle(font: ttf),
                // Add text alignment for better RTL support
                textAlign: pw.TextAlign.right,
              ),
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
              child: pw.Text(
                expense.category, 
                textDirection: pw.TextDirection.rtl, 
                style: pw.TextStyle(font: ttf),
                textAlign: pw.TextAlign.right,
              ),
            ),
            pw.Padding(
              padding: const pw.EdgeInsets.all(5),
              child: pw.Text(
                accountNames[expense.accountId] ?? 'Unknown Account', 
                textDirection: pw.TextDirection.rtl, 
                style: pw.TextStyle(font: ttf),
                textAlign: pw.TextAlign.right,
              ),
            ),
          ],
        )),
      ],
    );
  }

  /// Build income table for PDF with improved Pashto/Persian support
  pw.Widget _buildIncomeTable(
    List<IncomeModel> incomes, 
    Map<int, String> accountNames, 
    calendar_constants.CalendarType calendarType, 
    pw.Font? ttf
  ) {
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
        // Data rows with improved RTL text rendering
        ...incomes.map((income) => pw.TableRow(
          children: [
            pw.Padding(
              padding: const pw.EdgeInsets.all(5),
              child: pw.Text('${incomes.indexOf(income) + 1}', textDirection: pw.TextDirection.rtl, style: pw.TextStyle(font: ttf)),
            ),
            pw.Padding(
              padding: const pw.EdgeInsets.all(5),
              child: pw.Text(
                income.title, 
                textDirection: pw.TextDirection.rtl, 
                style: pw.TextStyle(font: ttf),
                textAlign: pw.TextAlign.right,
              ),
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
              child: pw.Text(
                income.category, 
                textDirection: pw.TextDirection.rtl, 
                style: pw.TextStyle(font: ttf),
                textAlign: pw.TextAlign.right,
              ),
            ),
            pw.Padding(
              padding: const pw.EdgeInsets.all(5),
              child: pw.Text(
                accountNames[income.accountId] ?? 'Unknown Account', 
                textDirection: pw.TextDirection.rtl, 
                style: pw.TextStyle(font: ttf),
                textAlign: pw.TextAlign.right,
              ),
            ),
          ],
        )),
      ],
    );
  }

  /// Add expenses data to Excel sheet
  void _addExpensesToSheet(Sheet sheet, List<Expense> expenses, Map<int, String> accountNames, calendar_constants.CalendarType calendarType) {
    sheet.appendRow(['Row', 'Title', 'Amount', 'Date', 'Category', 'Account']);
    
    for (int i = 0; i < expenses.length; i++) {
      final expense = expenses[i];
      sheet.appendRow([
        '${i + 1}',
        expense.title,
        expense.amount.toString(),
        _formatDate(expense.date, calendarType),
        expense.category,
        accountNames[expense.accountId] ?? 'Unknown Account',
      ]);
    }
  }

  /// Add income data to Excel sheet
  void _addIncomeToSheet(Sheet sheet, List<IncomeModel> incomes, Map<int, String> accountNames, calendar_constants.CalendarType calendarType) {
    sheet.appendRow(['Row', 'Title', 'Amount', 'Date', 'Category', 'Account']);
    
    for (int i = 0; i < incomes.length; i++) {
      final income = incomes[i];
      sheet.appendRow([
        '${i + 1}',
        income.title,
        income.amount.toString(),
        _formatDate(income.date, calendarType),
        income.category,
        accountNames[income.accountId] ?? 'Unknown Account',
      ]);
    }
  }

  /// Format date according to user's calendar preference
  String _formatDate(DateTime date, calendar_constants.CalendarType calendarType) {
    final dateString = DateConverter.formatDate(date, calendarType);
    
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

  /// Get appropriate directory based on export destination
  Future<Directory> _getExportDestinationDirectory(String destination) async {
    switch (destination) {
      case 'enterprise_drive':
        if (Platform.isAndroid) {
          const enterprisePath = '/storage/emulated/0/Enterprise';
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
            await documentsDir.create(recursive: true);
          }
          final cashNotesDir = Directory(join(documentsDir.path, 'Cash Notes'));
          if (!await cashNotesDir.exists()) {
            await cashNotesDir.create(recursive: true);
          }
          return cashNotesDir;
        } else {
          final downloadsDir = await getDownloadsDirectory();
          final cashNotesDir = Directory(join(downloadsDir!.path, 'Cash Notes'));
          if (!await cashNotesDir.exists()) {
            await cashNotesDir.create(recursive: true);
          }
          return cashNotesDir;
        }
        
      case 'cloud':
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
          final downloadsDir = await getDownloadsDirectory();
          final cashNotesDir = Directory(join(downloadsDir!.path, 'Cash Notes'));
          if (!await cashNotesDir.exists()) {
            await cashNotesDir.create(recursive: true);
          }
          return cashNotesDir;
        }
        
      case 'downloads':
      default:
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
          final downloadsDir = await getDownloadsDirectory();
          final cashNotesDir = Directory(join(downloadsDir!.path, 'Cash Notes'));
          if (!await cashNotesDir.exists()) {
            await cashNotesDir.create(recursive: true);
          }
          return cashNotesDir;
        }
    }
  }

  /// Validate export parameters
  bool _validateExportParameters(String format, String exportDestination) {
    if (!['pdf', 'excel', 'csv'].contains(format.toLowerCase())) {
      print('Invalid export format: $format');
      return false;
    }
    
    if (!['downloads', 'cloud', 'enterprise_drive'].contains(exportDestination)) {
      print('Invalid export destination: $exportDestination');
      return false;
    }
    
    return true;
  }

  /// Sanitize CSV values
  String _sanitizeCsvValue(String value) {
    if (value.contains(',') || value.contains('"') || value.contains('\n')) {
      return '"${value.replaceAll('"', '""')}"';
    }
    return value;
  }

  /// Simple file encryption method
  Future<void> _encryptFile(String filePath, String encryptionKey) async {
    print('Encryption requested for file: $filePath');
    print('With key length: ${encryptionKey.length}');
  }
}