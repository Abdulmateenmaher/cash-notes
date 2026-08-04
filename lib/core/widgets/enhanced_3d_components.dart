import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/app_theme.dart';

/// Custom 3D Enhanced Card Widget
/// Provides premium depth effects with glass morphism
class Enhanced3DCard extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsets? margin;
  final EdgeInsets? padding;
  final double borderRadius;
  final double elevation;
  final Color? backgroundColor;
  final bool glassEffect;
  final bool showBorder;
  final Duration animationDuration;

  const Enhanced3DCard({
    super.key,
    required this.child,
    this.onTap,
    this.margin,
    this.padding,
    this.borderRadius = 20,
    this.elevation = 8,
    this.backgroundColor,
    this.glassEffect = false,
    this.showBorder = true,
    this.animationDuration = const Duration(milliseconds: 300),
  });

  @override
  State<Enhanced3DCard> createState() => _Enhanced3DCardState();
}

class _Enhanced3DCardState extends State<Enhanced3DCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;
  bool _isPressed = false;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: widget.animationDuration,
      vsync: this,
    );
    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: 0.98,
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

  void _handleTapDown(TapDownDetails details) {
    if (widget.onTap != null) {
      setState(() => _isPressed = true);
      _animationController.forward();
    }
  }

  void _handleTapUp(TapUpDetails details) {
    setState(() => _isPressed = false);
    _animationController.reverse();
  }

  void _handleTapCancel() {
    setState(() => _isPressed = false);
    _animationController.reverse();
  }

  @override
  Widget build(BuildContext context) {
    final decoration = widget.glassEffect
        ? AppTheme.getGlassDecoration(
            context,
            borderRadius: widget.borderRadius,
          )
        : AppTheme.getPremiumCardDecoration(
            context,
            borderRadius: widget.borderRadius,
            elevation: widget.elevation,
            backgroundColor: widget.backgroundColor,
          );

    return GestureDetector(
      onTapDown: _handleTapDown,
      onTapUp: _handleTapUp,
      onTapCancel: _handleTapCancel,
      onTap: widget.onTap,
      child: AnimatedBuilder(
        animation: _scaleAnimation,
        builder: (context, child) {
          return Transform.scale(
            scale: _scaleAnimation.value,
            child: Container(
              margin: widget.margin ?? const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              padding: widget.padding ?? AppTheme.cardPadding,
              decoration: decoration,
              child: widget.child,
            ),
          );
        },
      ),
    );
  }
}

/// Custom 3D Enhanced Button with multiple variants
class Enhanced3DButton extends StatefulWidget {
  final Widget child;
  final VoidCallback? onPressed;
  final ButtonStyle? style;
  final String? semanticLabel;
  final bool isLoading;
  final bool enableHaptic;

  const Enhanced3DButton({
    super.key,
    required this.child,
    this.onPressed,
    this.style,
    this.semanticLabel,
    this.isLoading = false,
    this.enableHaptic = true,
  });

  @override
  State<Enhanced3DButton> createState() => _Enhanced3DButtonState();
}

class _Enhanced3DButtonState extends State<Enhanced3DButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;
  bool _isPressed = false;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 150),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: 0.95,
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

  void _handleTapDown(TapDownDetails details) {
    if (widget.onPressed != null && !widget.isLoading) {
      setState(() => _isPressed = true);
      _animationController.forward();
      
      if (widget.enableHaptic) {
        HapticFeedback.lightImpact();
      }
    }
  }

  void _handleTapUp(TapUpDetails details) {
    setState(() => _isPressed = false);
    _animationController.reverse();
  }

  void _handleTapCancel() {
    setState(() => _isPressed = false);
    _animationController.reverse();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: widget.semanticLabel,
      child: GestureDetector(
        onTapDown: _handleTapDown,
        onTapUp: _handleTapUp,
        onTapCancel: _handleTapCancel,
        onTap: widget.isLoading ? null : widget.onPressed,
        child: AnimatedBuilder(
          animation: _scaleAnimation,
          builder: (context, child) {
            return Transform.scale(
              scale: _scaleAnimation.value,
              child: ElevatedButton(
                style: widget.style,
                onPressed: widget.isLoading ? null : widget.onPressed,
                child: widget.isLoading
                    ? SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            Theme.of(context).colorScheme.onPrimary,
                          ),
                        ),
                      )
                    : widget.child,
              ),
            );
          },
        ),
      ),
    );
  }
}

/// Glass Morphism Container for modern UI effects
class GlassMorphismContainer extends StatelessWidget {
  final Widget child;
  final EdgeInsets? padding;
  final EdgeInsets? margin;
  final double borderRadius;
  final double blurAmount;
  final Color? tintColor;
  final double opacity;

  const GlassMorphismContainer({
    super.key,
    required this.child,
    this.padding,
    this.margin,
    this.borderRadius = 20,
    this.blurAmount = 20,
    this.tintColor,
    this.opacity = 0.1,
  });

  @override
  Widget build(BuildContext context) {
    final decoration = AppTheme.getGlassEffect(
      context,
      borderRadius: borderRadius,
      opacity: opacity,
    );

    return Container(
      margin: margin ?? const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: padding ?? AppTheme.cardPadding,
      decoration: decoration,
      child: child,
    );
  }
}

/// Premium 3D List Item with enhanced visual hierarchy
class Enhanced3DListItem extends StatefulWidget {
  final Widget leading;
  final Widget title;
  final Widget? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;
  final EdgeInsets? contentPadding;
  final bool showDivider;
  final bool enable3DEffects;

  const Enhanced3DListItem({
    super.key,
    required this.leading,
    required this.title,
    this.subtitle,
    this.trailing,
    this.onTap,
    this.contentPadding,
    this.showDivider = true,
    this.enable3DEffects = true,
  });

  @override
  State<Enhanced3DListItem> createState() => _Enhanced3DListItemState();
}

class _Enhanced3DListItemState extends State<Enhanced3DListItem>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _elevationAnimation;
  bool _isHovered = false;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );
    _elevationAnimation = Tween<double>(
      begin: 0,
      end: 1,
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

  void _handleHover(bool hovered) {
    setState(() => _isHovered = hovered);
    if (hovered) {
      _animationController.forward();
    } else {
      _animationController.reverse();
    }
  }

  void _handleTapDown(TapDownDetails details) {
    if (widget.enable3DEffects) {
      _animationController.forward();
    }
  }

  void _handleTapUp(TapUpDetails details) {
    if (widget.enable3DEffects) {
      _animationController.reverse();
    }
  }

  void _handleTapCancel() {
    if (widget.enable3DEffects) {
      _animationController.reverse();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return MouseRegion(
      onEnter: (_) => widget.enable3DEffects ? _handleHover(true) : null,
      onExit: (_) => widget.enable3DEffects ? _handleHover(false) : null,
      child: GestureDetector(
        onTapDown: _handleTapDown,
        onTapUp: _handleTapUp,
        onTapCancel: _handleTapCancel,
        onTap: widget.onTap,
        child: AnimatedBuilder(
          animation: _elevationAnimation,
          builder: (context, child) {
            return Transform(
              transform: Matrix4.identity()
                ..setEntry(3, 2, 0.001) // Perspective
                ..rotateX(_elevationAnimation.value * 0.1) // Subtle 3D tilt
                ..rotateY(_elevationAnimation.value * 0.05),
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                padding: widget.contentPadding ?? const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: isDark
                      ? [
                          const Color(0xFF2A3441).withOpacity(0.95),
                          const Color(0xFF1E293B).withOpacity(0.98),
                          const Color(0xFF334155).withOpacity(0.95),
                        ]
                      : [
                          const Color(0xFFFFFFFF).withOpacity(0.98),
                          const Color(0xFFF8FAFC).withOpacity(0.99),
                          const Color(0xFFF1F5F9).withOpacity(0.98),
                        ],
                    stops: const [0.0, 0.5, 1.0],
                  ),
                  border: Border.all(
                    color: (isDark ? Colors.white : Colors.black).withOpacity(isDark ? 0.1 : 0.05),
                    width: 1,
                  ),
                  boxShadow: [
                    // Subtle base shadow
                    BoxShadow(
                      color: (isDark ? Colors.black : Colors.white).withOpacity(isDark ? 0.2 : 0.1),
                      blurRadius: 8 + (_elevationAnimation.value * 4),
                      offset: Offset(0, 4 + (_elevationAnimation.value * 2)),
                      spreadRadius: 0,
                    ),
                    // Light reflection for 3D effect
                    BoxShadow(
                      color: (isDark ? Colors.white : Colors.black).withOpacity(isDark ? 0.05 : 0.03),
                      blurRadius: 12 + (_elevationAnimation.value * 6),
                      offset: Offset(-2 - (_elevationAnimation.value * 2), -2 - (_elevationAnimation.value * 1)),
                      spreadRadius: 1,
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    widget.leading,
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          widget.title,
                          if (widget.subtitle != null) ...[
                            const SizedBox(height: 6),
                            widget.subtitle!,
                          ],
                        ],
                      ),
                    ),
                    if (widget.trailing != null) ...[
                      const SizedBox(width: 16),
                      widget.trailing!,
                    ],
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

/// 3D Floating Action Button with enhanced effects
class Enhanced3DFloatingActionButton extends StatefulWidget {
  final Widget child;
  final VoidCallback? onPressed;
  final String? tooltip;
  final Color? backgroundColor;
  final double elevation;

  const Enhanced3DFloatingActionButton({
    super.key,
    required this.child,
    this.onPressed,
    this.tooltip,
    this.backgroundColor,
    this.elevation = 12,
  });

  @override
  State<Enhanced3DFloatingActionButton> createState() =>
      _Enhanced3DFloatingActionButtonState();
}

class _Enhanced3DFloatingActionButtonState
    extends State<Enhanced3DFloatingActionButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;
  late Animation<double> _elevationAnimation;
  bool _isPressed = false;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 150),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: 0.9,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));
    _elevationAnimation = Tween<double>(
      begin: widget.elevation,
      end: widget.elevation * 0.5,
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

  void _handleTapDown(TapDownDetails details) {
    if (widget.onPressed != null) {
      setState(() => _isPressed = true);
      _animationController.forward();
      HapticFeedback.mediumImpact();
    }
  }

  void _handleTapUp(TapUpDetails details) {
    setState(() => _isPressed = false);
    _animationController.reverse();
  }

  void _handleTapCancel() {
    setState(() => _isPressed = false);
    _animationController.reverse();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animationController,
      builder: (context, child) {
        return GestureDetector(
          onTapDown: _handleTapDown,
          onTapUp: _handleTapUp,
          onTapCancel: _handleTapCancel,
          onTap: widget.onPressed,
          child: Transform.scale(
            scale: _scaleAnimation.value,
            child: FloatingActionButton(
              onPressed: widget.onPressed,
              tooltip: widget.tooltip,
              backgroundColor: widget.backgroundColor,
              elevation: _elevationAnimation.value,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              child: widget.child,
            ),
          ),
        );
      },
    );
  }
}

/// Premium 3D Container with gradient backgrounds
class Gradient3DContainer extends StatelessWidget {
  final Widget child;
  final EdgeInsets? padding;
  final EdgeInsets? margin;
  final double borderRadius;
  final LinearGradient? gradient;
  final List<BoxShadow>? customShadows;

  const Gradient3DContainer({
    super.key,
    required this.child,
    this.padding,
    this.margin,
    this.borderRadius = 24,
    this.gradient,
    this.customShadows,
  });

  @override
  Widget build(BuildContext context) {
    final decoration = BoxDecoration(
      borderRadius: BorderRadius.circular(borderRadius),
      gradient: gradient ??
          (Theme.of(context).brightness == Brightness.dark
              ? AppTheme.darkBackgroundGradient
              : AppTheme.lightBackgroundGradient),
      boxShadow: customShadows ?? AppTheme.getPremiumShadow(context),
      border: Border.all(
        color: (Theme.of(context).brightness == Brightness.dark
                ? Colors.white
                : Colors.black)
            .withOpacity(0.1),
        width: 1,
      ),
    );

    return Container(
      margin: margin ?? const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: padding ?? AppTheme.cardPadding,
      decoration: decoration,
      child: child,
    );
  }
}