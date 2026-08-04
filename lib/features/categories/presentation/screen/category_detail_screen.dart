import 'package:cash_notes/core/localization/app_localizations.dart';
import 'package:cash_notes/features/categories/domain/entities/CategoryEntity.dart';
import 'package:cash_notes/features/categories/presentation/bloc/category_bloc.dart';
import 'package:cash_notes/features/categories/presentation/bloc/category_event.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'add_edit_categories_screen.dart';

class CategoryDetailScreen extends StatefulWidget {
  final CategoryEntity category;

  const CategoryDetailScreen({super.key, required this.category});

  @override
  State<CategoryDetailScreen> createState() => _CategoryDetailScreenState();
}

class _CategoryDetailScreenState extends State<CategoryDetailScreen> {
  final Map<String, IconData> _availableIcons = {
    "shopping": Icons.shopping_cart,
    "food": Icons.restaurant,
    "transport": Icons.directions_car,
    "entertainment": Icons.movie,
    "health": Icons.local_hospital,
    "education": Icons.school,
    "utilities": Icons.electrical_services,
    "home": Icons.home,
    "travel": Icons.flight,
    "clothing": Icons.checkroom,
    "work": Icons.work,
    "fitness": Icons.fitness_center,
    "pets": Icons.pets,
    "gifts": Icons.card_giftcard,
    "bills": Icons.receipt,
    "savings": Icons.savings,
    "coffee": Icons.coffee,
    "gas": Icons.local_gas_station,
    "phone": Icons.phone,
    "internet": Icons.wifi,
    "insurance": Icons.security,
    "rent": Icons.house,
    "groceries": Icons.shopping_basket,
    "dining": Icons.restaurant_menu,
    "taxi": Icons.local_taxi,
    "bus": Icons.directions_bus,
    "train": Icons.train,
    "fuel": Icons.local_gas_station,
    "parking": Icons.local_parking,
    "hotel": Icons.hotel,
    "pharmacy": Icons.local_pharmacy,
    "doctor": Icons.medical_services,
    "books": Icons.menu_book,
    "music": Icons.music_note,
    "games": Icons.games,
    "sports": Icons.sports_soccer,
    "gym": Icons.fitness_center,
    "beauty": Icons.face,
    "haircut": Icons.content_cut,
    "laundry": Icons.local_laundry_service,
    "repair": Icons.build,
    "cleaning": Icons.cleaning_services,
    "garden": Icons.grass,
    "tools": Icons.handyman,
    "electronics": Icons.devices,
    "furniture": Icons.chair,
    "kitchen": Icons.kitchen,
    "bathroom": Icons.bathtub,
    "bedroom": Icons.bed,
    "office": Icons.business,
    "computer": Icons.computer,
    "mobile": Icons.smartphone,
    "camera": Icons.camera_alt,
    "watch": Icons.watch,
    "jewelry": Icons.diamond,
    "shoes": Icons.directions_walk,
    "bag": Icons.shopping_bag,
    "wallet": Icons.account_balance_wallet,
    "bank": Icons.account_balance,
    "atm": Icons.atm,
    "credit": Icons.credit_card,
    "loan": Icons.request_quote,
    "investment": Icons.trending_up,
    "tax": Icons.receipt_long,
    "charity": Icons.volunteer_activism,
    "donation": Icons.favorite,
    "subscription": Icons.subscriptions,
    "membership": Icons.card_membership,
    "license": Icons.badge,
    "fine": Icons.gavel,
    "legal": Icons.balance,
    "consulting": Icons.support_agent,
    "freelance": Icons.work_outline,
    "salary": Icons.payments,
    "bonus": Icons.card_giftcard,
    "commission": Icons.percent,
    "dividend": Icons.account_balance,
    "interest": Icons.trending_up,
    "rental": Icons.home_work,
    "business": Icons.business_center,
    "profit": Icons.monetization_on,
    "refund": Icons.money_off,
    "cashback": Icons.money,
    "reward": Icons.stars,
    "prize": Icons.emoji_events,
    "lottery": Icons.casino,
    "gambling": Icons.casino,
    "alcohol": Icons.local_bar,
    "cigarette": Icons.smoking_rooms,
    "party": Icons.celebration,
    "wedding": Icons.favorite,
    "birthday": Icons.cake,
    "holiday": Icons.beach_access,
    "vacation": Icons.flight_takeoff,
    "camping": Icons.nature,
    "hiking": Icons.hiking,
    "swimming": Icons.pool,
    "cycling": Icons.directions_bike,
    "running": Icons.directions_run,
    "yoga": Icons.self_improvement,
    "meditation": Icons.spa,
    "massage": Icons.spa,
    "therapy": Icons.psychology,
    "counseling": Icons.psychology,
    "emergency": Icons.emergency,
    "accident": Icons.car_crash,
    "repair_car": Icons.car_repair,
    "maintenance": Icons.settings,
    "upgrade": Icons.upgrade,
    "software": Icons.apps,
    "hardware": Icons.memory,
    "internet_bill": Icons.router,
    "streaming": Icons.play_circle,
    "newspaper": Icons.newspaper,
    "magazine": Icons.auto_stories,
  };

  @override
  Widget build(BuildContext context) {
    final iconData = _availableIcons[widget.category.icon] ?? Icons.category;
    final displayIconName = widget.category.icon.replaceAll('_', ' ').toUpperCase();

    return Scaffold(
      appBar: AppBar(
        title: Text(AppLocalizations.of(context)?.translate('category_details') ??
            'Category Details'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () {
              Navigator.of(context)
                  .push(
                    MaterialPageRoute(
                      builder: (_) =>
                          AddEditCategoriesScreen(category: widget.category),
                    ),
                  )
                  .then((_) => Navigator.of(context).pop());
            },
          ),
          IconButton(
            icon: const Icon(Icons.delete),
            onPressed: () => _showDeleteDialog(),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        CircleAvatar(
                          backgroundColor: Theme.of(context).colorScheme.primary.withValues(alpha: 0.2),
                          radius: 30,
                          child: Icon(
                            iconData,
                            color: Theme.of(context).colorScheme.primary,
                            size: 30,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                widget.category.name,
                                style: Theme.of(context)
                                    .textTheme
                                    .headlineSmall
                                    ?.copyWith(
                                      fontWeight: FontWeight.bold,
                                    ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                displayIconName,
                                style: Theme.of(context)
                                    .textTheme
                                    .titleMedium
                                    ?.copyWith(
                                      color: Theme.of(context).colorScheme.primary,
                                      fontWeight: FontWeight.w500,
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
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    _buildDetailRow(
                      AppLocalizations.of(context)?.translate('name') ?? 'Name',
                      widget.category.name,
                      Icons.label,
                    ),
                    const Divider(),
                    _buildDetailRow(
                      AppLocalizations.of(context)?.translate('icon') ?? 'Icon',
                      displayIconName,
                      iconData,
                    ),
                    const Divider(),
                    _buildDetailRow(
                      AppLocalizations.of(context)?.translate('category_id') ?? 'Category ID',
                      widget.category.id?.toString() ?? 'N/A',
                      Icons.tag,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value, IconData icon) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        children: [
          Icon(icon, color: Theme.of(context).colorScheme.primary),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.outline,
                      ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showDeleteDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(
              AppLocalizations.of(context)?.translate('delete') ?? 'Delete'),
          content: Text(AppLocalizations.of(context)
                  ?.translate('delete_category_confirm') ??
              'Are you sure you want to delete this category?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(AppLocalizations.of(context)?.translate('cancel') ??
                  'Cancel'),
            ),
            TextButton(
              onPressed: () {
                if (widget.category.id != null) {
                  context
                      .read<CategoryBloc>()
                      .add(DeleteCategoryEvent(widget.category.id!));
                  Navigator.of(context).pop(); // Close dialog
                  Navigator.of(context).pop(); // Close detail screen
                }
              },
              child: Text(
                AppLocalizations.of(context)?.translate('delete') ?? 'Delete',
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ),
          ],
        );
      },
    );
  }
}