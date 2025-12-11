import 'package:catchy/src/domain/entities/vpn_status.dart';

class VpnStatusModel implements IVpnStatus {
  @override
  final int download;

  @override
  final int downloadSpeed;

  @override
  final String duration;

  @override
  final String state;

  @override
  final int upload;
  @override
  final int uploadSpeed;


  const VpnStatusModel({
    required this.download,
    required this.downloadSpeed,
    required this.duration,
    required this.state,
    required this.upload,
    required this.uploadSpeed,
  });
}
