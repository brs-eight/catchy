import 'package:catchy/src/domain/entities/vpn_status.dart';
import 'package:catchy/src/ui/theme/app_theme.dart';
import 'package:catchy/src/ui/widgets/animated_fade_in.dart';
import 'package:catchy/src/ui/widgets/animated_scale_in.dart';
import 'package:catchy/src/ui/widgets/animated_slide_in.dart';
import 'package:flutter/material.dart';

class ConnectionStatusCard extends StatelessWidget {
  final IVpnStatus? status;
  final bool isConnected;
  final String? message;

  const ConnectionStatusCard({
    super.key,
    this.status,
    required this.isConnected,
    this.message,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedSlideIn(
      delay: const Duration(milliseconds: 100),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  AnimatedFadeIn(
                    delay: const Duration(milliseconds: 150),
                    child: Text(
                      'CONNECTION STATUS',
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            letterSpacing: 2.0,
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                  ),
                  AnimatedScaleIn(
                    delay: const Duration(milliseconds: 200),
                    beginScale: 0.5,
                    child: _StatusBadge(
                      isConnected: isConnected,
                      status: status?.state ?? message ?? 'UNKNOWN',
                    ),
                  ),
                ],
              ),
              if (status != null) ...[
                const SizedBox(height: 20),
                AnimatedFadeIn(
                  delay: const Duration(milliseconds: 250),
                  child: _StatRow(
                    label: 'DURATION',
                    value: status!.duration,
                  ),
                ),
                const SizedBox(height: 12),
                AnimatedFadeIn(
                  delay: const Duration(milliseconds: 300),
                  child: _StatRow(
                    label: 'DOWNLOAD',
                    value:
                        '${_formatBytes(status!.download)} (${_formatSpeed(status!.downloadSpeed)})',
                  ),
                ),
                const SizedBox(height: 12),
                AnimatedFadeIn(
                  delay: const Duration(milliseconds: 350),
                  child: _StatRow(
                    label: 'UPLOAD',
                    value:
                        '${_formatBytes(status!.upload)} (${_formatSpeed(status!.uploadSpeed)})',
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  String _formatBytes(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(2)} KB';
    if (bytes < 1024 * 1024 * 1024) {
      return '${(bytes / (1024 * 1024)).toStringAsFixed(2)} MB';
    }
    return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(2)} GB';
  }

  String _formatSpeed(int bytesPerSecond) {
    if (bytesPerSecond < 1024) return '$bytesPerSecond B/s';
    if (bytesPerSecond < 1024 * 1024) {
      return '${(bytesPerSecond / 1024).toStringAsFixed(2)} KB/s';
    }
    return '${(bytesPerSecond / (1024 * 1024)).toStringAsFixed(2)} MB/s';
  }
}

class _StatusBadge extends StatefulWidget {
  final bool isConnected;
  final String status;

  const _StatusBadge({
    required this.isConnected,
    required this.status,
  });

  @override
  State<_StatusBadge> createState() => _StatusBadgeState();
}

class _StatusBadgeState extends State<_StatusBadge>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );

    if (widget.isConnected) {
      _pulseController.repeat(reverse: true);
    } else {
      _pulseController.forward();
    }
  }

  @override
  void didUpdateWidget(_StatusBadge oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isConnected != oldWidget.isConnected) {
      if (widget.isConnected) {
        _pulseController.repeat(reverse: true);
      } else {
        _pulseController.stop();
        _pulseController.reset();
      }
    }
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _pulseController,
      builder: (context, child) {
        final opacity = widget.isConnected
            ? 0.2 + (_pulseController.value * 0.3)
            : 0.2;
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: (widget.isConnected
                    ? AppTheme.primaryGreen
                    : AppTheme.textMuted)
                .withOpacity(opacity),
            border: Border.all(
              color: widget.isConnected
                  ? AppTheme.primaryGreen
                  : AppTheme.textMuted,
              width: 1.5,
            ),
            borderRadius: BorderRadius.circular(4),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: widget.isConnected
                      ? AppTheme.primaryGreen
                      : AppTheme.textMuted,
                  shape: BoxShape.circle,
                  boxShadow: widget.isConnected
                      ? [
                          BoxShadow(
                            color: AppTheme.primaryGreen.withOpacity(0.6),
                            blurRadius: 8,
                            spreadRadius: 2,
                          ),
                        ]
                      : null,
                ),
              ),
              const SizedBox(width: 6),
              Text(
                widget.status,
                style: TextStyle(
                  color: widget.isConnected
                      ? AppTheme.primaryGreen
                      : AppTheme.textMuted,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                  letterSpacing: 1.0,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _StatRow extends StatelessWidget {
  final String label;
  final String value;

  const _StatRow({
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                letterSpacing: 1.0,
              ),
        ),
        Text(
          value,
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                fontWeight: FontWeight.bold,
                letterSpacing: 0.5,
              ),
        ),
      ],
    );
  }
}
