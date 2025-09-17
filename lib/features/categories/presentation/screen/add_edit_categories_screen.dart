import 'package:cash_notes/core/localization/app_localizations.dart';
import 'package:cash_notes/features/categories/domain/entities/CategoryEntity.dart';
import 'package:cash_notes/features/categories/presentation/bloc/category_bloc.dart';
import 'package:cash_notes/features/categories/presentation/bloc/category_event.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class AddEditCategoriesScreen extends StatefulWidget {
  final CategoryEntity? category;

  const AddEditCategoriesScreen({super.key, this.category});

  @override
  State<AddEditCategoriesScreen> createState() =>
      _AddEditCategoriesScreenState();
}

class _AddEditCategoriesScreenState extends State<AddEditCategoriesScreen> {
  final _formKey = GlobalKey<FormState>();
  late String _name;
  late String _icon;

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

  bool _showAllIcons = false;

  @override
  void initState() {
    super.initState();
    _name = widget.category?.name ?? '';
    _icon = widget.category?.icon ?? "shopping";
  }

  void _submit() {
    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();

      final category = CategoryEntity(
        id: widget.category?.id,
        name: _name,
        icon: _icon,
      );

      final bloc = context.read<CategoryBloc>();

      if (widget.category == null) {
        bloc.add(AddCategoryEvent(category));
      } else {
        bloc.add(UpdateCategoryEvent(category));
      }

      Navigator.of(context).pop(); // Close form after submit
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.category == null
            ? AppLocalizations.of(context)?.translate('add_category') ??
                'Add Category'
            : AppLocalizations.of(context)?.translate('edit_category') ??
                'Edit Category'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: <Widget>[
              // Name input
              TextFormField(
                initialValue: _name,
                textDirection: TextDirection.ltr,
                decoration: InputDecoration(
                  labelText:
                      AppLocalizations.of(context)?.translate('name') ?? 'Name',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return '${AppLocalizations.of(context)?.translate('please_enter') ?? 'Please enter'} ${AppLocalizations.of(context)?.translate('name')?.toLowerCase() ?? 'name'}';
                  }
                  return null;
                },
                onSaved: (value) => _name = value!,
              ),
              const SizedBox(height: 20),

              const SizedBox(height: 16),
              Text(
                AppLocalizations.of(context)?.translate('select_icon') ??
                    'Select Icon',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 16),

              // Selected icon display
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      _availableIcons[_icon],
                      size: 32,
                      color: Theme.of(context).colorScheme.onPrimaryContainer,
                    ),
                    const SizedBox(width: 12),
                    Text(
                      _icon.replaceAll('_', ' ').toUpperCase(),
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            color: Theme.of(context)
                                .colorScheme
                                .onPrimaryContainer,
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Grid of selectable icons
              Expanded(
                child: Column(
                  children: [
                    Expanded(
                      child: GridView.builder(
                        itemCount: _showAllIcons ? _availableIcons.length : 10,
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 4,
                          crossAxisSpacing: 8,
                          mainAxisSpacing: 8,
                          childAspectRatio: 1,
                        ),
                        itemBuilder: (context, index) {
                          String key = _availableIcons.keys.elementAt(index);
                          IconData iconData = _availableIcons[key]!;
                          bool isSelected = _icon == key;

                          return GestureDetector(
                            onTap: () => setState(() => _icon = key),
                            child: Container(
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? Theme.of(context)
                                        .colorScheme
                                        .primaryContainer
                                    : Theme.of(context).colorScheme.surface,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: isSelected
                                      ? Theme.of(context).colorScheme.primary
                                      : Theme.of(context)
                                          .colorScheme
                                          .outline
                                          .withValues(alpha: 0.3),
                                  width: isSelected ? 2 : 1,
                                ),
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    iconData,
                                    size: 28,
                                    color: isSelected
                                        ? Theme.of(context)
                                            .colorScheme
                                            .onPrimaryContainer
                                        : Theme.of(context)
                                            .colorScheme
                                            .onSurface,
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    key,
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodySmall
                                        ?.copyWith(
                                          fontSize: 10,
                                          color: isSelected
                                              ? Theme.of(context)
                                                  .colorScheme
                                                  .onPrimaryContainer
                                              : Theme.of(context)
                                                  .colorScheme
                                                  .onSurface,
                                          fontWeight: isSelected
                                              ? FontWeight.w600
                                              : FontWeight.normal,
                                        ),
                                    textAlign: TextAlign.center,
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    if (!_showAllIcons)
                      TextButton(
                        onPressed: () => setState(() => _showAllIcons = true),
                        child: Text(AppLocalizations.of(context)
                                ?.translate('see_more') ??
                            'See More'),
                      ),
                  ],
                ),
              ),

              const SizedBox(height: 20),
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
                    widget.category == null
                        ? AppLocalizations.of(context)
                                ?.translate('add_category') ??
                            'Add Category'
                        : AppLocalizations.of(context)?.translate('update') ??
                            'Update',
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.w600),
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
