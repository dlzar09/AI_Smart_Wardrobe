import '../../domain/entities/user_entity.dart';

class UserModel extends UserEntity {
  const UserModel({
    required super.id,
    required super.fullName,
    required super.email,
    super.provider,
    super.phone,
    super.photoPath,
    this.accessToken,
  });

  /// Session token returned by the backend; never exposed to the domain.
  final String? accessToken;

  factory UserModel.fromJson(Map<String, dynamic> json) => UserModel(
        id: json['id'] as String,
        fullName: json['full_name'] as String,
        email: json['email'] as String,
        provider: AuthProvider.values.firstWhere(
          (p) => p.name == json['provider'],
          orElse: () => AuthProvider.email,
        ),
        phone: json['phone'] as String?,
        photoPath: json['photo_path'] as String?,
        accessToken: json['access_token'] as String?,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'full_name': fullName,
        'email': email,
        'provider': provider.name,
        'phone': phone,
        'photo_path': photoPath,
        'access_token': accessToken,
      };
}
