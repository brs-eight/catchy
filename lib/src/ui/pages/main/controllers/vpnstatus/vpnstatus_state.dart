part of 'vpnstatus_cubit.dart';

abstract class VpnStatusState extends Equatable {
  const VpnStatusState();

  @override
  List<Object> get props => [];
}

class VpnStatusInitial extends VpnStatusState {}

class VpnStatusLoaded extends VpnStatusState {
  final IVpnStatus status;
  const VpnStatusLoaded({required this.status});

  @override
  List<Object> get props => [
    status.download,
    status.downloadSpeed,
    status.duration,
    status.state,
    status.upload,
    status.uploadSpeed,
  ];
}
