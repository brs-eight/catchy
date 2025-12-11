import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_v2ray/flutter_v2ray.dart';

part 'home_page_state.dart';

class HomePageCubit extends Cubit<HomePageState> {
  HomePageCubit() : super(HomePageInitial());

  void updateConfig(String config) {
    if (state is HomePageLoaded) {
      final currentState = state as HomePageLoaded;
      emit(currentState.copyWith(configText: config));
    } else {
      emit(HomePageLoaded(
        configText: config,
        bypassSubnets: const [],
        proxyOnly: false,
      ));
    }
  }

  void updateBypassSubnets(List<String> subnets) {
    if (state is HomePageLoaded) {
      final currentState = state as HomePageLoaded;
      emit(currentState.copyWith(bypassSubnets: subnets));
    } else {
      emit(HomePageLoaded(
        configText: '',
        bypassSubnets: subnets,
        proxyOnly: false,
      ));
    }
  }

  void updateProxyOnly(bool value) {
    if (state is HomePageLoaded) {
      final currentState = state as HomePageLoaded;
      emit(currentState.copyWith(proxyOnly: value));
    } else {
      emit(HomePageLoaded(
        configText: '',
        bypassSubnets: const [],
        proxyOnly: value,
      ));
    }
  }

  void importConfigFromClipboard(String clipboardText) {
    try {
      final link = clipboardText.trim();
      if (link.isEmpty) {
        _emitError('Clipboard is empty');
        return;
      }

      final v2rayURL = FlutterV2ray.parseFromURL(link);
      final config = v2rayURL.getFullConfiguration();
      
      final newState = state is HomePageLoaded
          ? (state as HomePageLoaded).copyWith(configText: config)
          : HomePageLoaded(
              configText: config,
              bypassSubnets: const [],
              proxyOnly: false,
            );
      
      emit(HomePageImportSuccess(loadedState: newState));
      // Immediately transition to loaded state
      emit(newState);
    } catch (e) {
      _emitError('Import error: $e');
    }
  }

  void reset() {
    emit(HomePageInitial());
  }

  void _emitError(String errorMessage) {
    if (state is HomePageLoaded) {
      emit(HomePageImportError(
        errorMessage: errorMessage,
        previousState: state as HomePageLoaded,
      ));
    } else {
      // If no previous state, create a default one
      emit(HomePageImportError(
        errorMessage: errorMessage,
        previousState: const HomePageLoaded(
          configText: '',
          bypassSubnets: [],
          proxyOnly: false,
        ),
      ));
    }
  }
}

