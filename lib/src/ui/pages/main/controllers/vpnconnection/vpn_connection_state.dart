part of 'vpn_connection_cubit.dart';

sealed class VpnConnectionState extends Equatable {
  const VpnConnectionState();

  @override
  List<Object> get props => [];
}

final class VpnConnectionInitial extends VpnConnectionState {}
