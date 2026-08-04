import 'package:cash_notes/core/localization/app_localizations.dart';
import 'package:cash_notes/core/widgets/custom_app_bar.dart';
import 'package:cash_notes/features/contacts/presentation/screens/add_edit_contact_screen.dart';
import 'package:cash_notes/features/contacts/presentation/screens/contact_detail_screen.dart';
import 'package:cash_notes/features/contacts/presentation/widgets/contact_list_item.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/contact_bloc.dart';
import '../bloc/contact_event.dart';
import '../bloc/contact_state.dart';

class ContactsScreen extends StatefulWidget {
  final ScrollController? scrollController;

  const ContactsScreen({super.key, this.scrollController});

  @override
  State<ContactsScreen> createState() => _ContactsScreenState();
}

class _ContactsScreenState extends State<ContactsScreen> {
  final Set<int> _selectedItems = {};
  bool _isSelectionMode = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ContactBloc>().add(LoadContactsEvent());
    });
  }

  void _showMultiDeleteDialog() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Delete ${_selectedItems.length} contacts'),
        content: Text(
            'Are you sure you want to delete ${_selectedItems.length} selected contacts?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(
                AppLocalizations.of(context)?.translate('cancel') ?? 'Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(
                AppLocalizations.of(context)?.translate('delete') ?? 'Delete'),
          ),
        ],
      ),
    );
    if (confirm == true) {
      for (final id in _selectedItems) {
        context.read<ContactBloc>().add(DeleteContactEvent(id));
      }
      setState(() {
        _selectedItems.clear();
        _isSelectionMode = false;
      });
    }
  }

  void _toggleSelection(int id) {
    setState(() {
      if (_selectedItems.contains(id)) {
        _selectedItems.remove(id);
        if (_selectedItems.isEmpty) {
          _isSelectionMode = false;
        }
      } else {
        _selectedItems.add(id);
      }
    });
  }

  void _startSelectionMode(int id) {
    setState(() {
      _isSelectionMode = true;
      _selectedItems.add(id);
    });
  }

  void _exitSelectionMode() {
    setState(() {
      _isSelectionMode = false;
      _selectedItems.clear();
    });
  }

  void _selectAllItems() {
    if (context.read<ContactBloc>().state is! ContactLoaded) return;

    final state = context.read<ContactBloc>().state as ContactLoaded;
    final allItemsSelected = _selectedItems.length == state.contacts.length;

    setState(() {
      if (allItemsSelected) {
        _selectedItems.clear();
      } else {
        _selectedItems.clear();
        for (var contact in state.contacts) {
          _selectedItems.add(contact.id!);
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    List<Widget>? actions = _isSelectionMode
        ? [
            IconButton(
              icon: Icon(
                context.read<ContactBloc>().state is ContactLoaded &&
                        _selectedItems.length ==
                            (context.read<ContactBloc>().state as ContactLoaded)
                                .contacts
                                .length &&
                        (context.read<ContactBloc>().state as ContactLoaded)
                                .contacts
                                .isNotEmpty
                    ? Icons.deselect
                    : Icons.select_all,
              ),
              onPressed: _selectAllItems,
              tooltip: context.read<ContactBloc>().state is ContactLoaded &&
                      _selectedItems.length ==
                          (context.read<ContactBloc>().state as ContactLoaded)
                              .contacts
                              .length &&
                      (context.read<ContactBloc>().state as ContactLoaded)
                          .contacts
                          .isNotEmpty
                  ? 'Deselect All'
                  : 'Select All',
            ),
            IconButton(
              icon: const Icon(Icons.delete),
              onPressed: _selectedItems.isNotEmpty
                  ? _showMultiDeleteDialog
                  : null,
            ),
          ]
        : null;

    return Scaffold(
      appBar: AppBar(
        title: _isSelectionMode
            ? Text('${_selectedItems.length} selected')
            : Text(AppLocalizations.of(context)?.translate('contacts') ??
                'Contacts'),
        leading: _isSelectionMode
            ? IconButton(
                icon: const Icon(Icons.close),
                onPressed: _exitSelectionMode,
              )
            : null,
        actions: actions,
      ),
      body: BlocBuilder<ContactBloc, ContactState>(
        buildWhen: (previous, current) {
          if (current is ContactLoading) {
            return previous is ContactInitial;
          }
          return current is ContactLoaded || current is ContactError;
        },
        builder: (context, state) {
          if (state is ContactLoading || state is ContactInitial) {
            return const Center(child: CircularProgressIndicator());
          } else if (state is ContactLoaded) {
            if (state.contacts.isEmpty) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.people_outline,
                      size: 64,
                      color: colorScheme.outline,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      AppLocalizations.of(context)
                              ?.translate('no_contacts') ??
                          'No contacts yet',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${AppLocalizations.of(context)?.translate('tap_add_first') ?? 'Tap the + button to add your first'} ${AppLocalizations.of(context)?.translate('contact').toLowerCase() ?? 'contact'}',
                      style: Theme.of(context)
                          .textTheme
                          .bodyMedium
                          ?.copyWith(
                                color: colorScheme.outline,
                              ),
                    ),
                  ],
                ),
              );
            }

            return RefreshIndicator(
              onRefresh: () async {
                context.read<ContactBloc>().add(RefreshContactsEvent());
              },
              child: ListView.builder(
                controller: widget.scrollController,
                padding: const EdgeInsets.all(8),
                itemCount: state.contacts.length,
                itemBuilder: (context, index) {
                  final contact = state.contacts[index];
                  final isSelected = _selectedItems.contains(contact.id);
                  return GestureDetector(
                    onLongPress: () {
                      if (!_isSelectionMode) {
                        _startSelectionMode(contact.id!);
                      }
                    },
                    child: Container(
                      decoration: isSelected
                          ? BoxDecoration(
                              color: colorScheme.primaryContainer
                                  .withOpacity(0.1),
                              borderRadius: BorderRadius.circular(8),
                            )
                          : null,
                      child: ContactListItem(
                        contact: contact,
                        isSelected: isSelected,
                        isSelectionMode: _isSelectionMode,
                        onTap: () {
                          if (_isSelectionMode) {
                            _toggleSelection(contact.id!);
                          } else {
                            Navigator.of(context)
                                .push(
                              MaterialPageRoute(
                                builder: (_) => ContactDetailScreen(
                                    contact: contact),
                              ),
                            )
                                .then((_) => context
                                    .read<ContactBloc>()
                                    .add(LoadContactsEvent()));
                          }
                        },
                      ),
                    ),
                  );
                },
              ),
            );
          } else if (state is ContactError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.error_outline,
                    size: 64,
                    color: colorScheme.error,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Error',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    state.message,
                    style: Theme.of(context).textTheme.bodyMedium,
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            );
          }

          return const Center(child: CircularProgressIndicator());
        },
      ),
      floatingActionButton: _isSelectionMode
          ? null
          : FloatingActionButton(
              onPressed: () {
                Navigator.of(context)
                    .push(
                  MaterialPageRoute(
                    builder: (_) => const AddEditContactScreen(),
                  ),
                )
                .then((_) => context
                    .read<ContactBloc>()
                    .add(LoadContactsEvent()));
              },
              child: const Icon(Icons.add),
            ),
    );
  }
}