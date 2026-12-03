import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/usecases/usecase.dart';
import '../../../auth/domain/entities/user_entity.dart';
import '../../../auth/domain/usecases/get_current_user_usecase.dart';
import '../../../auth/domain/usecases/sign_out_usecase.dart';

part 'profile_state.dart';

/// Placeholder until "08 — Favorites & Profile" is built: shows who is signed
/// in and lets them sign out.
class ProfileCubit extends Cubit<ProfileState> {
  ProfileCubit({
    required GetCurrentUserUseCase getCurrentUser,
    required SignOutUseCase signOut,
  })  : _getCurrentUser = getCurrentUser,
        _signOut = signOut,
        super(const ProfileState());

  final GetCurrentUserUseCase _getCurrentUser;
  final SignOutUseCase _signOut;

  Future<void> load() async {
    final result = await _getCurrentUser(const NoParams());
    result.fold((_) {}, (user) => emit(ProfileState(user: user)));
  }

  Future<void> signOut() async {
    await _signOut(const NoParams());
    emit(const ProfileState(signedOut: true));
  }
}
