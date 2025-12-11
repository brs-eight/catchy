import 'package:bloc_test/bloc_test.dart';
import 'package:catchy/src/domain/entities/vpn_vray_config.dart';
import 'package:catchy/src/ui/pages/main/controllers/vpnconnection/vpn_connection_cubit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_v2ray/flutter_v2ray.dart';
import 'package:mocktail/mocktail.dart';

class MockFlutterV2ray extends Mock implements FlutterV2ray {}

class MockVpnConfig extends Mock implements IVpnV2RayConfig {}

void main() {
  late MockFlutterV2ray mockV2ray;
  late VpnConnectionCubit cubit;
  late MockVpnConfig mockConfig;

  setUp(() {
    mockV2ray = MockFlutterV2ray();
    mockConfig = MockVpnConfig();
    cubit = VpnConnectionCubit(v2RayInstance: mockV2ray);
  });

  tearDown(() {
    cubit.close();
  });

  group('VpnConnectionCubit', () {
    test('initial state is VpnConnectionInitial', () {
      expect(cubit.state, isA<VpnConnectionInitial>());
    });

    blocTest<VpnConnectionCubit, VpnConnectionState>(
      'connect() calls startV2Ray when permission is granted',
      setUp: () {
        when(() => mockV2ray.requestPermission()).thenAnswer((_) async => true);
        when(() => mockConfig.blockedApps).thenReturn([]);
        when(() => mockConfig.remark).thenReturn('Test Remark');
        when(() => mockConfig.config).thenReturn('test config');
        when(() => mockConfig.proxyOnly).thenReturn(false);
        when(() => mockConfig.bypassSubnets).thenReturn([]);
        when(() => mockV2ray.startV2Ray(
              blockedApps: any(named: 'blockedApps'),
              remark: any(named: 'remark'),
              config: any(named: 'config'),
              proxyOnly: any(named: 'proxyOnly'),
              bypassSubnets: any(named: 'bypassSubnets'),
              notificationDisconnectButtonName: any(named: 'notificationDisconnectButtonName'),
            )).thenAnswer((_) async {});
      },
      build: () => cubit,
      act: (cubit) => cubit.connect(connectionConfig: mockConfig),
      verify: (_) {
        verify(() => mockV2ray.requestPermission()).called(1);
        verify(() => mockV2ray.startV2Ray(
              blockedApps: [],
              remark: 'Test Remark',
              config: 'test config',
              proxyOnly: false,
              bypassSubnets: [],
              notificationDisconnectButtonName: 'DISCONNECT',
            )).called(1);
      },
    );

    blocTest<VpnConnectionCubit, VpnConnectionState>(
      'connect() does not call startV2Ray when permission is denied',
      setUp: () {
        when(() => mockV2ray.requestPermission()).thenAnswer((_) async => false);
        when(() => mockConfig.blockedApps).thenReturn([]);
        when(() => mockConfig.remark).thenReturn('Test Remark');
        when(() => mockConfig.config).thenReturn('test config');
        when(() => mockConfig.proxyOnly).thenReturn(false);
        when(() => mockConfig.bypassSubnets).thenReturn([]);
      },
      build: () => cubit,
      act: (cubit) => cubit.connect(connectionConfig: mockConfig),
      verify: (_) {
        verify(() => mockV2ray.requestPermission()).called(1);
        verifyNever(() => mockV2ray.startV2Ray(
              blockedApps: any(named: 'blockedApps'),
              remark: any(named: 'remark'),
              config: any(named: 'config'),
              proxyOnly: any(named: 'proxyOnly'),
              bypassSubnets: any(named: 'bypassSubnets'),
              notificationDisconnectButtonName: any(named: 'notificationDisconnectButtonName'),
            ));
      },
    );

    blocTest<VpnConnectionCubit, VpnConnectionState>(
      'disconnect() calls stopV2Ray',
      setUp: () {
        when(() => mockV2ray.stopV2Ray()).thenAnswer((_) async {});
      },
      build: () => cubit,
      act: (cubit) => cubit.disconnect(),
      verify: (_) {
        verify(() => mockV2ray.stopV2Ray()).called(1);
      },
    );
  });
}

