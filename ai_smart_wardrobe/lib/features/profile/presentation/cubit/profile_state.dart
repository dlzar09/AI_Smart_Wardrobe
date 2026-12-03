part of 'profile_cubit.dart';

class ProfileState extends Equatable {
  const ProfileState({this.user, this.signedOut = false});

  final UserEntity? user;
  final bool signedOut;

  @override
  List<Object?> get props => [user, signedOut];
}
