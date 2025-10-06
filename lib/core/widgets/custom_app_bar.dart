import 'package:flutter/material.dart';

class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final Widget? summaryWidget;
  final List<Widget>? actions;

  const CustomAppBar({
    super.key,
    required this.title,
    this.summaryWidget,
    this.actions,
  });

  @override
  Widget build(BuildContext context) {
    return AppBar(
      title: Container(
        margin: const EdgeInsets.only( bottom: 30.0),
        child: Text(
          title,
          style: const TextStyle(
            fontSize: 22
          ),
        ),
      ),
      actions: actions,
      flexibleSpace: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Theme.of(context).colorScheme.primary.withOpacity(0.8),
              Theme.of(context).colorScheme.secondary,
            ],
          ),
        ),
        child: summaryWidget != null
            ? SafeArea(
                child: Container(
                  margin: EdgeInsets.only(
                    top: 15,
                  ),
                  padding: const EdgeInsets.all(8.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [summaryWidget!],
                  ),
                ),
              )
            : null,
      ),
    );
  }

  @override
  Size get preferredSize => summaryWidget != null
      ? const Size.fromHeight(110)
      : const Size.fromHeight(kToolbarHeight);
}
