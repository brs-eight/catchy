part of 'vpn_delay_cubit.dart';

sealed class VpnDelayState extends Equatable {
  const VpnDelayState();

  @override
  List<Object> get props => [];
}

final class VpnDelayInitial extends VpnDelayState {}

class VpnDelayLoaded extends VpnDelayState {
  final String delay;

  const VpnDelayLoaded({required this.delay});
}
