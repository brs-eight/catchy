import 'package:catchy/src/data/models/vpn_status_model.dart';
import 'package:catchy/src/domain/entities/vpn_status.dart';
import 'package:catchy/src/ui/pages/main/controllers/vpnconnection/vpn_connection_cubit.dart';
import 'package:catchy/src/ui/pages/main/controllers/vpndelay/vpn_delay_cubit.dart';
import 'package:catchy/src/ui/pages/main/controllers/vpnstatus/vpnstatus_cubit.dart';
import 'package:catchy/src/ui/pages/main/controllers/homepage/home_page_cubit.dart';
import 'package:catchy/src/ui/pages/main/controllers/theme/theme_cubit.dart';
import 'package:catchy/src/ui/pages/main/controllers/font/font_cubit.dart';
import 'package:catchy/src/ui/pages/splash/controllers/splash_cubit.dart';
import 'package:flutter_v2ray/flutter_v2ray.dart';
import 'package:get_it/get_it.dart';

class GetItServiceLocator {
  final GetIt getIt = GetIt.I;

  void servicesSetup() {
    setupThemeAndFont();
    setupSplash();
    setupV2Ray();
  }

  void setupThemeAndFont() {
    final themeCubit = ThemeCubit();
    final fontCubit = FontCubit();

    getIt.registerSingleton<ThemeCubit>(themeCubit);
    getIt.registerSingleton<FontCubit>(fontCubit);
  }

  void setupV2Ray() {
    final vpnCubit = VpnStatusCubit();

    final FlutterV2ray flutterV2ray = FlutterV2ray(
      onStatusChanged: (status) {
        IVpnStatus vpnStatus = VpnStatusModel(
          download: status.download,
          downloadSpeed: status.downloadSpeed,
          duration: status.duration,
          state: status.state,
          upload: status.upload,
          uploadSpeed: status.uploadSpeed,
        );

        vpnCubit.statusChanged(status: vpnStatus);
      },
    );
    String? coreVersion;

    flutterV2ray
        .initializeV2Ray(
          notificationIconResourceType: "mipmap",
          notificationIconResourceName: "ic_launcher",
        )
        .then((value) async {
          coreVersion = await flutterV2ray.getCoreVersion();
          vpnCubit.updateCoreVersion(newCoreVersion: coreVersion ?? 'Unavailable');
        });
    // Assign the v2ray instance to the status cubit so it can query delays if needed
    vpnCubit.v2RayInstance = flutterV2ray;

    final vpnConnectionCubit = VpnConnectionCubit(v2RayInstance: flutterV2ray);
    final vpnDelayCubit = VpnDelayCubit(v2RayInstance: flutterV2ray);

    final homePageCubit = HomePageCubit();

    getIt.registerSingleton<VpnStatusCubit>(vpnCubit);
    getIt.registerSingleton<VpnConnectionCubit>(vpnConnectionCubit);
    getIt.registerSingleton<VpnDelayCubit>(vpnDelayCubit);
    getIt.registerSingleton<HomePageCubit>(homePageCubit);
    getIt.registerSingleton<FlutterV2ray>(flutterV2ray);
  }

  void setupSplash() {
    final splashCubit = SplashCubit();
    getIt.registerSingleton<SplashCubit>(splashCubit);
  }
}
