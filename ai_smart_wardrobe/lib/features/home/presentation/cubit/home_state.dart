part of 'home_cubit.dart';

class HomeState extends Equatable {
  const HomeState({this.user, this.signedOut = false});

  final UserEntity? user;
  final bool signedOut;

  @override
  List<Object?> get props => [user, signedOut];
}
