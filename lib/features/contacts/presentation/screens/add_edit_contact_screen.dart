import 'dart:io';
import 'package:cash_notes/core/localization/app_localizations.dart';
import 'package:cash_notes/core/services/image_picker_service.dart';
import 'package:cash_notes/features/contacts/domain/entities/contact_entity.dart';
import 'package:cash_notes/features/contacts/presentation/bloc/contact_bloc.dart';
import 'package:cash_notes/features/contacts/presentation/bloc/contact_event.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';

class AddEditContactScreen extends StatefulWidget {
  final ContactEntity? contact;

  const AddEditContactScreen({super.key, this.contact});

  @override
  State<AddEditContactScreen> createState() => _AddEditContactScreenState();
}

class _AddEditContactScreenState extends State<AddEditContactScreen> {
  final _formKey = GlobalKey<FormState>();
  late String _name;
  late String _phone;
  late String _email;
  late String _address;
  late String _type;
  String? _imagePath;

  final _typeOptions = [
  {'value': 'person', 'key': 'contact_type_person'},
  {'value': 'business', 'key': 'contact_type_business'},
  {'value': 'vendor', 'key': 'contact_type_vendor'},
  {'value': 'customer', 'key': 'contact_type_customer'},
];

  @override
  void initState() {
    super.initState();
    _name = widget.contact?.name ?? '';
    _phone = widget.contact?.phone ?? '';
    _email = widget.contact?.email ?? '';
    _address = widget.contact?.address ?? '';
    _type = widget.contact?.type ?? 'person';
    _imagePath = widget.contact?.imagePath;
  }

  Future<void> _pickImage(ImageSource source) async {
    final service = ImagePickerService();
    final path = await service.pickAndSaveImage(source);
    if (path != null) {
      setState(() {
        _imagePath = path;
      });
    }
  }

  void _showImagePickerOptions() {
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
                _pickImage(ImageSource.gallery);
              },
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: Text(localization?.translate('take_photo') ?? 'Take Photo'),
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.camera);
              },
            ),
            if (_imagePath != null && _imagePath!.isNotEmpty)
              ListTile(
                leading: const Icon(Icons.delete_outline),
                title: Text(localization?.translate('remove_image') ?? 'Remove Image'),
                onTap: () {
                  Navigator.pop(context);
                  setState(() {
                    _imagePath = null;
                  });
                },
              ),
          ],
        ),
      ),
    );
  }

  void _submit() {
    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();

      final contact = ContactEntity(
        id: widget.contact?.id,
        name: _name,
        phone: _phone.isNotEmpty ? _phone : null,
        email: _email.isNotEmpty ? _email : null,
        address: _address.isNotEmpty ? _address : null,
        type: _type,
        imagePath: _imagePath,
      );

      final bloc = context.read<ContactBloc>();

      if (widget.contact == null) {
        bloc.add(AddContactEvent(contact));
      } else {
        bloc.add(UpdateContactEvent(contact));
      }

      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.contact == null
            ? AppLocalizations.of(context)?.translate('add_contact') ??
                'Add Contact'
            : AppLocalizations.of(context)?.translate('edit_contact') ??
                'Edit Contact'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: <Widget>[
              TextFormField(
                initialValue: _name,
                decoration: InputDecoration(
                  labelText:
                      AppLocalizations.of(context)?.translate('name') ?? 'Name',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return '${AppLocalizations.of(context)?.translate('please_enter') ?? 'Please enter'} ${AppLocalizations.of(context)?.translate('name').toLowerCase() ?? 'name'}';
                  }
                  return null;
                },
                onSaved: (value) => _name = value!,
              ),
              const SizedBox(height: 16),
              TextFormField(
                initialValue: _phone,
                decoration: InputDecoration(
                  labelText: AppLocalizations.of(context)?.translate('phone') ??
                      'Phone',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onSaved: (value) => _phone = value ?? '',
              ),
              const SizedBox(height: 16),
              TextFormField(
                initialValue: _email,
                decoration: InputDecoration(
                  labelText:
                      AppLocalizations.of(context)?.translate('email') ?? 'Email',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onSaved: (value) => _email = value ?? '',
              ),
              const SizedBox(height: 16),
              TextFormField(
                initialValue: _address,
                decoration: InputDecoration(
                  labelText: AppLocalizations.of(context)
                          ?.translate('address') ??
                      'Address',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onSaved: (value) => _address = value ?? '',
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: _type,
                decoration: InputDecoration(
                  labelText:
                      AppLocalizations.of(context)?.translate('type') ?? 'Type',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                items: _typeOptions.map((type) {
                  return DropdownMenuItem(
                    value: type,
                    child: Text(type.capitalize),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    _type = value!;
                  });
                },
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  GestureDetector(
                    onTap: _showImagePickerOptions,
                    child: CircleAvatar(
                      radius: 50,
                      backgroundColor: colorScheme.primaryContainer,
                      backgroundImage: _imagePath != null && _imagePath!.isNotEmpty
                          ? FileImage(File(_imagePath!))
                          : null,
                      child: _imagePath == null || _imagePath!.isEmpty
                          ? const Icon(Icons.add_a_photo, size: 32)
                          : null,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                AppLocalizations.of(context)?.translate('select_image') ?? 'Select Image',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _submit,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    widget.contact == null
                        ? AppLocalizations.of(context)
                                  ?.translate('add_contact') ??
                            'Add Contact'
                        : AppLocalizations.of(context)?.translate('update') ?? 'Update',
                    style:
                        const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                ),
              ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

extension StringCasingExtension on String {
  String get capitalize => '${this[0].toUpperCase()}${substring(1)}';
}