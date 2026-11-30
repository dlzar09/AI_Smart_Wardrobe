import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../../../setup/domain/usecases/check_setup_completed_usecase.dart';
import '../../domain/entities/auth_validators.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/usecases/sign_in_usecase.dart';
import '../../domain/usecases/social_sign_in_usecase.dart';
import 'auth_form_status.dart';

export 'auth_form_status.dart';

part 'sign_in_state.dart';

/// Drives 05 · Welcome (social buttons) and 06 · Sign In.
class SignInCubit extends Cubit<SignInState> {
  SignInCubit({
    required SignInUseCase signIn,
    required SocialSignInUseCase socialSignIn,
    required CheckSetupCompletedUseCase checkSetupCompleted,
  })  : _signIn = signIn,
        _socialSignIn = socialSignIn,
        _checkSetupCompleted = checkSetupCompleted,
        super(const SignInState());

  final SignInUseCase _signIn;
  final SocialSignInUseCase _socialSignIn;
  final CheckSetupCompletedUseCase _checkSetupCompleted;

  void emailChanged(String value) => emit(
        state.copyWith(email: value, status: AuthFormStatus.editing),
      );

  void passwordChanged(String value) => emit(
        state.copyWith(password: value, status: AuthFormStatus.editing),
      );

  Future<void> submit() async {
    if (state.isSubmitting) return;
    if (!state.isValid) {
      emit(state.copyWith(showErrors: true));
      return;
    }
    emit(
      state.copyWith(
        showErrors: true,
        status: AuthFormStatus.submitting,
        activeProvider: () => AuthProvider.email,
        errorMessage: () => null,
      ),
    );
    await _handleResult(
      await _signIn(SignInParams(email: state.email, password: state.password)),
    );
  }

  Future<void> signInWith(AuthProvider provider) async {
    if (state.isSubmitting) return;
    emit(
      state.copyWith(
        status: AuthFormStatus.submitting,
        activeProvider: () => provider,
        errorMessage: () => null,
      ),
    );
    await _handleResult(await _socialSignIn(provider));
  }

  Future<void> _handleResult(Either<Failure, UserEntity> result) async {
    await result.fold(
      (failure) async => emit(
        state.copyWith(
          status: AuthFormStatus.failure,
          activeProvider: () => null,
          errorMessage: () => failure.message,
        ),
      ),
      (_) async {
        // Returning users who finished personalisation go straight home.
        final setupDone = (await _checkSetupCompleted(const NoParams()))
            .fold((_) => false, (done) => done);
        emit(
          state.copyWith(
            status: AuthFormStatus.success,
            activeProvider: () => null,
            destination:
                setupDone ? AuthDestination.home : AuthDestination.setup,
          ),
        );
      },
    );
  }
}
