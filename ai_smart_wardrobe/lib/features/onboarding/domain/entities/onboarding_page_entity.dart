import 'package:equatable/equatable.dart';

class OnboardingPageEntity extends Equatable {
  const OnboardingPageEntity({
    required this.overline,
    required this.title,
    required this.description,
    required this.imagePath,
    this.showSkip = true,
  });

  final String overline;
  final String title;
  final String description;
  final String imagePath;

  /// The last story has no Skip pill.
  final bool showSkip;

  @override
  List<Object?> get props => [overline, title, description, imagePath, showSkip];
}
