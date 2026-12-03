import 'package:flutter/material.dart';

import '../../../../core/widgets/swatch_button.dart';
import '../../domain/entities/style_option_entity.dart';

/// Favorite-color swatch for setup step 2.
class ColorSwatchTile extends StatelessWidget {
  const ColorSwatchTile({
    super.key,
    required this.option,
    required this.selected,
    required this.onTap,
  });

  final ColorOptionEntity option;
  final bool selected;
  final VoidCallback onTap;

  static const double width = SwatchButton.width;

  @override
  Widget build(BuildContext context) => SwatchButton(
        name: option.name,
        argb: option.argb,
        selected: selected,
        onTap: onTap,
      );
}
