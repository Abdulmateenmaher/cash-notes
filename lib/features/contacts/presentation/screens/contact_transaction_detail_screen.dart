import 'dart:io';
import 'package:cash_notes/core/constants/calendars.dart';
import 'package:cash_notes/core/localization/app_localizations.dart';
import 'package:cash_notes/core/services/image_picker_service.dart';
import 'package:cash_notes/core/services/settings_service.dart';
import 'package:cash_notes/core/utils/date_converter.dart';
import 'package:cash_notes/core/utils/file_operation_helper.dart';
import 'package:cash_notes/features/contacts/domain/entities/contact_entity.dart';
import 'package:cash_notes/features/contacts/domain/entities/contact_transaction_entity.dart';
import 'package:cash_notes/features/contacts/presentation/bloc/contact_bloc.dart';
import 'package:cash_notes/features/contacts/presentation/bloc/contact_event.dart';
import 'package:cash_notes/features/contacts/presentation/bloc/contact_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;

class ContactTransactionDetailScreen extends StatefulWidget {
  final ContactTransactionEntity transaction;
  final ContactEntity contact;

  const ContactTransactionDetailScreen({
    super.key,
    required this.transaction,
    required this.contact,
  });

  @override
  State<ContactTransactionDetailScreen> createState() => _ContactTransactionDetailScreenState();
}

class _ContactTransactionDetailScreenState extends State<ContactTransactionDetailScreen> {
  late ContactTransactionEntity _transaction;
  String? _imagePath;
  String? _editImagePath;
  CalendarType _calendarType = CalendarType.shamsi;

  @override
  void initState() {
    super.initState();
    _transaction = widget.transaction;
    _imagePath = widget.transaction.imagePath;
    _loadCalendarType();
  }

  Future<void> _loadCalendarType() async {
    final calendarType = await SettingsService.getCalendar();
    if (mounted) {
      setState(() {
        _calendarType = calendarType;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final localization = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(localization?.translate('transaction_detail') ?? 'Transaction Detail'),
        actions: [
          if (_imagePath != null && _imagePath!.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.save),
              onPressed: _saveImageToDevice,
              tooltip: localization?.translate('save_image') ?? 'Save Image',
            ),
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            onPressed: _editTransaction,
            tooltip: localization?.translate('edit') ?? 'Edit',
          ),
          IconButton(
            icon: const Icon(Icons.delete_outlined),
            onPressed: _showDeleteConfirm,
            tooltip: localization?.translate('delete') ?? 'Delete',
          ),
        ],
      ),
      body: BlocListener<ContactBloc, ContactState>(
        listener: (context, state) {
          if (state is ContactActionSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.message), backgroundColor: colorScheme.secondary),
            );
          } else if (state is ContactError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.message), backgroundColor: colorScheme.error),
            );
          } else if (state is ContactImageUpdated) {
            setState(() {
              _transaction = _transaction.copyWith(imagePath: state.imagePath);
              if (state.imagePath == null) {
                _imagePath = null;
              }
            });
          } else if (state is ContactTransactionImageUpdated) {
            setState(() {
              _transaction = _transaction.copyWith(imagePath: state.imagePath);
              _imagePath = state.imagePath;
            });
          } else if (state is ContactImageUpdating) {
            // Loading state
          }
        },
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      if (_imagePath != null && _imagePath!.isNotEmpty && File(_imagePath!).existsSync())
                        Column(
                          children: [
                            Stack(
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(12),
                                  child: Image.file(
                                    File(_imagePath!),
                                    width: double.infinity,
                                    height: 200,
                                    fit: BoxFit.cover,
                                  ),
                                ),
                                Positioned(
                                  top: 8,
                                  right: 8,
                                  child: IconButton(
                                    icon: const Icon(Icons.fullscreen, color: Colors.white),
                                    onPressed: () => _viewImageFullScreen(),
                                    tooltip: localization?.translate('view_image') ?? 'View Image',
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                          ],
                        )
                      else
                        Padding(
                          padding: const EdgeInsets.only(bottom: 16),
                          child: Icon(
                            Icons.image_outlined,
                            size: 64,
                            color: colorScheme.onSurfaceVariant.withOpacity(0.5),
                          ),
                        ),
                      CircleAvatar(
                        radius: 30,
                        backgroundColor: _transaction.type == 'credit'
                            ? colorScheme.secondary
                            : colorScheme.error,
                        child: Icon(
                          _transaction.type == 'credit'
                              ? Icons.arrow_upward
                              : Icons.arrow_downward,
                          size: 32,
                          color: _transaction.type == 'credit'
                              ? colorScheme.onSecondary
                              : colorScheme.onError,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        '${_transaction.type == 'credit'
                            ? (localization?.translate('credit') ?? 'Credit')
                            : (localization?.translate('debit') ?? 'Debit')}: '
                        '${_transaction.amount.toStringAsFixed(2)}',
                        style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: _transaction.type == 'credit'
                                  ? colorScheme.secondary
                                  : colorScheme.error,
                            ),
                      ),
                      const SizedBox(height: 12),
                      if (_transaction.description != null && _transaction.description!.isNotEmpty)
                        Text(
                          _transaction.description!,
                          style: Theme.of(context).textTheme.bodyLarge,
                          textAlign: TextAlign.center,
                        ),
                      const SizedBox(height: 12),
                      Text(
                        '${localization?.translate('transaction_date') ?? 'Date'}: '
                        '${DateConverter.formatDate(_transaction.date, _calendarType)}',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                            ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: _imagePath != null && _imagePath!.isNotEmpty
                      ? _showImageOptions
                      : () => _attachImage(ImageSource.gallery),
                  icon: const Icon(Icons.photo_camera),
                  label: Text(
                    _imagePath != null && _imagePath!.isNotEmpty
                        ? (localization?.translate('view_image') ?? 'View Image')
                        : (localization?.translate('select_image') ?? 'Select Image'),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _viewImageFullScreen() {
    final localization = AppLocalizations.of(context);
    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.all(8),
        child: InteractiveViewer(
          child: Image.file(File(_imagePath!)),
        ),
      ),
    );
  }

  void _saveImageToDevice() async {
    final localization = AppLocalizations.of(context);
    final colorScheme = Theme.of(context).colorScheme;
    final savedPath = await ImagePickerService().saveImageToDeviceGallery(_imagePath!);
    if (savedPath != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${localization?.translate('image_saved') ?? 'Image saved successfully'}'),
          backgroundColor: colorScheme.secondary,
          action: SnackBarAction(
            label: localization?.translate('open_folder') ?? 'Open Folder',
            textColor: Colors.white,
            onPressed: () async {
              final directory = p.dirname(savedPath);
              await FileOperationHelper.openDirectory(directory);
            },
          ),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(localization?.translate('image_save_failed') ?? 'Failed to save image'),
          backgroundColor: colorScheme.error,
        ),
      );
    }
  }

  void _attachImage(ImageSource source) async {
    final service = ImagePickerService();
    final path = await service.pickAndSaveImage(source, subdirectory: 'transaction_images');
    if (path != null) {
      context.read<ContactBloc>().add(
        UpdateContactTransactionImageEvent(_transaction.id!, path),
      );
    }
  }

  void _showImageOptions() {
    final localization = AppLocalizations.of(context);
    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.fullscreen),
              title: Text(localization?.translate('view_image') ?? 'View Image'),
              onTap: () {
                Navigator.pop(context);
                _viewImageFullScreen();
              },
            ),
            ListTile(
              leading: const Icon(Icons.save),
              title: Text(localization?.translate('save_image') ?? 'Save Image'),
              onTap: () {
                Navigator.pop(context);
                _saveImageToDevice();
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: Text(localization?.translate('choose_from_gallery') ?? 'Choose from Gallery'),
              onTap: () {
                Navigator.pop(context);
                _attachImage(ImageSource.gallery);
              },
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: Text(localization?.translate('take_photo') ?? 'Take Photo'),
              onTap: () {
                Navigator.pop(context);
                _attachImage(ImageSource.camera);
              },
            ),
            ListTile(
              leading: const Icon(Icons.delete_outline),
              title: Text(localization?.translate('remove_image') ?? 'Remove Image'),
              onTap: () {
                Navigator.pop(context);
                context.read<ContactBloc>().add(
                  UpdateContactTransactionImageEvent(_transaction.id!, null),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showEditImageOptions(Function setDialogState) {
    final localization = AppLocalizations.of(context);
    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: Text(localization?.translate('choose_from_gallery') ?? 'Choose from Gallery'),
              onTap: () async {
                Navigator.pop(context);
                final service = ImagePickerService();
                final path = await service.pickAndSaveImage(ImageSource.gallery, subdirectory: 'transaction_images');
                if (path != null) {
                  setDialogState(() => _editImagePath = path);
                }
              },
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: Text(localization?.translate('take_photo') ?? 'Take Photo'),
              onTap: () async {
                Navigator.pop(context);
                final service = ImagePickerService();
                final path = await service.pickAndSaveImage(ImageSource.camera, subdirectory: 'transaction_images');
                if (path != null) {
                  setDialogState(() => _editImagePath = path);
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  void _editTransaction() {
    final localization = AppLocalizations.of(context);
    final amountController = TextEditingController(text: _transaction.amount.toString());
    final descriptionController = TextEditingController(text: _transaction.description ?? '');
    String selectedType = _transaction.type;
    _editImagePath = _imagePath;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(localization?.translate('edit_transaction') ?? 'Edit Transaction'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: ChoiceChip(
                        label: Text(localization?.translate('credit') ?? 'Credit'),
                        selected: selectedType == 'credit',
                        onSelected: (_) => setDialogState(() => selectedType = 'credit'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: ChoiceChip(
                        label: Text(localization?.translate('debit') ?? 'Debit'),
                        selected: selectedType == 'debit',
                        onSelected: (_) => setDialogState(() => selectedType = 'debit'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: amountController,
                  keyboardType: TextInputType.numberWithOptions(decimal: true),
                  decoration: InputDecoration(
                    labelText: localization?.translate('amount') ?? 'Amount',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: descriptionController,
                  decoration: InputDecoration(
                    labelText: localization?.translate('description') ?? 'Description',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
                const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        GestureDetector(
                          onTap: () => _showEditImageOptions(setDialogState),
                          child: Stack(
                            children: [
                              CircleAvatar(
                                radius: 35,
                                backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                                backgroundImage: _editImagePath != null ? FileImage(File(_editImagePath!)) : null,
                                child: _editImagePath == null ? const Icon(Icons.image, size: 24) : null,
                              ),
                              Positioned(
                                bottom: 0,
                                right: 0,
                                child: Icon(
                                  _editImagePath != null ? Icons.edit : Icons.add_a_photo,
                                  size: 14,
                                  color: Theme.of(context).colorScheme.primary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(localization?.translate('cancel') ?? 'Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                final amount = double.tryParse(amountController.text);
                if (amount != null && amount > 0) {
                  context.read<ContactBloc>().add(
                    UpdateContactTransactionEvent(
                      _transaction.copyWith(
                        type: selectedType,
                        amount: amount,
                        description: descriptionController.text.isNotEmpty
                            ? descriptionController.text
                            : null,
                        imagePath: _editImagePath,
                      ),
                    ),
                  );
                  Navigator.pop(context);
                }
              },
              child: Text(localization?.translate('update_transaction') ?? 'Update Transaction'),
            ),
          ],
        ),
      ),
    );
  }

  void _showDeleteConfirm() {
    final localization = AppLocalizations.of(context);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(localization?.translate('delete_transaction') ?? 'Delete Transaction'),
        content: Text(
          localization?.translate('delete_transaction_confirm') ??
              'Are you sure you want to delete this transaction?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(localization?.translate('cancel') ?? 'Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              context.read<ContactBloc>().add(
                    DeleteContactTransactionEvent(_transaction.id!),
                  );
              Navigator.pop(context);
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
            child: Text(localization?.translate('delete') ?? 'Delete'),
          ),
        ],
      ),
    );
  }
}
