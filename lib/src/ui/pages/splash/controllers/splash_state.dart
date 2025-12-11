import 'package:equatable/equatable.dart';

abstract class SplashState extends Equatable {
  const SplashState();

  @override
  List<Object?> get props => [];
}

class SplashInitial extends SplashState {
  const SplashInitial();
}

class SplashInitializing extends SplashState {
  final String message;

  const SplashInitializing(this.message);

  @override
  List<Object?> get props => [message];
}

class SplashInitialized extends SplashState {
  const SplashInitialized();
}

class SplashError extends SplashState {
  final String message;

  const SplashError(this.message);

  @override
  List<Object?> get props => [message];
}
