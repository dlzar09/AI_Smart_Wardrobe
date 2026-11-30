part of 'splash_cubit.dart';

/// Where the app goes once the splash has finished.
enum SplashDestination { onboarding, welcome, setup, home }

class SplashState extends Equatable {
  const SplashState({this.destination});

  /// `null` while the splash is still deciding.
  final SplashDestination? destination;

  @override
  List<Object?> get props => [destination];
}
