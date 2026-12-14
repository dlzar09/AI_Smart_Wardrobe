import 'package:equatable/equatable.dart';

enum AuthProvider { email, apple, google }

class UserEntity extends Equatable {
  const UserEntity({
    required this.id,
    required this.fullName,
    required this.email,
    this.provider = AuthProvider.email,
    this.phone,
    this.photoPath,
  });

  final String id;
  final String fullName;
  final String email;
  final AuthProvider provider;
  final String? phone;

  /// Profile photo (same path formats as wardrobe photos).
  final String? photoPath;

  String get firstName => fullName.split(' ').first;

  String get initials => fullName
      .split(' ')
      .where((p) => p.isNotEmpty)
      .take(2)
      .map((p) => p[0].toUpperCase())
      .join();

  @override
  List<Object?> get props => [id, fullName, email, provider, phone, photoPath];
}
