import 'package:ai_smart_wardrobe/features/auth/data/datasources/auth_local_datasource.dart';
import 'package:ai_smart_wardrobe/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:ai_smart_wardrobe/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:ai_smart_wardrobe/features/auth/domain/usecases/sign_up_usecase.dart';
import 'package:ai_smart_wardrobe/features/auth/domain/usecases/social_sign_in_usecase.dart';
import 'package:ai_smart_wardrobe/features/auth/presentation/cubit/sign_up_cubit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late SignUpCubit cubit;
  late AuthLocalDataSource local;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    local = AuthLocalDataSourceImpl(prefs);
    final repository = AuthRepositoryImpl(
      remoteDataSource: FakeAuthRemoteDataSource(),
      localDataSource: local,
    );
    cubit = SignUpCubit(
      signUp: SignUpUseCase(repository),
      socialSignIn: SocialSignInUseCase(repository),
    );
  });

  tearDown(() => cubit.close());

  test('invalid form shows errors and does not submit', () async {
    await cubit.submit();
    expect(cubit.state.showErrors, isTrue);
    expect(cubit.state.status, AuthFormStatus.editing);
    expect(cubit.state.emailError, isNotNull);
    expect(cubit.state.termsError, isTrue);
  });

  test('valid form signs up and caches the user', () async {
    cubit
      ..fullNameChanged('Sara Karim')
      ..emailChanged('sara.karim@hey.com')
      ..passwordChanged('wardrobe1')
      ..termsChanged(true);
    await cubit.submit();
    expect(cubit.state.status, AuthFormStatus.success);
    expect(local.getCachedUser()?.fullName, 'Sara Karim');
  });
}
