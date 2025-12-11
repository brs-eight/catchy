import 'package:bloc/bloc.dart';
import 'package:catchy/src/domain/entities/vpn_vray_config.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_v2ray/flutter_v2ray.dart';

part 'vpn_connection_state.dart';

class VpnConnectionCubit extends Cubit<VpnConnectionState> {
  VpnConnectionCubit({required this.v2RayInstance})
    : super(VpnConnectionInitial());

  final FlutterV2ray v2RayInstance;

  void connect({required IVpnV2RayConfig connectionConfig}) async {
    if (await v2RayInstance.requestPermission()) {
      v2RayInstance.startV2Ray(
        blockedApps: connectionConfig.blockedApps,
        remark: connectionConfig.remark,
        config: connectionConfig.config!,
        proxyOnly: connectionConfig.proxyOnly,
        bypassSubnets: connectionConfig.bypassSubnets,
        notificationDisconnectButtonName: "DISCONNECT",
      );
    } else {}
  }

  void disconnect() {
    v2RayInstance.stopV2Ray();
  }
}
