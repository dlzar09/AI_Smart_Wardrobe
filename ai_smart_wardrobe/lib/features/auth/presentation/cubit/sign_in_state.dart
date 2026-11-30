part of 'sign_in_cubit.dart';

class SignInState extends Equatable {
  const SignInState({
    this.email = '',
    this.password = '',
    this.showErrors = false,
    this.status = AuthFormStatus.editing,
    this.activeProvider,
    this.errorMessage,
    this.destination = AuthDestination.home,
  });

  final String email;
  final String password;

  /// Field errors appear only after the first submit attempt.
  final bool showErrors;
  final AuthFormStatus status;

  /// Which button shows the spinner (email form, Apple or Google).
  final AuthProvider? activeProvider;
  final String? errorMessage;
  final AuthDestination destination;

  String? get emailError => showErrors ? AuthValidators.email(email) : null;

  String? get passwordError =>
      showErrors ? AuthValidators.existingPassword(password) : null;

  bool get isValid =>
      AuthValidators.email(email) == null &&
      AuthValidators.existingPassword(password) == null;

  bool get isSubmitting => status == AuthFormStatus.submitting;

  SignInState copyWith({
    String? email,
    String? password,
    bool? showErrors,
    AuthFormStatus? status,
    AuthProvider? Function()? activeProvider,
    String? Function()? errorMessage,
    AuthDestination? destination,
  }) =>
      SignInState(
        email: email ?? this.email,
        password: password ?? this.password,
        showErrors: showErrors ?? this.showErrors,
        status: status ?? this.status,
        activeProvider:
            activeProvider != null ? activeProvider() : this.activeProvider,
        errorMessage: errorMessage != null ? errorMessage() : this.errorMessage,
        destination: destination ?? this.destination,
      );

  @override
  List<Object?> get props => [
        email,
        password,
        showErrors,
        status,
        activeProvider,
        errorMessage,
        destination,
      ];
}
