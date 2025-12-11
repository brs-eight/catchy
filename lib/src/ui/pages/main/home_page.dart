import 'package:catchy/src/ui/pages/main/controllers/vpndelay/vpn_delay_cubit.dart';
import 'package:catchy/src/ui/pages/main/controllers/vpnstatus/vpnstatus_cubit.dart';
import 'package:catchy/src/ui/pages/main/controllers/homepage/home_page_cubit.dart';
import 'package:catchy/src/ui/pages/main/widgets/connection_status_card.dart';
import 'package:catchy/src/ui/pages/main/widgets/delay_card.dart';
import 'package:catchy/src/ui/pages/main/widgets/control_buttons_section.dart';
import 'package:catchy/src/ui/pages/main/widgets/proxy_only_switch.dart';
import 'package:catchy/src/ui/pages/main/widgets/bypass_subnet_dialog.dart';
import 'package:catchy/src/config/routing/app_routes.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('CATCHY VPN'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () {
              context.go(AppRoutes.settings);
            },
            tooltip: 'Settings',
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Connection Status Card
            BlocBuilder<VpnStatusCubit, VpnStatusState>(
              builder: (context, state) {
                if (state is VpnStatusLoaded) {
                  final status = state.status;
                  final isConnected = status.state == 'CONNECTED';
                  return ConnectionStatusCard(
                    status: status,
                    isConnected: isConnected,
                  );
                }
                return const ConnectionStatusCard(
                  status: null,
                  isConnected: false,
                  message: 'NOT AVAILABLE',
                );
              },
            ),
            const SizedBox(height: 16),

            // Delay Card
            BlocBuilder<VpnDelayCubit, VpnDelayState>(
              builder: (context, delayState) {
                final delay = delayState is VpnDelayLoaded ? delayState.delay : null;
                return DelayCard(delay: delay);
              },
            ),
            const SizedBox(height: 16),

            // Control Buttons Section
            BlocBuilder<HomePageCubit, HomePageState>(
              builder: (context, homePageState) {
                final configText = homePageState is HomePageLoaded
                    ? homePageState.configText
                    : '';
                final bypassSubnets = homePageState is HomePageLoaded
                    ? homePageState.bypassSubnets
                    : <String>[];
                final proxyOnly = homePageState is HomePageLoaded
                    ? homePageState.proxyOnly
                    : false;

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ControlButtonsSection(
                      configText: configText,
                      bypassSubnets: bypassSubnets,
                      proxyOnly: proxyOnly,
                      onBypassSubnetTap: () {
                        BypassSubnetDialog.show(context, bypassSubnets);
                      },
                    ),
                    const SizedBox(height: 16),
                    ProxyOnlySwitch(proxyOnly: proxyOnly),
                  ],
                );
              },
            ),
            BlocListener<HomePageCubit, HomePageState>(
              listenWhen: (previous, current) {
                return current is HomePageImportError ||
                    current is HomePageImportSuccess;
              },
              listener: (context, state) {
                if (state is HomePageImportError) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(state.errorMessage)),
                  );
                } else if (state is HomePageImportSuccess) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Import success')),
                  );
                }
              },
              child: const SizedBox.shrink(),
            ),
          ],
        ),
      ),
    );
  }
}

