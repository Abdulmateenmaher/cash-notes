import 'package:flutter/material.dart';
import 'package:cash_notes/core/localization/app_localizations.dart';

class PatternLockScreen extends StatefulWidget {
  final Function(String) onPatternCompleted;
  final bool isNewPattern;

  const PatternLockScreen({
    super.key,
    required this.onPatternCompleted,
    this.isNewPattern = false,
  });

  @override
  State<PatternLockScreen> createState() => _PatternLockScreenState();
}

class _PatternLockScreenState extends State<PatternLockScreen> {
  List<int> _selectedPoints = [];
  String _message = '';
  bool _isError = false;

  @override
  void initState() {
    super.initState();
    // We'll set the initial message in build method to avoid localization issues
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_message.isEmpty) {
      setState(() {
        _message = widget.isNewPattern 
            ? (AppLocalizations.of(context)?.translate('draw_pattern') ?? 'Draw an unlock pattern')
            : (AppLocalizations.of(context)?.translate('enter_pattern') ?? 'Enter your unlock pattern');
      });
    }
  }

  void _onPointSelected(int point) {
    setState(() {
      if (!_selectedPoints.contains(point)) {
        _selectedPoints.add(point);
      }
    });
  }

  void _onPatternComplete() {
    if (_selectedPoints.length < 4) {
      setState(() {
        _message = AppLocalizations.of(context)?.translate('pattern_too_short') ?? 'Pattern too short. Connect at least 4 dots.';
        _isError = true;
      });
      Future.delayed(const Duration(seconds: 1), () {
        setState(() {
          _selectedPoints.clear();
          _isError = false;
          _message = widget.isNewPattern 
              ? (AppLocalizations.of(context)?.translate('draw_pattern') ?? 'Draw an unlock pattern')
              : (AppLocalizations.of(context)?.translate('enter_pattern') ?? 'Enter your unlock pattern');
        });
      });
      return;
    }

    final pattern = _selectedPoints.join('');
    widget.onPatternCompleted(pattern);
  }

  void _onClear() {
    setState(() {
      _selectedPoints.clear();
      _message = widget.isNewPattern 
          ? (AppLocalizations.of(context)?.translate('draw_pattern') ?? 'Draw an unlock pattern')
          : (AppLocalizations.of(context)?.translate('enter_pattern') ?? 'Enter your unlock pattern');
      _isError = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.isNewPattern 
              ? (AppLocalizations.of(context)?.translate('set_pattern') ?? 'Set Pattern')
              : (AppLocalizations.of(context)?.translate('unlock') ?? 'Unlock'),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              _message,
              style: TextStyle(
                fontSize: 16,
                color: _isError ? Colors.red : Theme.of(context).colorScheme.onSurface,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            AspectRatio(
              aspectRatio: 1,
              child: PatternLockWidget(
                selectedPoints: _selectedPoints,
                onPointSelected: _onPointSelected,
                isEnabled: true,
              ),
            ),
            const SizedBox(height: 32),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                TextButton(
                  onPressed: _onClear,
                  child: Text(
                    AppLocalizations.of(context)?.translate('clear') ?? 'Clear',
                  ),
                ),
                ElevatedButton(
                  onPressed: _selectedPoints.isNotEmpty ? _onPatternComplete : null,
                  child: Text(
                    AppLocalizations.of(context)?.translate('confirm') ?? 'Confirm',
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class PatternLockWidget extends StatefulWidget {
  final List<int> selectedPoints;
  final Function(int) onPointSelected;
  final bool isEnabled;

  const PatternLockWidget({
    super.key,
    required this.selectedPoints,
    required this.onPointSelected,
    required this.isEnabled,
  });

  @override
  State<PatternLockWidget> createState() => _PatternLockWidgetState();
}

class _PatternLockWidgetState extends State<PatternLockWidget> {
  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = constraints.maxWidth / 3;
        return Stack(
          children: [
            // Draw lines between selected points
            CustomPaint(
              size: Size.square(constraints.maxWidth),
              painter: PatternPainter(widget.selectedPoints, size),
            ),
            // Draw the pattern grid
            GridView.builder(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
              ),
              itemCount: 9,
              itemBuilder: (context, index) {
                final isSelected = widget.selectedPoints.contains(index);
                return GestureDetector(
                  onTap: widget.isEnabled
                      ? () => widget.onPointSelected(index)
                      : null,
                  child: Center(
                    child: Container(
                      width: size * 0.4,
                      height: size * 0.4,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: isSelected
                            ? Theme.of(context).colorScheme.primary
                            : Theme.of(context).colorScheme.surface,
                        border: Border.all(
                          color: isSelected
                              ? Theme.of(context).colorScheme.primary
                              : Theme.of(context).colorScheme.outline,
                          width: 2,
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ],
        );
      },
    );
  }
}

class PatternPainter extends CustomPainter {
  final List<int> selectedPoints;
  final double dotSize;

  PatternPainter(this.selectedPoints, this.dotSize);

  @override
  void paint(Canvas canvas, Size size) {
    if (selectedPoints.isEmpty) return;

    final paint = Paint()
      ..color = Colors.teal
      ..strokeWidth = 4
      ..style = PaintingStyle.stroke;

    final points = <Offset>[];
    for (int i = 0; i < selectedPoints.length; i++) {
      final index = selectedPoints[i];
      final x = (index % 3) * (size.width / 3) + (size.width / 6);
      final y = (index ~/ 3) * (size.height / 3) + (size.height / 6);
      points.add(Offset(x, y));
    }

    for (int i = 0; i < points.length - 1; i++) {
      canvas.drawLine(points[i], points[i + 1], paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}