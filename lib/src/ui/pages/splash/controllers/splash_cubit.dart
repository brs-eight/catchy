import 'package:bloc/bloc.dart';
import 'package:catchy/src/ui/pages/main/controllers/vpnstatus/vpnstatus_cubit.dart';
import 'package:catchy/src/ui/pages/splash/controllers/splash_state.dart';
import 'package:flutter_v2ray/flutter_v2ray.dart';
import 'package:get_it/get_it.dart';

class SplashCubit extends Cubit<SplashState> {
  SplashCubit() : super(const SplashInitial());

  /// Initialize app services and preload data
  Future<void> initialize() async {
    try {
      emit(const SplashInitializing('Initializing VPN core...'));

      // Wait a bit for GetIt registration to complete
      await Future.delayed(const Duration(milliseconds: 100));

      // Wait for V2Ray initialization to complete
      FlutterV2ray? flutterV2ray;
      try {
        flutterV2ray = GetIt.I<FlutterV2ray>();
      } catch (e) {
        emit(const SplashError('VPN service not available'));
        return;
      }
      
      // Check if V2Ray is already initialized by trying to get core version
      // If not ready, wait a bit and retry
      String? coreVersion;
      int retries = 0;
      const maxRetries = 20; // 10 seconds max wait
      
      while (retries < maxRetries) {
        try {
          final version = await flutterV2ray.getCoreVersion();
          if (version.isNotEmpty) {
            coreVersion = version;
            break;
          }
        } catch (e) {
          // V2Ray not ready yet, wait and retry
        }
        await Future.delayed(const Duration(milliseconds: 500));
        retries++;
      }

      if (coreVersion == null || coreVersion.isEmpty) {
        // Still proceed - V2Ray might initialize later
        emit(const SplashInitializing('VPN core initializing...'));
        await Future.delayed(const Duration(milliseconds: 500));
      }

      emit(const SplashInitializing('Loading VPN status...'));

      // Preload VPN status (access to trigger initialization)
      GetIt.I<VpnStatusCubit>();
      
      // Give a small delay to ensure status is updated
      await Future.delayed(const Duration(milliseconds: 300));

      emit(const SplashInitializing('Preparing interface...'));

      // Preload any cached data or settings
      // This gives time for any other initialization tasks
      await Future.delayed(const Duration(milliseconds: 200));

      emit(const SplashInitialized());
    } catch (e) {
      emit(SplashError('Initialization error: ${e.toString()}'));
    }
  }
}
