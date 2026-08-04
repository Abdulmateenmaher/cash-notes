import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

class ExpenseListItemShimmer extends StatelessWidget {
  const ExpenseListItemShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: Theme.of(context).colorScheme.surfaceContainerHighest.withOpacity(0.5),
      highlightColor: Theme.of(context).colorScheme.surfaceContainerHighest,
      child: ListTile(
        leading: const CircleAvatar(
          radius: 24,
          backgroundColor: Colors.white,
        ),
        title: Container(
          height: 16.0,
          color: Colors.white,
        ),
        subtitle: Container(
          height: 12.0,
          color: Colors.white,
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Container(
              width: 50.0,
              height: 12.0,
              color: Colors.white,
            ),
            const SizedBox(height: 4),
            Container(
              width: 30.0,
              height: 10.0,
              color: Colors.white,
            ),
          ],
        ),
      ),
    );
  }
}
