abstract class IVpnV2RayConfig {
  List<String>? get blockedApps;
  String get remark;
  String? get config;
  bool get proxyOnly;
  List<String>? get bypassSubnets;
  String get notificationDisconnectButtonName;
}
