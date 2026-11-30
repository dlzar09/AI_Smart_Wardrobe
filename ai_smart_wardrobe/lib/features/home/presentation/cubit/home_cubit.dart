import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/usecases/usecase.dart';
import '../../../auth/domain/entities/user_entity.dart';
import '../../../auth/domain/usecases/get_current_user_usecase.dart';
import '../../../auth/domain/usecases/sign_out_usecase.dart';

part 'home_state.dart';

/// Placeholder until the Home Dashboard section is built.
class HomeCubit extends Cubit<HomeState> {
  HomeCubit({
    required GetCurrentUserUseCase getCurrentUser,
    required SignOutUseCase signOut,
  })  : _getCurrentUser = getCurrentUser,
        _signOut = signOut,
        super(const HomeState());

  final GetCurrentUserUseCase _getCurrentUser;
  final SignOutUseCase _signOut;

  Future<void> load() async {
    final result = await _getCurrentUser(const NoParams());
    result.fold((_) {}, (user) => emit(HomeState(user: user)));
  }

  Future<void> signOut() async {
    await _signOut(const NoParams());
    emit(const HomeState(signedOut: true));
  }
}
