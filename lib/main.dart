import 'package:catchy/src/config/dependency_inj/getIt.dart';
import 'package:catchy/src/config/routing/app_router.dart';
import 'package:catchy/src/ui/pages/main/controllers/vpnstatus/vpnstatus_cubit.dart';
import 'package:catchy/src/ui/pages/main/controllers/vpnconnection/vpn_connection_cubit.dart';
import 'package:catchy/src/ui/pages/main/controllers/vpndelay/vpn_delay_cubit.dart';
import 'package:catchy/src/ui/pages/main/controllers/homepage/home_page_cubit.dart';
import 'package:catchy/src/ui/pages/main/controllers/theme/theme_cubit.dart';
import 'package:catchy/src/ui/pages/main/controllers/font/font_cubit.dart';
import 'package:catchy/src/ui/pages/splash/controllers/splash_cubit.dart';
import 'package:catchy/src/ui/theme/app_theme.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final GetItServiceLocator getItServiceLocator = GetItServiceLocator();
  getItServiceLocator.servicesSetup();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final router = AppRouter.createRouter();

    return MultiBlocProvider(
      providers: [
        BlocProvider<ThemeCubit>(create: (_) => GetIt.I.get<ThemeCubit>()),
        BlocProvider<FontCubit>(create: (_) => GetIt.I.get<FontCubit>()),
        BlocProvider<SplashCubit>(create: (_) => GetIt.I.get<SplashCubit>()),
        BlocProvider<VpnStatusCubit>(create: (_) => GetIt.I.get<VpnStatusCubit>()),
        BlocProvider<VpnConnectionCubit>(create: (_) => GetIt.I.get<VpnConnectionCubit>()),
        BlocProvider<VpnDelayCubit>(create: (_) => GetIt.I.get<VpnDelayCubit>()),
        BlocProvider<HomePageCubit>(create: (_) => GetIt.I.get<HomePageCubit>()),
      ],
      child: BlocBuilder<FontCubit, FontState>(
        builder: (context, fontState) {
          return BlocBuilder<ThemeCubit, ThemeState>(
            builder: (context, themeState) {
              final fontFamily = fontState.fontFamily;
              final themeMode = themeState.themeMode;

              return MaterialApp.router(
                title: 'Catchy VPN',
                themeMode: themeMode,
                theme: AppTheme.getLightTheme(fontFamily),
                darkTheme: AppTheme.getDarkTheme(fontFamily),
                routerConfig: router,
              );
            },
          );
        },
      ),
    );
  }
}
