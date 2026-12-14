part of 'profile_cubit.dart';

class ProfileState extends Equatable {
  const ProfileState({
    this.user,
    this.styleNames = const [],
    this.pieces = 0,
    this.outfits = 0,
    this.saved = 0,
    this.dnaColors = const [],
    this.dnaTags = const [],
    this.signedOut = false,
  });

  final UserEntity? user;
  final List<String> styleNames;
  final int pieces;

  /// Outfits worn or planned.
  final int outfits;
  final int saved;

  /// "Your style DNA": most-worn colors (swatch values) and traits.
  final List<int> dnaColors;
  final List<String> dnaTags;
  final bool signedOut;

  ProfileState copyWith({
    UserEntity? user,
    List<String>? styleNames,
    int? pieces,
    int? outfits,
    int? saved,
    List<int>? dnaColors,
    List<String>? dnaTags,
    bool? signedOut,
  }) =>
      ProfileState(
        user: user ?? this.user,
        styleNames: styleNames ?? this.styleNames,
        pieces: pieces ?? this.pieces,
        outfits: outfits ?? this.outfits,
        saved: saved ?? this.saved,
        dnaColors: dnaColors ?? this.dnaColors,
        dnaTags: dnaTags ?? this.dnaTags,
        signedOut: signedOut ?? this.signedOut,
      );

  @override
  List<Object?> get props =>
      [user, styleNames, pieces, outfits, saved, dnaColors, dnaTags, signedOut];
}
