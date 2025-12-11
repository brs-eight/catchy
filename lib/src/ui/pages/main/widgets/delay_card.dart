import 'package:catchy/src/ui/theme/app_theme.dart';
import 'package:catchy/src/ui/widgets/animated_fade_in.dart';
import 'package:catchy/src/ui/widgets/animated_scale_in.dart';
import 'package:catchy/src/ui/widgets/animated_slide_in.dart';
import 'package:flutter/material.dart';

class DelayCard extends StatefulWidget {
  final String? delay;

  const DelayCard({
    super.key,
    this.delay,
  });

  @override
  State<DelayCard> createState() => _DelayCardState();
}

class _DelayCardState extends State<DelayCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _iconController;

  @override
  void initState() {
    super.initState();
    _iconController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
  }

  @override
  void didUpdateWidget(DelayCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.delay != null &&
        oldWidget.delay != null &&
        widget.delay != oldWidget.delay) {
      _iconController.forward(from: 0.0);
    }
  }

  @override
  void dispose() {
    _iconController.dispose();
    super.dispose();
  }

  int? _parseDelay(String? delay) {
    if (delay == null) return null;
    return int.tryParse(delay);
  }

  Color _getDelayColor(int delay) {
    if (delay < 100) return AppTheme.primaryGreen;
    if (delay < 200) return AppTheme.secondaryGreen;
    if (delay < 300) return AppTheme.warningColor;
    return AppTheme.errorColor;
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedSlideIn(
      delay: const Duration(milliseconds: 200),
      beginOffset: const Offset(0.0, 0.1),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AnimatedFadeIn(
                    delay: const Duration(milliseconds: 250),
                    child: Text(
                      'LATENCY',
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            letterSpacing: 2.0,
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  AnimatedFadeIn(
                    delay: const Duration(milliseconds: 300),
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 300),
                      transitionBuilder: (child, animation) {
                        return ScaleTransition(
                          scale: animation,
                          child: FadeTransition(
                            opacity: animation,
                            child: child,
                          ),
                        );
                      },
                      child: _parseDelay(widget.delay) != null
                          ? Text(
                              '${_parseDelay(widget.delay)} ms',
                              key: ValueKey(widget.delay),
                              style: Theme.of(context)
                                  .textTheme
                                  .headlineMedium
                                  ?.copyWith(
                                    color: _getDelayColor(_parseDelay(widget.delay)!),
                                    fontWeight: FontWeight.bold,
                                  ),
                            )
                          : Text(
                              'N/A',
                              key: const ValueKey('na'),
                              style: Theme.of(context)
                                  .textTheme
                                  .headlineMedium
                                  ?.copyWith(
                                    color: AppTheme.textMuted,
                                  ),
                            ),
                    ),
                  ),
                ],
              ),
              AnimatedScaleIn(
                delay: const Duration(milliseconds: 350),
                child: RotationTransition(
                  turns: Tween(begin: 0.0, end: 1.0).animate(
                    CurvedAnimation(
                      parent: _iconController,
                      curve: Curves.easeInOut,
                    ),
                  ),
                  child: Icon(
                    Icons.speed,
                    size: 48,
                    color: _parseDelay(widget.delay) != null
                        ? _getDelayColor(_parseDelay(widget.delay)!)
                        : AppTheme.textMuted,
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
