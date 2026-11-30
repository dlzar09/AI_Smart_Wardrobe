import '../../domain/entities/onboarding_page_entity.dart';

class OnboardingPageModel extends OnboardingPageEntity {
  const OnboardingPageModel({
    required super.overline,
    required super.title,
    required super.description,
    required super.imagePath,
    super.showSkip,
  });

  factory OnboardingPageModel.fromJson(Map<String, dynamic> json) =>
      OnboardingPageModel(
        overline: json['overline'] as String,
        title: json['title'] as String,
        description: json['description'] as String,
        imagePath: json['image_path'] as String,
        showSkip: json['show_skip'] as bool? ?? true,
      );

  Map<String, dynamic> toJson() => {
        'overline': overline,
        'title': title,
        'description': description,
        'image_path': imagePath,
        'show_skip': showSkip,
      };
}
