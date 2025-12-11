import 'package:bloc_test/bloc_test.dart';
import 'package:catchy/src/data/models/vpn_status_model.dart';
import 'package:catchy/src/ui/pages/main/controllers/vpndelay/vpn_delay_cubit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_v2ray/flutter_v2ray.dart';
import 'package:mocktail/mocktail.dart';

class MockFlutterV2ray extends Mock implements FlutterV2ray {}

void main() {
  late MockFlutterV2ray mockV2ray;
  late VpnDelayCubit cubit;

  setUp(() {
    mockV2ray = MockFlutterV2ray();
    cubit = VpnDelayCubit(v2RayInstance: mockV2ray);
  });

  tearDown(() {
    cubit.close();
  });

  group('VpnDelayCubit', () {
    test('initial state is VpnDelayInitial', () {
      expect(cubit.state, isA<VpnDelayInitial>());
    });

    blocTest<VpnDelayCubit, VpnDelayState>(
      'getDelayFromRunned() gets delay when VPN is CONNECTED',
      setUp: () {
        when(() => mockV2ray.getConnectedServerDelay())
            .thenAnswer((_) async => 42);
      },
      build: () => cubit,
      act: (cubit) {
        final status = VpnStatusModel(
          download: 100,
          downloadSpeed: 50,
          duration: '00:05:00',
          state: 'CONNECTED',
          upload: 200,
          uploadSpeed: 25,
        );
        cubit.getDelayFromRunned(v2rayStatus: status);
      },
      expect: () => [
        isA<VpnDelayLoaded>().having(
          (state) => state.delay,
          'delay',
          '42',
        ),
      ],
      verify: (_) {
        verify(() => mockV2ray.getConnectedServerDelay()).called(1);
      },
    );

    blocTest<VpnDelayCubit, VpnDelayState>(
      'getDelayFromRunned() does nothing when VPN is not CONNECTED',
      build: () => cubit,
      act: (cubit) {
        final status = VpnStatusModel(
          download: 0,
          downloadSpeed: 0,
          duration: '',
          state: 'DISCONNECTED',
          upload: 0,
          uploadSpeed: 0,
        );
        cubit.getDelayFromRunned(v2rayStatus: status);
      },
      expect: () => [],
      verify: (_) {
        verifyNever(() => mockV2ray.getConnectedServerDelay());
        verifyNever(() => mockV2ray.getServerDelay(config: any(named: 'config')));
      },
    );

    blocTest<VpnDelayCubit, VpnDelayState>(
      'getDelayFromServer() gets delay from server config',
      setUp: () {
        when(() => mockV2ray.getServerDelay(config: 'test config'))
            .thenAnswer((_) async => 100);
      },
      build: () => cubit,
      act: (cubit) {
        final status = VpnStatusModel(
          download: 0,
          downloadSpeed: 0,
          duration: '',
          state: 'DISCONNECTED',
          upload: 0,
          uploadSpeed: 0,
        );
        cubit.getDelayFromServer(
          v2rayStatus: status,
          config: 'test config',
        );
      },
      expect: () => [
        isA<VpnDelayLoaded>().having(
          (state) => state.delay,
          'delay',
          '100',
        ),
      ],
      verify: (_) {
        verify(() => mockV2ray.getServerDelay(config: 'test config')).called(1);
      },
    );

    blocTest<VpnDelayCubit, VpnDelayState>(
      'getDelayFromServer() uses empty string when config is null',
      setUp: () {
        when(() => mockV2ray.getServerDelay(config: ''))
            .thenAnswer((_) async => 150);
      },
      build: () => cubit,
      act: (cubit) {
        final status = VpnStatusModel(
          download: 0,
          downloadSpeed: 0,
          duration: '',
          state: 'DISCONNECTED',
          upload: 0,
          uploadSpeed: 0,
        );
        cubit.getDelayFromServer(v2rayStatus: status);
      },
      expect: () => [
        isA<VpnDelayLoaded>().having(
          (state) => state.delay,
          'delay',
          '150',
        ),
      ],
      verify: (_) {
        verify(() => mockV2ray.getServerDelay(config: '')).called(1);
      },
    );
  });
}

