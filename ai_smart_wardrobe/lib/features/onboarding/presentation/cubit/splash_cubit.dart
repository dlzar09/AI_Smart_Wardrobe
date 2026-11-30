import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/usecases/usecase.dart';
import '../../../auth/domain/usecases/get_current_user_usecase.dart';
import '../../../setup/domain/usecases/check_setup_completed_usecase.dart';
import '../../domain/usecases/check_onboarding_completed_usecase.dart';

part 'splash_state.dart';

/// Decides the first screen: signed-in users go to Home (or finish setup),
/// returning visitors go to Welcome, first launches see the onboarding stories.
class SplashCubit extends Cubit<SplashState> {
  SplashCubit({
    required CheckOnboardingCompletedUseCase checkOnboardingCompleted,
    required GetCurrentUserUseCase getCurrentUser,
    required CheckSetupCompletedUseCase checkSetupCompleted,
    this.minimumDuration = const Duration(milliseconds: 1600),
  })  : _checkOnboardingCompleted = checkOnboardingCompleted,
        _getCurrentUser = getCurrentUser,
        _checkSetupCompleted = checkSetupCompleted,
        super(const SplashState());

  final CheckOnboardingCompletedUseCase _checkOnboardingCompleted;
  final GetCurrentUserUseCase _getCurrentUser;
  final CheckSetupCompletedUseCase _checkSetupCompleted;

  /// Keeps the brand moment on screen even when the checks are instant.
  final Duration minimumDuration;

  Future<void> start() async {
    final results = await Future.wait([
      _resolveDestination(),
      Future<void>.delayed(minimumDuration),
    ]);
    emit(SplashState(destination: results.first as SplashDestination));
  }

  Future<SplashDestination> _resolveDestination() async {
    final user = (await _getCurrentUser(const NoParams()))
        .fold((_) => null, (user) => user);
    if (user != null) {
      final setupDone = (await _checkSetupCompleted(const NoParams()))
          .fold((_) => false, (done) => done);
      return setupDone ? SplashDestination.home : SplashDestination.setup;
    }

    final onboardingDone = (await _checkOnboardingCompleted(const NoParams()))
        .fold((_) => false, (done) => done);
    return onboardingDone
        ? SplashDestination.welcome
        : SplashDestination.onboarding;
  }
}
