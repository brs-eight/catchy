import 'package:bloc/bloc.dart';
import 'package:catchy/src/domain/entities/vpn_status.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_v2ray/flutter_v2ray.dart';

part 'vpn_delay_state.dart';

class VpnDelayCubit extends Cubit<VpnDelayState> {
  VpnDelayCubit({required this.v2RayInstance}) : super(VpnDelayInitial());

  final FlutterV2ray v2RayInstance;

  void getDelayFromRunned({required IVpnStatus v2rayStatus}) async {
    late int delay;
    if (v2rayStatus.state == 'CONNECTED') {
      delay = await v2RayInstance.getConnectedServerDelay();
      emit(VpnDelayLoaded(delay: delay.toString()));
    }
  }

  void getDelayFromServer({
    required IVpnStatus v2rayStatus,
    String? config,
  }) async {
    int delay = await v2RayInstance.getServerDelay(config: config ?? '');
    emit(VpnDelayLoaded(delay: delay.toString()));
  }
}
