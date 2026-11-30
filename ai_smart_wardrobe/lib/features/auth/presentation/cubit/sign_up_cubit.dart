import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failures.dart';
import '../../domain/entities/auth_validators.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/usecases/sign_up_usecase.dart';
import '../../domain/usecases/social_sign_in_usecase.dart';
import 'auth_form_status.dart';

export 'auth_form_status.dart';

part 'sign_up_state.dart';

/// Drives 07 · Sign Up. A new account always continues to personalisation.
class SignUpCubit extends Cubit<SignUpState> {
  SignUpCubit({
    required SignUpUseCase signUp,
    required SocialSignInUseCase socialSignIn,
  })  : _signUp = signUp,
        _socialSignIn = socialSignIn,
        super(const SignUpState());

  final SignUpUseCase _signUp;
  final SocialSignInUseCase _socialSignIn;

  void fullNameChanged(String value) =>
      emit(state.copyWith(fullName: value, status: AuthFormStatus.editing));

  void emailChanged(String value) =>
      emit(state.copyWith(email: value, status: AuthFormStatus.editing));

  void passwordChanged(String value) =>
      emit(state.copyWith(password: value, status: AuthFormStatus.editing));

  void termsChanged(bool value) =>
      emit(state.copyWith(acceptedTerms: value, status: AuthFormStatus.editing));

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
    _handleResult(
      await _signUp(
        SignUpParams(
          fullName: state.fullName,
          email: state.email,
          password: state.password,
        ),
      ),
    );
  }

  Future<void> signUpWith(AuthProvider provider) async {
    if (state.isSubmitting) return;
    emit(
      state.copyWith(
        status: AuthFormStatus.submitting,
        activeProvider: () => provider,
        errorMessage: () => null,
      ),
    );
    _handleResult(await _socialSignIn(provider));
  }

  void _handleResult(Either<Failure, UserEntity> result) {
    result.fold(
      (failure) => emit(
        state.copyWith(
          status: AuthFormStatus.failure,
          activeProvider: () => null,
          errorMessage: () => failure.message,
        ),
      ),
      (_) => emit(
        state.copyWith(
          status: AuthFormStatus.success,
          activeProvider: () => null,
        ),
      ),
    );
  }
}
