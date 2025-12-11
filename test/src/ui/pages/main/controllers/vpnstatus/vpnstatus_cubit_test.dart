import 'package:bloc_test/bloc_test.dart';
import 'package:catchy/src/data/models/vpn_status_model.dart';
import 'package:catchy/src/ui/pages/main/controllers/vpnstatus/vpnstatus_cubit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_v2ray/flutter_v2ray.dart';
import 'package:mocktail/mocktail.dart';

class MockFlutterV2ray extends Mock implements FlutterV2ray {}

void main() {
  late MockFlutterV2ray mockV2ray;
  late VpnStatusCubit cubit;

  setUp(() {
    mockV2ray = MockFlutterV2ray();
    cubit = VpnStatusCubit();
    cubit.v2RayInstance = mockV2ray;
  });

  tearDown(() {
    cubit.close();
  });

  group('VpnStatusCubit', () {
    test('initial state is VpnStatusInitial', () {
      expect(cubit.state, isA<VpnStatusInitial>());
    });

    blocTest<VpnStatusCubit, VpnStatusState>(
      'statusChanged() emits VpnStatusLoaded with correct status',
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
        cubit.statusChanged(status: status);
      },
      expect: () => [
        isA<VpnStatusLoaded>().having(
          (state) => state.status.download,
          'download',
          100,
        ).having(
          (state) => state.status.downloadSpeed,
          'downloadSpeed',
          50,
        ).having(
          (state) => state.status.duration,
          'duration',
          '00:05:00',
        ).having(
          (state) => state.status.state,
          'state',
          'CONNECTED',
        ).having(
          (state) => state.status.upload,
          'upload',
          200,
        ).having(
          (state) => state.status.uploadSpeed,
          'uploadSpeed',
          25,
        ),
      ],
    );

    blocTest<VpnStatusCubit, VpnStatusState>(
      'updateCoreVersion() updates coreVersion and re-emits state when state is VpnStatusLoaded',
      build: () {
        // First set a loaded state
        final status = VpnStatusModel(
          download: 100,
          downloadSpeed: 50,
          duration: '00:05:00',
          state: 'CONNECTED',
          upload: 200,
          uploadSpeed: 25,
        );
        cubit.statusChanged(status: status);
        return cubit;
      },
      act: (cubit) => cubit.updateCoreVersion(newCoreVersion: '1.2.3'),
      verify: (cubit) {
        expect(cubit.coreVersion, '1.2.3');
      },
    );

    blocTest<VpnStatusCubit, VpnStatusState>(
      'updateCoreVersion() emits VpnStatusInitial when state is not VpnStatusLoaded',
      build: () => cubit,
      act: (cubit) => cubit.updateCoreVersion(newCoreVersion: '1.2.3'),
      expect: () => [
        isA<VpnStatusInitial>(),
      ],
      verify: (cubit) {
        expect(cubit.coreVersion, '1.2.3');
      },
    );

    test('getDelay() returns delay from connected server when state is CONNECTED',
        () async {
      final status = VpnStatusModel(
        download: 100,
        downloadSpeed: 50,
        duration: '00:05:00',
        state: 'CONNECTED',
        upload: 200,
        uploadSpeed: 25,
      );
      cubit.statusChanged(status: status);

      when(() => mockV2ray.getConnectedServerDelay())
          .thenAnswer((_) async => 42);

      final delay = await cubit.getDelay(v2rayStatus: status);

      expect(delay, 42);
      verify(() => mockV2ray.getConnectedServerDelay()).called(1);
      verifyNever(() => mockV2ray.getServerDelay(config: any(named: 'config')));
    });

    test('getDelay() returns delay from server config when state is not CONNECTED',
        () async {
      final status = VpnStatusModel(
        download: 0,
        downloadSpeed: 0,
        duration: '',
        state: 'DISCONNECTED',
        upload: 0,
        uploadSpeed: 0,
      );

      when(() => mockV2ray.getServerDelay(config: 'test config'))
          .thenAnswer((_) async => 100);

      final delay = await cubit.getDelay(
        v2rayStatus: status,
        config: 'test config',
      );

      expect(delay, 100);
      verify(() => mockV2ray.getServerDelay(config: 'test config')).called(1);
      verifyNever(() => mockV2ray.getConnectedServerDelay());
    });

    test('getDelay() uses empty string when config is null', () async {
      final status = VpnStatusModel(
        download: 0,
        downloadSpeed: 0,
        duration: '',
        state: 'DISCONNECTED',
        upload: 0,
        uploadSpeed: 0,
      );

      when(() => mockV2ray.getServerDelay(config: ''))
          .thenAnswer((_) async => 150);

      final delay = await cubit.getDelay(v2rayStatus: status);

      expect(delay, 150);
      verify(() => mockV2ray.getServerDelay(config: '')).called(1);
    });
  });
}

