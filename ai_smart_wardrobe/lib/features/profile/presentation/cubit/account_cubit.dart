import 'dart:typed_data';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/usecases/usecase.dart';
import '../../../auth/domain/entities/auth_validators.dart';
import '../../../auth/domain/entities/user_entity.dart';
import '../../../auth/domain/usecases/delete_account_usecase.dart';
import '../../../auth/domain/usecases/get_current_user_usecase.dart';
import '../../../auth/domain/usecases/update_profile_usecase.dart';
import '../../../wardrobe/domain/usecases/store_clothing_image_usecase.dart';
import '../../domain/usecases/export_user_data_usecase.dart';

enum AccountStatus { loading, editing, saving, saved, deleted }

class AccountState extends Equatable {
  const AccountState({
    this.status = AccountStatus.loading,
    this.user,
    this.fullName = '',
    this.email = '',
    this.phone = '',
    this.photoPath,
    this.showErrors = false,
    this.message,
  });

  final AccountStatus status;
  final UserEntity? user;
  final String fullName;
  final String email;
  final String phone;
  final String? photoPath;
  final bool showErrors;
  final String? message;

  String? get nameError => showErrors ? AuthValidators.fullName(fullName) : null;
  String? get emailError => showErrors ? AuthValidators.email(email) : null;

  bool get valid =>
      AuthValidators.fullName(fullName) == null && AuthValidators.email(email) == null;

  String get initials => fullName
      .split(' ')
      .where((p) => p.isNotEmpty)
      .take(2)
      .map((p) => p[0].toUpperCase())
      .join();

  AccountState copyWith({
    AccountStatus? status,
    UserEntity? user,
    String? fullName,
    String? email,
    String? phone,
    String? Function()? photoPath,
    bool? showErrors,
    String? Function()? message,
  }) =>
      AccountState(
        status: status ?? this.status,
        user: user ?? this.user,
        fullName: fullName ?? this.fullName,
        email: email ?? this.email,
        phone: phone ?? this.phone,
        photoPath: photoPath != null ? photoPath() : this.photoPath,
        showErrors: showErrors ?? this.showErrors,
        message: message != null ? message() : this.message,
      );

  @override
  List<Object?> get props =>
      [status, user, fullName, email, phone, photoPath, showErrors, message];
}

/// 08 · 07 Profile — Account Settings.
class AccountCubit extends Cubit<AccountState> {
  AccountCubit({
    required GetCurrentUserUseCase getCurrentUser,
    required UpdateProfileUseCase updateProfile,
    required DeleteAccountUseCase deleteAccount,
    required ExportUserDataUseCase exportData,
    required StoreClothingImageUseCase storeImage,
  })  : _getUser = getCurrentUser,
        _update = updateProfile,
        _delete = deleteAccount,
        _export = exportData,
        _storeImage = storeImage,
        super(const AccountState());

  final GetCurrentUserUseCase _getUser;
  final UpdateProfileUseCase _update;
  final DeleteAccountUseCase _delete;
  final ExportUserDataUseCase _export;
  final StoreClothingImageUseCase _storeImage;

  Future<void> load() async {
    final user = (await _getUser(const NoParams())).fold((_) => null, (u) => u);
    emit(
      state.copyWith(
        status: AccountStatus.editing,
        user: user,
        fullName: user?.fullName ?? '',
        email: user?.email ?? '',
        phone: user?.phone ?? '',
        photoPath: () => user?.photoPath,
      ),
    );
  }

  void nameChanged(String v) =>
      emit(state.copyWith(fullName: v, status: AccountStatus.editing));

  void emailChanged(String v) =>
      emit(state.copyWith(email: v, status: AccountStatus.editing));

  void phoneChanged(String v) =>
      emit(state.copyWith(phone: v, status: AccountStatus.editing));

  Future<void> photoPicked(Uint8List bytes) async {
    final stored = await _storeImage(bytes);
    stored.fold(
      (f) => emit(state.copyWith(message: () => f.message)),
      (path) => emit(state.copyWith(photoPath: () => path)),
    );
  }

  Future<void> save() async {
    if (!state.valid) {
      emit(state.copyWith(showErrors: true));
      return;
    }
    emit(state.copyWith(status: AccountStatus.saving));
    final result = await _update(
      UpdateProfileParams(
        fullName: state.fullName,
        email: state.email,
        phone: state.phone,
        photoPath: state.photoPath,
      ),
    );
    result.fold(
      (f) => emit(
        state.copyWith(status: AccountStatus.editing, message: () => f.message),
      ),
      (user) => emit(state.copyWith(status: AccountStatus.saved, user: user)),
    );
  }

  /// JSON of everything stored, for the share sheet.
  Future<String?> exportData() async =>
      (await _export(const NoParams())).fold((_) => null, (json) => json);

  Future<void> deleteAccount() async {
    await _delete(const NoParams());
    emit(state.copyWith(status: AccountStatus.deleted));
  }

  void clearMessage() => emit(state.copyWith(message: () => null));
}
