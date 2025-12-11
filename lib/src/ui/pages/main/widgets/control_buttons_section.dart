import 'package:catchy/src/data/models/vpn_status_model.dart';
import 'package:catchy/src/domain/entities/vpn_vray_config.dart';
import 'package:catchy/src/ui/pages/main/controllers/vpnconnection/vpn_connection_cubit.dart';
import 'package:catchy/src/ui/pages/main/controllers/vpndelay/vpn_delay_cubit.dart';
import 'package:catchy/src/ui/pages/main/controllers/vpnstatus/vpnstatus_cubit.dart';
import 'package:catchy/src/ui/pages/main/controllers/homepage/home_page_cubit.dart';
import 'package:catchy/src/ui/widgets/animated_fade_in.dart';
import 'package:catchy/src/ui/widgets/animated_slide_in.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter/services.dart';

class ControlButtonsSection extends StatelessWidget {
  final String configText;
  final List<String> bypassSubnets;
  final bool proxyOnly;
  final VoidCallback onBypassSubnetTap;

  const ControlButtonsSection({
    super.key,
    required this.configText,
    required this.bypassSubnets,
    required this.proxyOnly,
    required this.onBypassSubnetTap,
  });

  @override
  Widget build(BuildContext context) {
    final statusCubit = context.read<VpnStatusCubit>();
    final connectionCubit = context.read<VpnConnectionCubit>();
    final delayCubit = context.read<VpnDelayCubit>();
    final homePageCubit = context.read<HomePageCubit>();

    return AnimatedSlideIn(
      delay: const Duration(milliseconds: 300),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AnimatedFadeIn(
            delay: const Duration(milliseconds: 350),
            child: _SectionHeader(title: 'CONTROLS'),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              Expanded(
                child: AnimatedFadeIn(
                  delay: const Duration(milliseconds: 400),
                  child: _AnimatedButton(
                    onPressed: configText.isEmpty
                        ? null
                        : () {
                            final connectionConfig = _SimpleConfig(
                              remark: 'Catchy',
                              config: configText,
                              proxyOnly: proxyOnly,
                              blockedApps: [],
                              bypassSubnets: bypassSubnets,
                              notificationDisconnectButtonName: 'DISCONNECT',
                            );
                            connectionCubit.connect(
                                connectionConfig: connectionConfig);
                          },
                    icon: Icons.power_settings_new,
                    label: 'CONNECT',
                    isElevated: true,
                  ),
                ),
              ),
              Expanded(
                child: AnimatedFadeIn(
                  delay: const Duration(milliseconds: 450),
                  child: _AnimatedButton(
                    onPressed: () {
                      connectionCubit.disconnect();
                    },
                    icon: Icons.stop,
                    label: 'DISCONNECT',
                    isElevated: false,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              Expanded(
                child: AnimatedFadeIn(
                  delay: const Duration(milliseconds: 500),
                  child: _AnimatedButton(
                    onPressed: () {
                      final statusState = statusCubit.state;
                      if (statusState is VpnStatusLoaded) {
                        delayCubit.getDelayFromRunned(
                            v2rayStatus: statusState.status);
                      } else {
                        final dummy = VpnStatusModel(
                          download: 0,
                          downloadSpeed: 0,
                          duration: '',
                          state: 'DISCONNECTED',
                          upload: 0,
                          uploadSpeed: 0,
                        );
                        delayCubit.getDelayFromServer(
                            v2rayStatus: dummy, config: configText);
                      }
                    },
                    icon: Icons.speed,
                    label: 'TEST DELAY',
                    isElevated: false,
                  ),
                ),
              ),
              Expanded(
                child: AnimatedFadeIn(
                  delay: const Duration(milliseconds: 550),
                  child: _AnimatedButton(
                    onPressed: onBypassSubnetTap,
                    icon: Icons.network_check,
                    label: 'BYPASS',
                    isElevated: false,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          AnimatedFadeIn(
            delay: const Duration(milliseconds: 600),
            child: _AnimatedButton(
              onPressed: () async {
                final data = await Clipboard.getData('text/plain');
                final link = data?.text?.trim() ?? '';
                homePageCubit.importConfigFromClipboard(link);
              },
              icon: Icons.paste,
              label: 'IMPORT FROM CLIPBOARD',
              isElevated: true,
              isFullWidth: true,
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;

  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: Theme.of(context).textTheme.titleLarge?.copyWith(
            letterSpacing: 2.0,
            fontWeight: FontWeight.bold,
          ),
    );
  }
}

class _AnimatedButton extends StatefulWidget {
  final VoidCallback? onPressed;
  final IconData icon;
  final String label;
  final bool isElevated;
  final bool isFullWidth;

  const _AnimatedButton({
    required this.onPressed,
    required this.icon,
    required this.label,
    this.isElevated = false,
    this.isFullWidth = false,
  });

  @override
  State<_AnimatedButton> createState() => _AnimatedButtonState();
}

class _AnimatedButtonState extends State<_AnimatedButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 150),
      vsync: this,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _handleTapDown(TapDownDetails details) {
    _controller.forward();
  }

  void _handleTapUp(TapUpDetails details) {
    _controller.reverse();
  }

  void _handleTapCancel() {
    _controller.reverse();
  }

  @override
  Widget build(BuildContext context) {
    final button = widget.isElevated
        ? ElevatedButton.icon(
            onPressed: widget.onPressed,
            icon: Icon(widget.icon),
            label: Text(widget.label),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
          )
        : OutlinedButton.icon(
            onPressed: widget.onPressed,
            icon: Icon(widget.icon),
            label: Text(widget.label),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
          );

    return GestureDetector(
      onTapDown: widget.onPressed != null ? _handleTapDown : null,
      onTapUp: widget.onPressed != null ? _handleTapUp : null,
      onTapCancel: widget.onPressed != null ? _handleTapCancel : null,
      child: ScaleTransition(
        scale: Tween(begin: 1.0, end: 0.95).animate(
          CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
        ),
        child: widget.isFullWidth ? SizedBox(width: double.infinity, child: button) : button,
      ),
    );
  }
}

class _SimpleConfig implements IVpnV2RayConfig {
  @override
  final List<String>? blockedApps;

  @override
  final String remark;

  @override
  final String? config;

  @override
  final bool proxyOnly;

  @override
  final List<String>? bypassSubnets;

  @override
  final String notificationDisconnectButtonName;

  _SimpleConfig({
    this.blockedApps,
    required this.remark,
    this.config,
    required this.proxyOnly,
    this.bypassSubnets,
    required this.notificationDisconnectButtonName,
  });
}
