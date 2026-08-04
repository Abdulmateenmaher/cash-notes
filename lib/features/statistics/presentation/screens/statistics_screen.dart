import 'package:cash_notes/core/localization/app_localizations.dart';
import 'package:cash_notes/core/widgets/custom_app_bar.dart';
import 'package:cash_notes/features/expenses/presentation/screens/expense_statistics_screen.dart';
import 'package:cash_notes/features/income/presentation/screens/income_statistics_screen.dart';
import 'package:flutter/material.dart';

class StatisticsScreen extends StatefulWidget {
  final ScrollController? scrollController;

  const StatisticsScreen({super.key, this.scrollController});

  @override
  State<StatisticsScreen> createState() => _StatisticsScreenState();
}

class _StatisticsScreenState extends State<StatisticsScreen>
    with TickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        title: AppLocalizations.of(context)?.translate('statistics') ?? 'Statistics',
      ),
      body: Column(
        children: [
          TabBar(
            controller: _tabController,
            tabs: [
              Tab(
                text: AppLocalizations.of(context)?.translate('expenses') ??
                    'Expenses',
                icon: const Icon(Icons.trending_down),
              ),
              Tab(
                text:
                    AppLocalizations.of(context)?.translate('income') ?? 'Income',
                icon: const Icon(Icons.trending_up),
              ),
            ],
          ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: const [ExpenseStatisticsScreen(), IncomeStatisticsScreen()],
            ),
          ),
        ],
      ),
      // bottomNavigationBar is removed to place the TabBar at the top
    );
  }
}