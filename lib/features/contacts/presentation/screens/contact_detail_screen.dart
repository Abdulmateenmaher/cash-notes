import 'dart:io';
import 'package:cash_notes/core/constants/calendars.dart';
import 'package:cash_notes/core/database/database_manager.dart';
import 'package:cash_notes/core/localization/app_localizations.dart';
import 'package:cash_notes/core/services/contact_export_service.dart';
import 'package:cash_notes/core/services/image_picker_service.dart';
import 'package:cash_notes/core/services/settings_service.dart';
import 'package:cash_notes/core/utils/date_converter.dart';
import 'package:cash_notes/core/utils/file_operation_helper.dart';
import 'package:cash_notes/features/contacts/domain/entities/contact_entity.dart';
import 'package:cash_notes/features/contacts/domain/entities/contact_transaction_entity.dart';
import 'package:cash_notes/features/contacts/presentation/bloc/contact_bloc.dart';
import 'package:cash_notes/features/contacts/presentation/bloc/contact_event.dart';
import 'package:cash_notes/features/contacts/presentation/bloc/contact_state.dart';
import 'package:cash_notes/features/contacts/presentation/screens/add_edit_contact_screen.dart';
import 'package:cash_notes/features/contacts/presentation/screens/contact_transaction_detail_screen.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/services.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

class ContactDetailScreen extends StatefulWidget {
  final ContactEntity contact;

  const ContactDetailScreen({super.key, required this.contact});

  @override
  State<ContactDetailScreen> createState() => _ContactDetailScreenState();
}

class _ContactDetailScreenState extends State<ContactDetailScreen> {
  List<ContactTransactionEntity> _transactions = [];
  final GlobalKey<ScaffoldMessengerState> _scaffoldKey = GlobalKey<ScaffoldMessengerState>();
  final ImagePickerService _imageService = ImagePickerService();
  String? _contactImagePath;
  CalendarType _calendarType = CalendarType.shamsi;
  static const _platformChannel = MethodChannel('com.cashnotes.app/file_operations');

  @override
  void initState() {
    super.initState();
    _contactImagePath = widget.contact.imagePath;
    _loadTransactions();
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

  void _loadTransactions() {
    if (!mounted) return;
    context.read<ContactBloc>().add(LoadContactTransactionsEvent(widget.contact.id!));
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final localization = AppLocalizations.of(context);

    return Scaffold(
      key: _scaffoldKey,
      appBar: AppBar(
        title: Text(widget.contact.name),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => AddEditContactScreen(contact: widget.contact),
                ),
               ).then((_) async {
                 _loadTransactions();
                 final updatedContact = await DatabaseManager().contactsDatabaseHelper.readContact(widget.contact.id!);
                 if (updatedContact != null && mounted) {
                   setState(() {
                     _contactImagePath = updatedContact['image_path'];
                   });
                 } else if (mounted) {
                   setState(() {});
                 }
               });
            },
            tooltip: localization?.translate('edit_contact') ?? 'Edit Contact',
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: BlocListener<ContactBloc, ContactState>(
              listener: (context, state) {
                if (state is ContactActionSuccess) {
                  _scaffoldKey.currentState?.showSnackBar(
                    SnackBar(content: Text(state.message), backgroundColor: colorScheme.secondary),
                  );
                  _loadTransactions();
                } else if (state is ContactError) {
                  _scaffoldKey.currentState?.showSnackBar(
                    SnackBar(content: Text(state.message), backgroundColor: colorScheme.error),
                  );
                } else if (state is ContactTransactionsLoaded) {
                  setState(() {
                    _transactions = state.transactions;
                  });
                } else if (state is ContactImageUpdated) {
                  setState(() {
                    _contactImagePath = state.imagePath;
                  });
                } else if (state is ContactImageUpdating) {
                  // Show loading indicator
                }
              },
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Center(
                              child: GestureDetector(
                                onTap: _showContactImagePicker,
                                child: Stack(
                                  children: [
                                    CircleAvatar(
                                      radius: 50,
                                      backgroundColor: colorScheme.primaryContainer,
                                      backgroundImage: _buildContactImageProvider(),
                                      child: _buildContactImageProvider() == null
                                          ? Text(
                                              widget.contact.name.isNotEmpty
                                                  ? widget.contact.name[0].toUpperCase()
                                                  : '?',
                                              style: TextStyle(
                                                fontSize: 24,
                                                fontWeight: FontWeight.bold,
                                                color: colorScheme.onPrimaryContainer,
                                              ),
                                            )
                                          : null,
                                    ),
                                    Positioned(
                                      bottom: 0,
                                      right: 0,
                                      child: Container(
                                        decoration: BoxDecoration(
                                          color: colorScheme.primary,
                                          shape: BoxShape.circle,
                                        ),
                                        padding: const EdgeInsets.all(6),
                                        child: Icon(
                                          Icons.edit,
                                          size: 16,
                                          color: colorScheme.onPrimary,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(height: 16),
                            Center(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  Text(
                                    widget.contact.name,
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleLarge
                                        ?.copyWith(fontWeight: FontWeight.bold),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    _getContactTypeLabel(widget.contact.type, localization),
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodyMedium
                                        ?.copyWith(
                                          color: colorScheme.onSurfaceVariant,
                                        ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 16),
                            if (widget.contact.phone != null &&
                                widget.contact.phone!.isNotEmpty) ...[
                              Row(
                                children: [
                                  Icon(Icons.phone, size: 20, color: colorScheme.primary),
                                  const SizedBox(width: 8),
                                  Text(widget.contact.phone!),
                                ],
                              ),
                              const SizedBox(height: 8),
                            ],
                            if (widget.contact.email != null &&
                                widget.contact.email!.isNotEmpty) ...[
                              Row(
                                children: [
                                  Icon(Icons.email, size: 20, color: colorScheme.primary),
                                  const SizedBox(width: 8),
                                  Text(widget.contact.email!),
                                ],
                              ),
                              const SizedBox(height: 8),
                            ],
                            if (widget.contact.address != null &&
                                widget.contact.address!.isNotEmpty) ...[
                              Row(
                                children: [
                                  Icon(Icons.location_on, size: 20, color: colorScheme.primary),
                                  const SizedBox(width: 8),
                                  Expanded(child: Text(widget.contact.address!)),
                                ],
                              ),
                              const SizedBox(height: 8),
                            ],
                            const Divider(height: 1),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  localization?.translate('contact_balance') ?? 'Balance',
                                  style: const TextStyle(fontWeight: FontWeight.w600),
                                ),
                                Text(
                                  widget.contact.balance.toStringAsFixed(2),
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: widget.contact.balance >= 0
                                        ? colorScheme.secondary
                                        : colorScheme.error,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              localization?.translate('actions') ?? 'Actions',
                              style: Theme.of(context)
                                  .textTheme
                                  .titleMedium
                                  ?.copyWith(fontWeight: FontWeight.w600),
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                Expanded(
                                  child: ElevatedButton.icon(
                                    onPressed: _showCreditDialog,
                                    icon: const Icon(Icons.arrow_upward),
                                    label: Text(
                                      localization?.translate('credit') ?? 'Credit',
                                    ),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: colorScheme.secondary,
                                      foregroundColor: colorScheme.onSecondary,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: ElevatedButton.icon(
                                    onPressed: _showDebitDialog,
                                    icon: const Icon(Icons.arrow_downward),
                                    label: Text(
                                      localization?.translate('debit') ?? 'Debit',
                                    ),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: colorScheme.error,
                                      foregroundColor: colorScheme.onError,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            SizedBox(
                              width: double.infinity,
                              child: OutlinedButton.icon(
                                onPressed: _showDeleteConfirmDialog,
                                icon: const Icon(Icons.delete_outline),
                                label: Text(
                                  localization?.translate('delete_contact') ?? 'Delete Contact',
                                ),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: colorScheme.error,
                                  side: BorderSide(color: colorScheme.error),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    if (_transactions.isEmpty)
                      Center(
                        child: Padding(
                          padding: const EdgeInsets.all(32.0),
                          child: Column(
                            children: [
                              Icon(Icons.receipt_long_outlined, size: 48, color: colorScheme.onSurfaceVariant),
                              const SizedBox(height: 16),
                              Text(
                                localization?.translate('no_transactions') ?? 'No transactions yet',
                                style: TextStyle(color: colorScheme.onSurfaceVariant),
                              ),
                            ],
                          ),
                        ),
                      )
                    else
                      ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: _transactions.length,
                        itemBuilder: (context, index) {
                          final transaction = _transactions[index];
                          return Dismissible(
                            key: Key('transaction_${transaction.id}'),
                            direction: DismissDirection.endToStart,
                            confirmDismiss: (direction) async {
                              return await _showDeleteTransactionDialog(transaction) ?? false;
                            },
                            background: Container(
                              color: colorScheme.error,
                              alignment: Alignment.centerRight,
                              padding: const EdgeInsets.symmetric(horizontal: 20),
                              child: Icon(Icons.delete, color: colorScheme.onError),
                            ),
                             child: Card(
                               margin: const EdgeInsets.symmetric(vertical: 4),
                               child: ListTile(
                                 onTap: () {
                                   Navigator.of(context).push(
                                     MaterialPageRoute(
                                       builder: (_) => ContactTransactionDetailScreen(
                                         transaction: transaction,
                                         contact: widget.contact,
                                       ),
                                     ),
                                   );
                                 },
                                 leading: Stack(
                                   children: [
                                     CircleAvatar(
                                       backgroundColor: transaction.type == 'credit'
                                           ? colorScheme.secondary
                                           : colorScheme.error,
                                       child: Icon(
                                         transaction.type == 'credit'
                                             ? Icons.arrow_upward
                                             : Icons.arrow_downward,
                                         color: colorScheme.onSecondary,
                                       ),
                                     ),
                                     if (transaction.imagePath != null && transaction.imagePath!.isNotEmpty)
                                       Positioned(
                                         bottom: 0,
                                         right: 0,
                                         child: Icon(
                                           Icons.image,
                                           size: 10,
                                           color: colorScheme.onSurface,
                                         ),
                                       ),
                                   ],
                                 ),
                                title: Text(
                                  '${transaction.type == 'credit' ? (localization?.translate('credit') ?? 'Credit') : (localization?.translate('debit') ?? 'Debit')}: ${transaction.amount.toStringAsFixed(2)}',
                                  style: const TextStyle(fontWeight: FontWeight.w600),
                                ),
                                subtitle: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    if (transaction.description != null && transaction.description!.isNotEmpty)
                                      Text(transaction.description!),
                                    Text(
                                      '${localization?.translate('transaction_date') ?? 'Date'}: ${_formatTransactionDate(transaction.date)}',
                                      style: TextStyle(fontSize: 12, color: colorScheme.onSurfaceVariant),
                                    ),
                                  ],
                                ),
                                trailing: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    IconButton(
                                      icon: const Icon(Icons.edit_outlined),
                                      onPressed: () => _showEditTransactionDialog(transaction),
                                    ),
                                    IconButton(
                                      icon: const Icon(Icons.delete_outlined),
                                      onPressed: () async {
                                        if (await _showDeleteTransactionDialog(transaction) ?? false) {
                                          context.read<ContactBloc>().add(
                                                DeleteContactTransactionEvent(transaction.id!),
                                              );
                                        }
                                      },
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                  ],
                ),
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: colorScheme.surface,
              border: Border(top: BorderSide(color: colorScheme.outline.withOpacity(0.12))),
            ),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => _generatePdfReport(colorScheme, localization),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  localization?.translate('generate_pdf_report') ?? 'Print Report',
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _getContactTypeLabel(String type, AppLocalizations? localization) {
    switch (type) {
      case 'person':
        return localization?.translate('contact_type_person') ?? 'Person';
      case 'business':
        return localization?.translate('contact_type_business') ?? 'Business';
      case 'vendor':
        return localization?.translate('contact_type_vendor') ?? 'Vendor';
      case 'customer':
        return localization?.translate('contact_type_customer') ?? 'Customer';
      default:
        return _capitalize(type);
    }
  }

  static String _capitalize(String s) {
    if (s.isEmpty) return s;
    return '${s[0].toUpperCase()}${s.substring(1)}';
  }

  void _showCreditDialog() {
    final amountController = TextEditingController();
    final descriptionController = TextEditingController();
    String? transactionImagePath;
    final localization = AppLocalizations.of(context);

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(localization?.translate('credit_contact') ?? 'Credit Contact'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: amountController,
                  keyboardType: TextInputType.numberWithOptions(decimal: true),
                  decoration: InputDecoration(
                    labelText: localization?.translate('amount') ?? 'Amount',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: descriptionController,
                  decoration: InputDecoration(
                    labelText: localization?.translate('description') ?? 'Description',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    GestureDetector(
                      onTap: () => _showTransactionImagePicker(setDialogState, (path) {
                        transactionImagePath = path;
                      }),
                      child: Stack(
                        children: [
                          CircleAvatar(
                            radius: 35,
                            backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                            backgroundImage: transactionImagePath != null
                                ? FileImage(File(transactionImagePath!))
                                : null,
                            child: transactionImagePath == null
                                ? const Icon(Icons.image, size: 24)
                                : null,
                          ),
                          Positioned(
                            bottom: 0,
                            right: 0,
                            child: Icon(
                              transactionImagePath != null
                                  ? Icons.edit
                                  : Icons.add_a_photo,
                              size: 14,
                              color: Theme.of(context).colorScheme.primary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                if (transactionImagePath != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      localization?.translate('transaction_image') ?? 'Transaction Image',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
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
                        CreditContactEvent(
                          widget.contact.id!,
                          amount,
                          descriptionController.text.isNotEmpty
                              ? descriptionController.text
                              : null,
                          imagePath: transactionImagePath,
                        ),
                      );
                  Navigator.pop(context);
                }
              },
              child: Text(localization?.translate('credit') ?? 'Credit'),
            ),
          ],
        ),
      ),
    );
  }

  void _showDebitDialog() {
    final amountController = TextEditingController();
    final descriptionController = TextEditingController();
    String? transactionImagePath;
    final localization = AppLocalizations.of(context);

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(localization?.translate('debit_contact') ?? 'Debit Contact'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: amountController,
                  keyboardType: TextInputType.numberWithOptions(decimal: true),
                  decoration: InputDecoration(
                    labelText: localization?.translate('amount') ?? 'Amount',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: descriptionController,
                  decoration: InputDecoration(
                    labelText: localization?.translate('description') ?? 'Description',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    GestureDetector(
                      onTap: () => _showTransactionImagePicker(setDialogState, (path) {
                        transactionImagePath = path;
                      }),
                      child: Stack(
                        children: [
                          CircleAvatar(
                            radius: 35,
                            backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                            backgroundImage: transactionImagePath != null
                                ? FileImage(File(transactionImagePath!))
                                : null,
                            child: transactionImagePath == null
                                ? const Icon(Icons.image, size: 24)
                                : null,
                          ),
                          Positioned(
                            bottom: 0,
                            right: 0,
                            child: Icon(
                              transactionImagePath != null
                                  ? Icons.edit
                                  : Icons.add_a_photo,
                              size: 14,
                              color: Theme.of(context).colorScheme.primary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                if (transactionImagePath != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      localization?.translate('transaction_image') ?? 'Transaction Image',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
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
                        DebitContactEvent(
                          widget.contact.id!,
                          amount,
                          descriptionController.text.isNotEmpty
                              ? descriptionController.text
                              : null,
                          imagePath: transactionImagePath,
                        ),
                      );
                  Navigator.pop(context);
                }
              },
              child: Text(localization?.translate('debit') ?? 'Debit'),
            ),
          ],
        ),
      ),
    );
  }

  void _showEditTransactionDialog(ContactTransactionEntity transaction) {
    final amountController = TextEditingController(text: transaction.amount.toString());
    final descriptionController = TextEditingController(text: transaction.description ?? '');
    String selectedType = transaction.type;
    String? transactionImagePath = transaction.imagePath;
    final localization = AppLocalizations.of(context);

    Future<String?> _pickTransactionImage() async {
      final service = ImagePickerService();
      final path = await service.pickAndSaveImage(ImageSource.gallery, subdirectory: 'transaction_images');
      return path;
    }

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
                        onSelected: (selected) {
                          setDialogState(() {
                            selectedType = 'credit';
                          });
                        },
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: ChoiceChip(
                        label: Text(localization?.translate('debit') ?? 'Debit'),
                        selected: selectedType == 'debit',
                        onSelected: (selected) {
                          setDialogState(() {
                            selectedType = 'debit';
                          });
                        },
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
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: descriptionController,
                  decoration: InputDecoration(
                    labelText: localization?.translate('description') ?? 'Description',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    GestureDetector(
                      onTap: () async {
                        final path = await _pickTransactionImage();
                        if (path != null) {
                          setDialogState(() {
                            transactionImagePath = path;
                          });
                        }
                      },
                      child: Stack(
                        children: [
                          CircleAvatar(
                            radius: 35,
                            backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                            backgroundImage: transactionImagePath != null
                                ? FileImage(File(transactionImagePath!))
                                : null,
                            child: transactionImagePath == null
                                ? const Icon(Icons.image, size: 24)
                                : null,
                          ),
                          Positioned(
                            bottom: 0,
                            right: 0,
                            child: Icon(
                              transactionImagePath != null
                                  ? Icons.edit
                                  : Icons.add_a_photo,
                              size: 14,
                              color: Theme.of(context).colorScheme.primary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                if (transactionImagePath != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      localization?.translate('transaction_image') ?? 'Transaction Image',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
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
                          transaction.copyWith(
                            type: selectedType,
                            amount: amount,
                            description: descriptionController.text.isNotEmpty
                                ? descriptionController.text
                                : null,
                            imagePath: transactionImagePath,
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

  void _showDeleteConfirmDialog() {
    final localization = AppLocalizations.of(context);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(localization?.translate('delete_contact') ?? 'Delete Contact'),
        content: Text(
            localization?.translate('delete_contact_confirm') ??
                'Are you sure you want to delete this contact?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(localization?.translate('cancel') ?? 'Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              context.read<ContactBloc>().add(
                    DeleteContactEvent(widget.contact.id!),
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

  Future<bool?> _showDeleteTransactionDialog(ContactTransactionEntity transaction) {
    final localization = AppLocalizations.of(context);
    final colorScheme = Theme.of(context).colorScheme;
    return showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(localization?.translate('delete_transaction') ?? 'Delete Transaction'),
        content: Text(
          localization?.translate('delete_transaction_confirm') ??
              'Are you sure you want to delete this transaction?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(localization?.translate('cancel') ?? 'Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: colorScheme.error,
            ),
            child: Text(localization?.translate('delete') ?? 'Delete'),
          ),
        ],
      ),
    );
  }

  Future<void> _generatePdfReport(ColorScheme colorScheme, AppLocalizations? localization) async {
    try {
      final calendarType = await SettingsService.getCalendar();
      final exportService = ContactExportService();
      String? selectedDirectory = await _getDefaultExportDirectory();
      final fileNameController = TextEditingController(
       text: '${widget.contact.name}_${DateTime.now().toString().replaceAll(RegExp(r'[^0-9]'), '_').substring(0, 19)}.pdf',
);

      await showDialog<bool>(
        context: context,
        builder: (context) => StatefulBuilder(
          builder: (context, setDialogState) => AlertDialog(
            title: Text(localization?.translate('export_options') ?? 'Export Options'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  localization?.translate('file_name') ?? 'File Name',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: fileNameController,
                  decoration: InputDecoration(
                    labelText: localization?.translate('rename') ?? 'Rename',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  localization?.translate('save_to_folder') ?? 'Save to Folder',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        selectedDirectory != null
                            ? selectedDirectory!
                            : (localization?.translate('no_folder_selected') ?? 'No folder selected'),
                        style: Theme.of(context).textTheme.bodySmall,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    TextButton.icon(
                      onPressed: () async {
                        try {
                          final directory = await FilePicker.getDirectoryPath();
                          if (directory != null && mounted) {
                            setDialogState(() {
                              selectedDirectory = directory;
                            });
                          }
                        } catch (e) {
                          if (mounted) {
                            _scaffoldKey.currentState?.showSnackBar(
                              SnackBar(
                                content: Text('${localization?.translate('select_folder_failed') ?? 'Failed to select folder'}: $e'),
                                backgroundColor: colorScheme.error,
                              ),
                            );
                          }
                        }
                      },
                      icon: const Icon(Icons.folder_open),
                      label: Text(localization?.translate('change') ?? 'Change'),
                    ),
                  ],
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text(localization?.translate('cancel') ?? 'Cancel'),
              ),
              OutlinedButton.icon(
                onPressed: () async {
                  try {
                    final pdfBytes = await exportService.previewReport(
                      contact: widget.contact,
                      transactions: _transactions,
                      calendarType: calendarType,
                    );
                    if (!mounted) return;
                    
                    File tempFile;
                    try {
                      final externalCaches = await getExternalCacheDirectories();
                      if (externalCaches != null && externalCaches.isNotEmpty) {
                        tempFile = File('${externalCaches.first.path}/contact_report_preview_${DateTime.now().millisecondsSinceEpoch}.pdf');
                      } else {
                        final tempDir = await getTemporaryDirectory();
                        tempFile = File('${tempDir.path}/contact_report_preview_${DateTime.now().millisecondsSinceEpoch}.pdf');
                      }
                    } catch (e) {
                      final tempDir = await getTemporaryDirectory();
                      tempFile = File('${tempDir.path}/contact_report_preview_${DateTime.now().millisecondsSinceEpoch}.pdf');
                    }
                    
                    await tempFile.writeAsBytes(pdfBytes);
                    
                    try {
                      await _platformChannel.invokeMethod('openFile', {'filePath': tempFile.path});
                    } on PlatformException catch (e) {
                      if (mounted) {
                        _scaffoldKey.currentState?.showSnackBar(
                          SnackBar(
                            content: Text('${localization?.translate('pdf_preview_failed') ?? 'Failed to open PDF preview'}: ${e.message}'),
                            backgroundColor: colorScheme.error,
                          ),
                        );
                      }
                    }
                  } catch (e) {
                    if (mounted) {
                      _scaffoldKey.currentState?.showSnackBar(
                        SnackBar(
                          content: Text('${localization?.translate('pdf_preview_failed') ?? 'Failed to open PDF preview'}: $e'),
                          backgroundColor: colorScheme.error,
                        ),
                      );
                    }
                  }
                },
                icon: const Icon(Icons.open_in_new),
                label: Text(localization?.translate('preview_pdf') ?? 'Preview PDF'),
              ),
              ElevatedButton.icon(
                onPressed: selectedDirectory == null
                    ? null
                    : () async {
                        try {
                          final customFileName = fileNameController.text.isNotEmpty ? fileNameController.text : null;
                          final filePath = await exportService.generateContactTransactionReport(
                            contact: widget.contact,
                            transactions: _transactions,
                            calendarType: calendarType,
                            fileName: customFileName,
                            saveDirectory: selectedDirectory,
                          );
                          if (!mounted) return;
                          Navigator.pop(context, true);
                          _scaffoldKey.currentState?.showSnackBar(
                            SnackBar(
                              content: Text('${localization?.translate('report_generated_successfully') ?? 'Report generated successfully'}: $filePath'),
                              backgroundColor: colorScheme.secondary,
                              action: SnackBarAction(
                                label: localization?.translate('open_folder') ?? 'Open Folder',
                                onPressed: () async {
                                  final directory = p.dirname(filePath);
                                  await FileOperationHelper.openDirectory(directory);
                                },
                              ),
                            ),
                          );
                        } catch (e) {
                          if (!mounted) return;
                          _scaffoldKey.currentState?.showSnackBar(
                            SnackBar(
                              content: Text('${localization?.translate('report_generation_failed') ?? 'Failed to generate report'}: $e'),
                              backgroundColor: colorScheme.error,
                            ),
                          );
                        }
                      },
                icon: const Icon(Icons.picture_as_pdf),
                label: Text(localization?.translate('generate_report') ?? 'Generate Report'),
              ),
            ],
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      _scaffoldKey.currentState?.showSnackBar(
        SnackBar(
          content: Text('${localization?.translate('report_generation_failed') ?? 'Failed to generate report'}: $e'),
          backgroundColor: colorScheme.error,
        ),
      );
    }
  }

  Future<String?> _getDefaultExportDirectory() async {
    if (Platform.isAndroid) {
      try {
        final externalStorage = await getExternalStorageDirectory();
        if (externalStorage != null) {
          final documentsPath = p.join(p.dirname(p.dirname(p.dirname(p.dirname(externalStorage.path)))), 'Documents', 'Cache Notes');
          final dir = Directory(documentsPath);
          if (!await dir.exists()) {
            await dir.create(recursive: true);
          }
          return documentsPath;
        }
      } catch (e) {
        print('Could not get external storage directory: $e');
      }
    }
    final appDocDir = await getApplicationDocumentsDirectory();
    final cacheNotesDir = Directory(p.join(appDocDir.path, 'Cache Notes'));
    if (!await cacheNotesDir.exists()) {
      await cacheNotesDir.create(recursive: true);
    }
    return cacheNotesDir.path;
  }

  String _formatTransactionDate(DateTime date) {
    return DateConverter.formatDate(date, _calendarType);
  }

  ImageProvider? _buildContactImageProvider() {
    if (_contactImagePath == null || _contactImagePath!.isEmpty) return null;
    final file = File(_contactImagePath!);
    if (file.existsSync()) {
      return FileImage(file);
    }
    return null;
  }

  void _showContactImagePicker() {
    final localization = AppLocalizations.of(context);
    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: Text(localization?.translate('choose_from_gallery') ?? 'Choose from Gallery'),
              onTap: () {
                Navigator.pop(context);
                _pickAndSaveContactImage(ImageSource.gallery);
              },
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: Text(localization?.translate('take_photo') ?? 'Take Photo'),
              onTap: () {
                Navigator.pop(context);
                _pickAndSaveContactImage(ImageSource.camera);
              },
            ),
            if (_contactImagePath != null && _contactImagePath!.isNotEmpty)
              ListTile(
                leading: const Icon(Icons.delete_outline),
                title: Text(localization?.translate('remove_image') ?? 'Remove Image'),
                onTap: () {
                  Navigator.pop(context);
                  _removeContactImage();
                },
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickAndSaveContactImage(ImageSource source) async {
    final path = await _imageService.pickAndSaveImage(source);
    if (path != null) {
      context.read<ContactBloc>().add(UpdateContactImageEvent(widget.contact.id!, path));
    }
  }

  void _showTransactionImagePicker(Function setDialogState, Function(String?) onImagePicked) {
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
                  onImagePicked(path);
                  setDialogState(() {});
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
                  onImagePicked(path);
                  setDialogState(() {});
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  void _removeContactImage() {
    setState(() {
      _contactImagePath = null;
    });
    context.read<ContactBloc>().add(UpdateContactImageEvent(widget.contact.id!, null));
  }
}

extension StringCasingExtension on String {
  String get capitalize => '${this[0].toUpperCase()}${substring(1)}';
}