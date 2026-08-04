import 'package:cash_notes/core/widgets/custom_app_bar.dart';
import 'package:cash_notes/features/categories/presentation/screen/add_edit_categories_screen.dart';
import 'package:cash_notes/features/categories/presentation/screen/category_detail_screen.dart';
import 'package:cash_notes/core/localization/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/category_bloc.dart';
import '../bloc/category_event.dart';
import '../bloc/category_state.dart';
import '../widgets/CategoryListItem.dart';

class CategoriesScreen extends StatefulWidget {
  final ScrollController? scrollController;
  const CategoriesScreen({super.key, this.scrollController});

  @override
  State<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends State<CategoriesScreen> {
  final Set<int> _selectedItems = {};
  bool _isSelectionMode = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CategoryBloc>().add(LoadCategoriesEvent());
    });
  }

  void _showMultiDeleteDialog() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Delete ${_selectedItems.length} categories'),
        content: Text(
            'Are you sure you want to delete ${_selectedItems.length} selected categories?'),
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
        context.read<CategoryBloc>().add(DeleteCategoryEvent(id));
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
    if (context.read<CategoryBloc>().state is! CategoryLoaded) return;
    
    final state = context.read<CategoryBloc>().state as CategoryLoaded;
    final allItemsSelected = _selectedItems.length == state.categories.length;
    
    setState(() {
      if (allItemsSelected) {
        // Deselect all
        _selectedItems.clear();
      } else {
        // Select all
        _selectedItems.clear();
        for (var category in state.categories) {
          _selectedItems.add(category.id!);
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    List<Widget>? actions = _isSelectionMode ? [
      IconButton(
        icon: Icon(
          context.read<CategoryBloc>().state is CategoryLoaded &&
                  _selectedItems.length == (context.read<CategoryBloc>().state as CategoryLoaded).categories.length &&
                  (context.read<CategoryBloc>().state as CategoryLoaded).categories.isNotEmpty
              ? Icons.deselect
              : Icons.select_all,
        ),
        onPressed: _selectAllItems,
        tooltip: context.read<CategoryBloc>().state is CategoryLoaded &&
                _selectedItems.length == (context.read<CategoryBloc>().state as CategoryLoaded).categories.length &&
                (context.read<CategoryBloc>().state as CategoryLoaded).categories.isNotEmpty
            ? 'Deselect All'
            : 'Select All',
      ),
      IconButton(
        icon: const Icon(Icons.delete),
        onPressed: _selectedItems.isNotEmpty ? _showMultiDeleteDialog : null,
      ),
    ] : null;

    return Scaffold(
      appBar: AppBar(
        title: _isSelectionMode 
            ? Text('${_selectedItems.length} ${AppLocalizations.of(context)?.translate('selected') ?? 'selected'}')
            : Text(AppLocalizations.of(context)?.translate('categories') ?? 'Categories'),
        leading: _isSelectionMode 
            ? IconButton(
                icon: const Icon(Icons.close),
                onPressed: _exitSelectionMode,
              )
            : null,
        actions: actions,
      ),
      body: BlocBuilder<CategoryBloc, CategoryState>(
        builder: (context, state) {
          if (state is CategoryLoading) {
            // Loading state with pull-to-refresh
            return RefreshIndicator(
              onRefresh: () async {
                context.read<CategoryBloc>().add(RefreshCategoryEvent());
              },
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: const [
                  SizedBox(height: 200),
                  Center(child: CircularProgressIndicator()),
                ],
              ),
            );
          } else if (state is CategoryLoaded) {
            if (state.categories.isEmpty) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.category_outlined,
                      size: 64,
                      color: Theme.of(context).colorScheme.outline,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      AppLocalizations.of(context)
                              ?.translate('no_categories') ??
                          'No categories yet',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${AppLocalizations.of(context)?.translate('tap_add_first') ?? 'Tap the + button to add your first'} ${AppLocalizations.of(context)?.translate('category').toLowerCase() ?? 'category'}',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Theme.of(context).colorScheme.outline,
                          ),
                    ),
                  ],
                ),
              );
            }

            return RefreshIndicator(
              onRefresh: () async {
                context.read<CategoryBloc>().add(RefreshCategoryEvent());
              },
              child: ListView.builder(
                controller: widget.scrollController,
                padding: const EdgeInsets.all(8),
                itemCount: state.categories.length,
                itemBuilder: (context, index) {
                  final category = state.categories[index];
                  final isSelected = _selectedItems.contains(category.id);
                  return GestureDetector(
                    onLongPress: () {
                      if (!_isSelectionMode) {
                        _startSelectionMode(category.id!);
                      }
                    },
                    child: Container(
                      decoration: isSelected
                          ? BoxDecoration(
                              color: Theme.of(context)
                                  .primaryColor
                                  .withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(8),
                            )
                          : null,
                      child: CategoryListItem(
                        category: category,
                        isSelected: isSelected,
                        isSelectionMode: _isSelectionMode,
                        onTap: () {
                          if (_isSelectionMode) {
                            _toggleSelection(category.id!);
                          } else {
                            Navigator.of(context)
                                .push(
                                  MaterialPageRoute(
                                    builder: (_) => CategoryDetailScreen(
                                        category: category),
                                  ),
                                )
                                .then((_) => context
                                    .read<CategoryBloc>()
                                    .add(LoadCategoriesEvent()));
                          }
                        },
                      ),
                    ),
                  );
                },
              ),
            );
          } else if (state is CategoryError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.error_outline,
                    size: 64,
                    color: Theme.of(context).colorScheme.error,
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

          return const Center(child: Text('Something went wrong.'));
        },
      ),
      floatingActionButton: _isSelectionMode
          ? null
          : FloatingActionButton(
              onPressed: () {
                Navigator.of(context)
                    .push(
                      MaterialPageRoute(
                        builder: (_) => const AddEditCategoriesScreen(),
                      ),
                    )
                    .then((_) => context
                        .read<CategoryBloc>()
                        .add(LoadCategoriesEvent()));
              },
              child: const Icon(Icons.add),
            ),
    );
  }
}
