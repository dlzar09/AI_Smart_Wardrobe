part of 'sign_up_cubit.dart';

class SignUpState extends Equatable {
  const SignUpState({
    this.fullName = '',
    this.email = '',
    this.password = '',
    this.acceptedTerms = false,
    this.showErrors = false,
    this.status = AuthFormStatus.editing,
    this.activeProvider,
    this.errorMessage,
  });

  final String fullName;
  final String email;
  final String password;
  final bool acceptedTerms;

  /// Field errors appear only after the first submit attempt.
  final bool showErrors;
  final AuthFormStatus status;
  final AuthProvider? activeProvider;
  final String? errorMessage;

  String? get fullNameError =>
      showErrors ? AuthValidators.fullName(fullName) : null;

  String? get emailError => showErrors ? AuthValidators.email(email) : null;

  String? get passwordError =>
      showErrors ? AuthValidators.newPassword(password) : null;

  bool get termsError => showErrors && !acceptedTerms;

  bool get isValid =>
      AuthValidators.fullName(fullName) == null &&
      AuthValidators.email(email) == null &&
      AuthValidators.newPassword(password) == null &&
      acceptedTerms;

  bool get isSubmitting => status == AuthFormStatus.submitting;

  SignUpState copyWith({
    String? fullName,
    String? email,
    String? password,
    bool? acceptedTerms,
    bool? showErrors,
    AuthFormStatus? status,
    AuthProvider? Function()? activeProvider,
    String? Function()? errorMessage,
  }) =>
      SignUpState(
        fullName: fullName ?? this.fullName,
        email: email ?? this.email,
        password: password ?? this.password,
        acceptedTerms: acceptedTerms ?? this.acceptedTerms,
        showErrors: showErrors ?? this.showErrors,
        status: status ?? this.status,
        activeProvider:
            activeProvider != null ? activeProvider() : this.activeProvider,
        errorMessage: errorMessage != null ? errorMessage() : this.errorMessage,
      );

  @override
  List<Object?> get props => [
        fullName,
        email,
        password,
        acceptedTerms,
        showErrors,
        status,
        activeProvider,
        errorMessage,
      ];
}
