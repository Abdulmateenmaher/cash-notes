import 'dart:io';
import 'package:cash_notes/core/localization/app_localizations.dart';
import 'package:cash_notes/features/contacts/domain/entities/contact_entity.dart';
import 'package:flutter/material.dart';

class ContactListItem extends StatelessWidget {
  final ContactEntity contact;
  final bool isSelected;
  final bool isSelectionMode;
  final VoidCallback onTap;

  const ContactListItem({
    super.key,
    required this.contact,
    this.isSelected = false,
    this.isSelectionMode = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final localization = AppLocalizations.of(context);

    return ListTile(
      leading: CircleAvatar(
        radius: 24,
        backgroundColor: colorScheme.primaryContainer,
        backgroundImage: _buildImageProvider(),
        child: _buildImageProvider() == null
            ? Text(
                contact.name.isNotEmpty ? contact.name[0].toUpperCase() : '?',
                style: TextStyle(
                  color: colorScheme.onPrimaryContainer,
                  fontWeight: FontWeight.bold,
                  fontSize: 20,
                ),
              )
            : null,
      ),
      title: Text(
        contact.name,
        style: const TextStyle(fontWeight: FontWeight.w600),
      ),
      subtitle: Text(
        '${_getContactTypeLabel(contact.type, localization)} • ${contact.balance.toStringAsFixed(2)}',
        style: TextStyle(
          color: colorScheme.onSurfaceVariant,
          fontSize: 12,
        ),
      ),
      trailing: isSelectionMode
          ? Checkbox(
              value: isSelected,
              onChanged: (_) => onTap(),
            )
          : Icon(Icons.chevron_right, color: colorScheme.onSurfaceVariant),
      onTap: onTap,
    );
  }

  ImageProvider? _buildImageProvider() {
    if (contact.imagePath == null || contact.imagePath!.isEmpty) return null;
    final file = File(contact.imagePath!);
    if (file.existsSync()) {
      return FileImage(file);
    }
    return null;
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
}