import 'package:equatable/equatable.dart';

/// A selectable style direction (Minimal, Classic, …).
class StyleOptionEntity extends Equatable {
  const StyleOptionEntity({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.imagePath,
  });

  final String id;
  final String title;
  final String subtitle;
  final String imagePath;

  @override
  List<Object?> get props => [id, title, subtitle, imagePath];
}

/// A garment color swatch. [argb] is swatch data, not a theme token.
class ColorOptionEntity extends Equatable {
  const ColorOptionEntity({
    required this.id,
    required this.name,
    required this.argb,
  });

  final String id;
  final String name;
  final int argb;

  @override
  List<Object?> get props => [id, name, argb];
}

/// Everything the personalisation steps offer.
class SetupOptionsEntity extends Equatable {
  const SetupOptionsEntity({
    required this.styles,
    required this.colors,
    required this.avoidColors,
  });

  final List<StyleOptionEntity> styles;
  final List<ColorOptionEntity> colors;
  final List<String> avoidColors;

  @override
  List<Object?> get props => [styles, colors, avoidColors];
}
