part of 'onboarding_cubit.dart';

enum OnboardingStatus { loading, ready, completed }

class OnboardingState extends Equatable {
  const OnboardingState({
    this.status = OnboardingStatus.loading,
    this.pages = const [],
    this.currentIndex = 0,
  });

  final OnboardingStatus status;
  final List<OnboardingPageEntity> pages;
  final int currentIndex;

  bool get isLastPage => pages.isNotEmpty && currentIndex == pages.length - 1;

  OnboardingState copyWith({
    OnboardingStatus? status,
    List<OnboardingPageEntity>? pages,
    int? currentIndex,
  }) =>
      OnboardingState(
        status: status ?? this.status,
        pages: pages ?? this.pages,
        currentIndex: currentIndex ?? this.currentIndex,
      );

  @override
  List<Object?> get props => [status, pages, currentIndex];
}
