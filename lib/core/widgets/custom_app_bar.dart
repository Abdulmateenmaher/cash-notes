import 'package:flutter/material.dart';
import 'dart:math' as math;

class CustomAppBar extends StatefulWidget implements PreferredSizeWidget {
  final String title;
  final Widget? summaryWidget;
  final List<Widget>? actions;
  final bool centerTitle;
  final Color? backgroundColor;

  const CustomAppBar({
    super.key,
    required this.title,
    this.summaryWidget,
    this.actions,
    this.centerTitle = true,
    this.backgroundColor,
  });

  @override
  State<CustomAppBar> createState() => _CustomAppBarState();

  @override
  Size get preferredSize => Size.fromHeight(
    kToolbarHeight +
    MediaQueryData.fromView(WidgetsBinding.instance.platformDispatcher.views.first).padding.top +
    (summaryWidget != null ? 160 : 0), // Increased to account for larger summary widget height
  );
}

class _CustomAppBarState extends State<CustomAppBar>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(seconds: 4),
      vsync: this,
    )..repeat(reverse: true);
    
    _animation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return Container(
          decoration: BoxDecoration(
            image: DecorationImage(
              image: AssetImage('assets/images/afghani.png'),
              fit: BoxFit.cover,
              opacity: 0.6,
            ),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: _getGradientColors(isDark, _animation.value),
            ),
          ),
          child: SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Main AppBar content
                SizedBox(
                  height: kToolbarHeight,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Row(
                      children: [
                        if (Navigator.canPop(context))
                          InkWell(
                            onTap: () => Navigator.pop(context),
                            borderRadius: BorderRadius.circular(12),
                            child: Container(
                              decoration: BoxDecoration(
                                color: theme.colorScheme.surface.withOpacity(0.8),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: IconButton(
                                onPressed: null,
                                icon: Icon(
                                  Icons.arrow_back_ios_rounded,
                                  color: theme.colorScheme.onSurface,
                                  size: 20,
                                ),
                              ),
                            ),
                          ),
                        Expanded(
                          child: Text(
                            widget.title,
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                              color: theme.colorScheme.onSurface,
                              shadows: [
                                Shadow(
                                  color: Colors.black.withOpacity(0.7),
                                  blurRadius: 4,
                                  offset: const Offset(1, 1),
                                ),
                                Shadow(
                                  color: Colors.white.withOpacity(0.8),
                                  blurRadius: 2,
                                  offset: const Offset(-1, -1),
                                ),
                              ],
                            ),
                            textAlign: widget.centerTitle ? TextAlign.center : TextAlign.start,
                            overflow: TextOverflow.ellipsis,
                            maxLines: 1,
                          ),
                        ),
                        if (widget.actions != null)
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: widget.actions!.map((action) {
                              return Padding(
                                padding: const EdgeInsets.only(left: 8),
                                child: InkWell(
                                  onTap: () {
                                    // Handle action tap - since actions are passed as widgets,
                                    // we can't directly call their onTap, but we can add
                                    // additional functionality here if needed
                                  },
                                  borderRadius: BorderRadius.circular(8),
                                  child: Container(
                                    decoration: BoxDecoration(
                                      color: theme.colorScheme.surface.withOpacity(0.8),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: action,
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                      ],
                    ),
                  ),
                ),
// Summary widget section with glass effect - non-scrollable
                if (widget.summaryWidget != null)
                  Container(
                    width: double.infinity,
                    margin: const EdgeInsets.fromLTRB(8, 4, 8, 8),
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          theme.colorScheme.surface.withOpacity(0.95 + 0.05 * math.sin(_animation.value * math.pi * 2)),
                          theme.colorScheme.surface.withOpacity(0.85 + 0.1 * math.cos(_animation.value * math.pi * 2)),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: theme.colorScheme.outline.withOpacity(0.2 + 0.1 * math.sin(_animation.value * math.pi)),
                        width: 1,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(isDark ? 0.4 : 0.15),
                          blurRadius: 20 + 5 * math.sin(_animation.value * math.pi),
                          offset: const Offset(0, 8),
                          spreadRadius: 2,
                        ),
                        BoxShadow(
                          color: Colors.white.withOpacity(isDark ? 0.1 : 0.6),
                          blurRadius: 8 + 2 * math.cos(_animation.value * math.pi * 2),
                          offset: const Offset(0, -4),
                          spreadRadius: -2,
                        ),
                        BoxShadow(
                          color: theme.colorScheme.primary.withOpacity(0.1 + 0.05 * math.sin(_animation.value * math.pi * 2 + math.pi / 4)),
                          blurRadius: 16 + 4 * math.sin(_animation.value * math.pi),
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        maxHeight: 150, // Increased height to show all filters
                        minHeight: 100,
                      ),
                      child: widget.summaryWidget!,
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  List<Color> _getGradientColors(bool isDark, double animationValue) {
    if (isDark) {
      return [
        Color.lerp(
          const Color(0xFF0F0F23).withOpacity(0.3),
          const Color(0xFF1A1A2E).withOpacity(0.4),
          math.sin(animationValue * math.pi * 2) * 0.3 + 0.7,
        )!,
        Color.lerp(
          const Color(0xFF1A1A2E).withOpacity(0.2),
          const Color(0xFF2A2A3E).withOpacity(0.3),
          math.cos(animationValue * math.pi * 2) * 0.3 + 0.7,
        )!,
        Colors.transparent,
      ];
    } else {
      return [
        Color.lerp(
          const Color(0xFFFAFAFA).withOpacity(0.4),
          const Color(0xFFF0F0F0).withOpacity(0.5),
          math.sin(animationValue * math.pi * 2) * 0.3 + 0.7,
        )!,
        Color.lerp(
          const Color(0xFFF5F5F5).withOpacity(0.2),
          const Color(0xFFE8E8E8).withOpacity(0.3),
          math.cos(animationValue * math.pi * 2) * 0.3 + 0.7,
        )!,
        Colors.transparent,
      ];
    }
  }
}
