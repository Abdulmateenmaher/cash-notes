import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cash_notes/core/bloc/settings/settings_bloc.dart';
import 'package:cash_notes/core/bloc/settings/settings_event.dart';
import 'package:cash_notes/core/bloc/settings/settings_state.dart';
import 'package:cash_notes/core/services/enterprise_export_service.dart';
import 'package:cash_notes/core/localization/app_localizations.dart';
import 'package:cash_notes/core/services/settings_service.dart' as SettingsServiceForSettings;
import 'package:cash_notes/core/database/database_manager.dart';

class ExportSettingsScreen extends StatefulWidget {
  const ExportSettingsScreen({super.key});

  @override
  State<ExportSettingsScreen> createState() => _ExportSettingsScreenState();
}

class _ExportSettingsScreenState extends State<ExportSettingsScreen> {
  final EnterpriseExportService _exportService = EnterpriseExportService();
  
  // Enterprise export settings - initialize from persistent storage
  bool _complianceExport = false;
  bool _encryptedExport = false;
  bool _includeAuditTrail = false;
  bool _requireExportApproval = false;
  String _exportFormat = 'pdf';
  String _dataRange = 'all';
  bool _autoExport = false;
  String _autoExportSchedule = 'monthly';
  String _exportDestination = 'downloads';
  
  @override
  void initState() {
    super.initState();
    _loadExportSettings();
  }
  
  Future<void> _loadExportSettings() async {
    // Load settings from persistent storage
    _complianceExport = await _getBoolSetting('complianceExport', defaultValue: false);
    _encryptedExport = await _getBoolSetting('encryptedExport', defaultValue: false);
    _includeAuditTrail = await _getBoolSetting('includeAuditTrail', defaultValue: false);
    _requireExportApproval = await _getBoolSetting('requireExportApproval', defaultValue: false);
    _exportFormat = await _getStringSetting('exportFormat', defaultValue: 'pdf');
    _dataRange = await _getStringSetting('dataRange', defaultValue: 'all');
    _autoExport = await _getBoolSetting('autoExport', defaultValue: false);
    _autoExportSchedule = await _getStringSetting('autoExportSchedule', defaultValue: 'monthly');
    _exportDestination = await _getStringSetting('exportDestination', defaultValue: 'downloads');
    
    if (mounted) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          AppLocalizations.of(context)?.translate('export_settings') ?? 'Export Settings',
        ),
      ),
      body: BlocBuilder<SettingsBloc, SettingsState>(
        builder: (context, state) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Export Options Section
                Text(
                  AppLocalizations.of(context)?.translate('export_options') ?? 'Export Options',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 16),
                Card(
                  child: Column(
                    children: [
                      // Export Format Selection
                      ListTile(
                        title: Text(
                          AppLocalizations.of(context)?.translate('export_format') ?? 'Export Format',
                        ),
                        subtitle: Text(
                          _getExportFormatDisplayName(_exportFormat),
                        ),
                        trailing: DropdownButton<String>(
                          value: _exportFormat,
                          items: [
                            DropdownMenuItem(
                              value: 'pdf',
                              child: Text(
                                AppLocalizations.of(context)?.translate('pdf') ?? 'PDF',
                              ),
                            ),
                            DropdownMenuItem(
                              value: 'excel',
                              child: Text(
                                AppLocalizations.of(context)?.translate('excel') ?? 'Excel',
                              ),
                            ),
                            DropdownMenuItem(
                              value: 'csv',
                              child: Text(
                                AppLocalizations.of(context)?.translate('csv') ?? 'CSV',
                              ),
                            ),
                            DropdownMenuItem(
                              value: 'json',
                              child: Text(
                                AppLocalizations.of(context)?.translate('json') ?? 'JSON',
                              ),
                            ),
                          ],
                          onChanged: (String? value) async {
                            if (value != null) {
                              setState(() {
                                _exportFormat = value;
                              });
                              await _saveStringSetting('exportFormat', value);
                            }
                          },
                        ),
                      ),
                      const Divider(height: 1),
                      // Data Range Selection
                      ListTile(
                        title: Text(
                          AppLocalizations.of(context)?.translate('data_range') ?? 'Data Range',
                        ),
                        subtitle: Text(
                          _getDataRangeDisplayName(_dataRange),
                        ),
                        trailing: DropdownButton<String>(
                          value: _dataRange,
                          items: [
                            DropdownMenuItem(
                              value: 'all',
                              child: Text(
                                AppLocalizations.of(context)?.translate('all_data') ?? 'All Data',
                              ),
                            ),
                            DropdownMenuItem(
                              value: 'last_month',
                              child: Text(
                                AppLocalizations.of(context)?.translate('last_month') ?? 'Last Month',
                              ),
                            ),
                            DropdownMenuItem(
                              value: 'last_quarter',
                              child: Text(
                                AppLocalizations.of(context)?.translate('last_quarter') ?? 'Last Quarter',
                              ),
                            ),
                            DropdownMenuItem(
                              value: 'last_year',
                              child: Text(
                                AppLocalizations.of(context)?.translate('last_year') ?? 'Last Year',
                              ),
                            ),
                            DropdownMenuItem(
                              value: 'custom',
                              child: Text(
                                AppLocalizations.of(context)?.translate('custom') ?? 'Custom',
                              ),
                            ),
                          ],
                          onChanged: (String? value) async {
                            if (value != null) {
                              setState(() {
                                _dataRange = value;
                              });
                              await _saveStringSetting('dataRange', value);
                            }
                          },
                        ),
                      ),
                      const Divider(height: 1),
                      // Compliance Export Toggle
                      SwitchListTile(
                        title: Text(
                          AppLocalizations.of(context)?.translate('compliance_export') ?? 'Compliance Export',
                        ),
                        subtitle: Text(
                          AppLocalizations.of(context)?.translate('compliance_export_description') ?? 
                          'Generate compliance reports with regulatory standards',
                        ),
                        value: _complianceExport,
                        onChanged: (value) async {
                          setState(() {
                            _complianceExport = value;
                          });
                          await _saveBoolSetting('complianceExport', value);
                        },
                      ),
                    ],
                  ),
                ),
                
                const SizedBox(height: 24),
                
                // Enterprise Export Features Section
                Text(
                  AppLocalizations.of(context)?.translate('enterprise_features') ?? 'Enterprise Features',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 16),
                Card(
                  child: Column(
                    children: [
                      // Encrypted Export Toggle
                      SwitchListTile(
                        title: Text(
                          AppLocalizations.of(context)?.translate('encrypted_export') ?? 'Encrypted Export',
                        ),
                        subtitle: Text(
                          AppLocalizations.of(context)?.translate('encrypted_export_description') ?? 
                          'Encrypt exported files with enterprise security',
                        ),
                        value: _encryptedExport,
                        onChanged: (value) async {
                          setState(() {
                            _encryptedExport = value;
                          });
                          await _saveBoolSetting('encryptedExport', value);
                        },
                      ),
                      const Divider(height: 1),
                      // Include Audit Trail Toggle
                      SwitchListTile(
                        title: Text(
                          AppLocalizations.of(context)?.translate('include_audit_trail') ?? 'Include Audit Trail',
                        ),
                        subtitle: Text(
                          AppLocalizations.of(context)?.translate('audit_trail_description') ?? 
                          'Include detailed audit trail of all transactions',
                        ),
                        value: _includeAuditTrail,
                        onChanged: (value) async {
                          setState(() {
                            _includeAuditTrail = value;
                          });
                          await _saveBoolSetting('includeAuditTrail', value);
                        },
                      ),
                      const Divider(height: 1),
                      // Require Export Approval Toggle
                      SwitchListTile(
                        title: Text(
                          AppLocalizations.of(context)?.translate('require_approval') ?? 'Require Approval',
                        ),
                        subtitle: Text(
                          AppLocalizations.of(context)?.translate('approval_required_description') ?? 
                          'Require manager approval for exports',
                        ),
                        value: _requireExportApproval,
                        onChanged: (value) async {
                          setState(() {
                            _requireExportApproval = value;
                          });
                          await _saveBoolSetting('requireExportApproval', value);
                        },
                      ),
                      const Divider(height: 1),
                      // Export Destination
                      ListTile(
                        title: Text(
                          AppLocalizations.of(context)?.translate('export_destination') ?? 'Export Destination',
                        ),
                        subtitle: Text(
                          _getExportDestinationDisplayName(_exportDestination),
                        ),
                        trailing: DropdownButton<String>(
                          value: _exportDestination,
                          items: [
                            DropdownMenuItem(
                              value: 'downloads',
                              child: Text(
                                AppLocalizations.of(context)?.translate('downloads') ?? 'Downloads',
                              ),
                            ),
                            DropdownMenuItem(
                              value: 'cloud',
                              child: Text(
                                AppLocalizations.of(context)?.translate('cloud_storage') ?? 'Cloud Storage',
                              ),
                            ),
                            DropdownMenuItem(
                              value: 'enterprise_drive',
                              child: Text(
                                AppLocalizations.of(context)?.translate('enterprise_drive') ?? 'Enterprise Drive',
                              ),
                            ),
                          ],
                          onChanged: (String? value) async {
                            if (value != null) {
                              setState(() {
                                _exportDestination = value;
                              });
                              await _saveStringSetting('exportDestination', value);
                            }
                          },
                        ),
                      ),
                      const Divider(height: 1),
                      // Separate Compliance Report Toggle
                      SwitchListTile(
                        title: Text(
                          AppLocalizations.of(context)?.translate('detailed_compliance_report') ?? 'Detailed Compliance Report',
                        ),
                        subtitle: Text(
                          AppLocalizations.of(context)?.translate('detailed_compliance_description') ?? 
                          'Include detailed compliance information for auditing',
                        ),
                        value: _complianceExport,
                        onChanged: (value) async {
                          setState(() {
                            _complianceExport = value;
                          });
                          await _saveBoolSetting('complianceExport', value);
                        },
                      ),
                    ],
                  ),
                ),
                
                const SizedBox(height: 24),
                
                // Auto Export Section
                Text(
                  AppLocalizations.of(context)?.translate('auto_export') ?? 'Auto Export',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 16),
                Card(
                  child: Column(
                    children: [
                      SwitchListTile(
                        title: Text(
                          AppLocalizations.of(context)?.translate('enable_auto_export') ?? 'Enable Auto Export',
                        ),
                        subtitle: Text(
                          AppLocalizations.of(context)?.translate('auto_export_description') ?? 
                          'Automatically export data on schedule',
                        ),
                        value: _autoExport,
                        onChanged: (value) async {
                          setState(() {
                            _autoExport = value;
                          });
                          await _saveBoolSetting('autoExport', value);
                        },
                      ),
                      if (_autoExport) ...[
                        const Divider(height: 1),
                        ListTile(
                          title: Text(
                            AppLocalizations.of(context)?.translate('schedule') ?? 'Schedule',
                          ),
                          subtitle: Text(
                            _getAutoExportScheduleDisplayName(_autoExportSchedule),
                          ),
                          trailing: DropdownButton<String>(
                            value: _autoExportSchedule,
                            items: [
                              DropdownMenuItem(
                                value: 'daily',
                                child: Text(
                                  AppLocalizations.of(context)?.translate('daily') ?? 'Daily',
                                ),
                              ),
                              DropdownMenuItem(
                                value: 'weekly',
                                child: Text(
                                  AppLocalizations.of(context)?.translate('weekly') ?? 'Weekly',
                                ),
                              ),
                              DropdownMenuItem(
                                value: 'monthly',
                                child: Text(
                                  AppLocalizations.of(context)?.translate('monthly') ?? 'Monthly',
                                ),
                              ),
                              DropdownMenuItem(
                                value: 'quarterly',
                                child: Text(
                                  AppLocalizations.of(context)?.translate('quarterly') ?? 'Quarterly',
                                ),
                              ),
                            ],
                            onChanged: (String? value) async {
                              if (value != null) {
                                setState(() {
                                  _autoExportSchedule = value;
                                });
                                await _saveStringSetting('autoExportSchedule', value);
                              }
                            },
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                
                const SizedBox(height: 24),
                
                // Export Action Button
                ElevatedButton.icon(
                  onPressed: _performExport,
                  icon: const Icon(Icons.file_download),
                  label: Text(
                    AppLocalizations.of(context)?.translate('export_data') ?? 'Export Data',
                  ),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                    minimumSize: const Size(double.infinity, 50),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  void _performExport() {
    // Show loading indicator
    BuildContext? dialogContext;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext ctx) {
        dialogContext = ctx;
        return AlertDialog(
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CircularProgressIndicator(),
              const SizedBox(height: 16),
              Text(AppLocalizations.of(context)?.translate('exporting_data') ?? 'Exporting data...'),
            ],
          ),
        );
      },
    );

    // Perform enterprise export based on format with timeout
    Future<String> exportFuture = _exportService.exportWithEnterpriseFeatures(
      format: _exportFormat,
      includeAuditTrail: _includeAuditTrail,
      complianceExport: _complianceExport,
      exportDestination: _exportDestination,
    ).timeout(
      const Duration(seconds: 30),
      onTimeout: () {
        throw Exception('Export operation timed out after 30 seconds');
      },
    );

    // Handle export result
    exportFuture.then((filePath) {
      // Dismiss the dialog
      if (dialogContext != null && Navigator.canPop(dialogContext!)) {
        Navigator.pop(dialogContext!);
      }

      // Show success message with file path
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '${AppLocalizations.of(context)?.translate('export_success') ?? 'Data exported successfully'}\n'
              '${AppLocalizations.of(context)?.translate('file_saved_to') ?? 'File saved to'}: $filePath'
            ),
            duration: const Duration(seconds: 10),
            action: SnackBarAction(
              label: AppLocalizations.of(context)?.translate('open_folder') ?? 'Open Folder',
              onPressed: () {
                // TODO: Implement open folder functionality
              },
            ),
          ),
        );
      }
    }).catchError((error) {
      // Dismiss the dialog
      if (dialogContext != null && Navigator.canPop(dialogContext!)) {
        Navigator.pop(dialogContext!);
      }

      // Show error message with error details
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${AppLocalizations.of(context)?.translate('export_failed') ?? 'Failed to export data'}: ${error.toString()}'),
            duration: const Duration(seconds: 10),
          ),
        );
      }
    });
  }

  String _getExportFormatDisplayName(String format) {
    switch (format) {
      case 'pdf':
        return AppLocalizations.of(context)?.translate('pdf') ?? 'PDF';
      case 'excel':
        return AppLocalizations.of(context)?.translate('excel') ?? 'Excel';
      case 'csv':
        return AppLocalizations.of(context)?.translate('csv') ?? 'CSV';
      case 'json':
        return AppLocalizations.of(context)?.translate('json') ?? 'JSON';
      default:
        return AppLocalizations.of(context)?.translate('pdf') ?? 'PDF';
    }
  }

  String _getDataRangeDisplayName(String range) {
    switch (range) {
      case 'all':
        return AppLocalizations.of(context)?.translate('all_data') ?? 'All Data';
      case 'last_month':
        return AppLocalizations.of(context)?.translate('last_month') ?? 'Last Month';
      case 'last_quarter':
        return AppLocalizations.of(context)?.translate('last_quarter') ?? 'Last Quarter';
      case 'last_year':
        return AppLocalizations.of(context)?.translate('last_year') ?? 'Last Year';
      case 'custom':
        return AppLocalizations.of(context)?.translate('custom') ?? 'Custom';
      default:
        return AppLocalizations.of(context)?.translate('all_data') ?? 'All Data';
    }
  }

  String _getExportDestinationDisplayName(String destination) {
    switch (destination) {
      case 'downloads':
        return AppLocalizations.of(context)?.translate('downloads') ?? 'Downloads';
      case 'cloud':
        return AppLocalizations.of(context)?.translate('cloud_storage') ?? 'Cloud Storage';
      case 'enterprise_drive':
        return AppLocalizations.of(context)?.translate('enterprise_drive') ?? 'Enterprise Drive';
      default:
        return AppLocalizations.of(context)?.translate('downloads') ?? 'Downloads';
    }
  }

  String _getAutoExportScheduleDisplayName(String schedule) {
    switch (schedule) {
      case 'daily':
        return AppLocalizations.of(context)?.translate('daily') ?? 'Daily';
      case 'weekly':
        return AppLocalizations.of(context)?.translate('weekly') ?? 'Weekly';
      case 'monthly':
        return AppLocalizations.of(context)?.translate('monthly') ?? 'Monthly';
      case 'quarterly':
        return AppLocalizations.of(context)?.translate('quarterly') ?? 'Quarterly';
      default:
        return AppLocalizations.of(context)?.translate('monthly') ?? 'Monthly';
    }
  }
  
  // Helper methods to get settings from persistent storage
  Future<bool> _getBoolSetting(String key, {bool defaultValue = false}) async {
    try {
      switch (key) {
        case 'complianceExport':
          return await SettingsServiceForSettings.SettingsService.getComplianceExport();
        case 'encryptedExport':
          return await SettingsServiceForSettings.SettingsService.getEncryptedExport();
        case 'includeAuditTrail':
          return await SettingsServiceForSettings.SettingsService.getIncludeAuditTrail();
        case 'requireExportApproval':
          return await SettingsServiceForSettings.SettingsService.getRequireExportApproval();
        case 'autoExport':
          return await SettingsServiceForSettings.SettingsService.getAutoExport();
        default:
          return defaultValue;
      }
    } catch (e) {
      print('Error getting bool setting $key: $e');
      return defaultValue;
    }
  }
  
  Future<String> _getStringSetting(String key, {String defaultValue = 'pdf'}) async {
    try {
      switch (key) {
        case 'exportFormat':
          return await SettingsServiceForSettings.SettingsService.getExportFormat();
        case 'dataRange':
          return await SettingsServiceForSettings.SettingsService.getDataRange();
        case 'autoExportSchedule':
          return await SettingsServiceForSettings.SettingsService.getAutoExportSchedule();
        case 'exportDestination':
          return await SettingsServiceForSettings.SettingsService.getExportDestination();
        default:
          return defaultValue;
      }
    } catch (e) {
      print('Error getting string setting $key: $e');
      return defaultValue;
    }
  }
  
  Future<void> _saveBoolSetting(String key, bool value) async {
    try {
      switch (key) {
        case 'complianceExport':
          await SettingsServiceForSettings.SettingsService.setComplianceExport(value);
          break;
        case 'encryptedExport':
          await SettingsServiceForSettings.SettingsService.setEncryptedExport(value);
          break;
        case 'includeAuditTrail':
          await SettingsServiceForSettings.SettingsService.setIncludeAuditTrail(value);
          break;
        case 'requireExportApproval':
          await SettingsServiceForSettings.SettingsService.setRequireExportApproval(value);
          break;
        case 'autoExport':
          await SettingsServiceForSettings.SettingsService.setAutoExport(value);
          break;
      }
    } catch (e) {
      print('Error saving bool setting $key: $e');
    }
  }
  
  Future<void> _saveStringSetting(String key, String value) async {
    try {
      switch (key) {
        case 'exportFormat':
          await SettingsServiceForSettings.SettingsService.setExportFormat(value);
          break;
        case 'dataRange':
          await SettingsServiceForSettings.SettingsService.setDataRange(value);
          break;
        case 'autoExportSchedule':
          await SettingsServiceForSettings.SettingsService.setAutoExportSchedule(value);
          break;
        case 'exportDestination':
          await SettingsServiceForSettings.SettingsService.setExportDestination(value);
          break;
      }
    } catch (e) {
      print('Error saving string setting $key: $e');
    }
  }
}