part of 'home_page_cubit.dart';

sealed class HomePageState extends Equatable {
  const HomePageState();

  @override
  List<Object> get props => [];
}

final class HomePageInitial extends HomePageState {}

class HomePageLoaded extends HomePageState {
  final String configText;
  final List<String> bypassSubnets;
  final bool proxyOnly;

  const HomePageLoaded({
    required this.configText,
    required this.bypassSubnets,
    required this.proxyOnly,
  });

  @override
  List<Object> get props => [configText, bypassSubnets, proxyOnly];

  HomePageLoaded copyWith({
    String? configText,
    List<String>? bypassSubnets,
    bool? proxyOnly,
  }) {
    return HomePageLoaded(
      configText: configText ?? this.configText,
      bypassSubnets: bypassSubnets ?? this.bypassSubnets,
      proxyOnly: proxyOnly ?? this.proxyOnly,
    );
  }
}

class HomePageImportError extends HomePageState {
  final String errorMessage;
  final HomePageLoaded previousState;

  const HomePageImportError({
    required this.errorMessage,
    required this.previousState,
  });

  @override
  List<Object> get props => [errorMessage, previousState];
}

class HomePageImportSuccess extends HomePageState {
  final HomePageLoaded loadedState;

  const HomePageImportSuccess({required this.loadedState});

  @override
  List<Object> get props => [loadedState];
}

