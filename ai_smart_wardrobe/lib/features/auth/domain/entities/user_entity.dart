import 'package:equatable/equatable.dart';

enum AuthProvider { email, apple, google }

class UserEntity extends Equatable {
  const UserEntity({
    required this.id,
    required this.fullName,
    required this.email,
    this.provider = AuthProvider.email,
  });

  final String id;
  final String fullName;
  final String email;
  final AuthProvider provider;

  String get firstName => fullName.split(' ').first;

  @override
  List<Object?> get props => [id, fullName, email, provider];
}
