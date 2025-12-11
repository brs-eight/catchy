import 'package:bloc/bloc.dart';
import 'package:catchy/src/domain/entities/vpn_status.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_v2ray/flutter_v2ray.dart';

part 'vpnstatus_state.dart';

class VpnStatusCubit extends Cubit<VpnStatusState> {
  VpnStatusCubit() : super(VpnStatusInitial());

  late FlutterV2ray v2RayInstance;

  String? coreVersion;

  void statusChanged({required IVpnStatus status}) {
    emit(VpnStatusLoaded(status: status));
  }

  void updateCoreVersion({required String newCoreVersion}) {
    coreVersion = newCoreVersion;
    // re-emit current state so UI can read updated `coreVersion` from cubit
    if (state is VpnStatusLoaded) {
      emit(state);
    } else {
      emit(VpnStatusInitial());
    }
  }

  Future<int> getDelay({required IVpnStatus v2rayStatus, String? config}) async {
    if (v2rayStatus.state == 'CONNECTED') {
      return await v2RayInstance.getConnectedServerDelay();
    } else {
      return await v2RayInstance.getServerDelay(config: config ?? '');
    }
  }
}
