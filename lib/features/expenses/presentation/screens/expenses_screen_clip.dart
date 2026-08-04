// ClipRect solution for summary widget overflow
// This file demonstrates the ClipRect approach to prevent RenderFlex overflow

import 'package:flutter/material.dart';

Widget buildClippedSummaryWidget(BuildContext context, Map<String, dynamic> data, String currency) {
  final totalBalance = data['totalBalance'] ?? 0.0;
  final totalExpenses = data['totalExpenses'] ?? 0.0;
  final remaining = totalBalance - totalExpenses;

  return Container(
    margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
    decoration: BoxDecoration(
      // Transparent background for summary widget
      borderRadius: BorderRadius.circular(12),
      border: Border.all(
        color: Theme.of(context).dividerColor.withOpacity(0.3),
        width: 0.5,
      ),
    ),
    child: ClipRect(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          Expanded(
            child: Column(
              children: [
                Text(
                  'Total Balance',
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                    fontSize: 8,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 0),
                Text(
                  '$currency${totalBalance.toStringAsFixed(2)}',
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurface,
                    fontSize: 7,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          Container(
            width: 1,
            height: 10, // Very compact divider
            color: Theme.of(context).dividerColor.withOpacity(0.3),
          ),
          Expanded(
            child: Column(
              children: [
                Text(
                  'Spent',
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                    fontSize: 8,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 0),
                Text(
                  '$currency${totalExpenses.toStringAsFixed(2)}',
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.error,
                    fontSize: 7,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          Container(
            width: 1,
            height: 10, // Very compact divider
            color: Theme.of(context).dividerColor.withOpacity(0.3),
          ),
          Expanded(
            child: Column(
              children: [
                Text(
                  'Remaining',
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                    fontSize: 8,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 0),
                Text(
                  '$currency${remaining.toStringAsFixed(2)}',
                  style: TextStyle(
                    color: remaining >= 0
                        ? Theme.of(context).colorScheme.tertiary
                        : Theme.of(context).colorScheme.error,
                    fontSize: 7,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}