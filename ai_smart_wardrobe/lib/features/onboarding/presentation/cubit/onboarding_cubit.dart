import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/usecases/usecase.dart';
import '../../domain/entities/onboarding_page_entity.dart';
import '../../domain/usecases/complete_onboarding_usecase.dart';
import '../../domain/usecases/get_onboarding_pages_usecase.dart';

part 'onboarding_state.dart';

class OnboardingCubit extends Cubit<OnboardingState> {
  OnboardingCubit({
    required GetOnboardingPagesUseCase getPages,
    required CompleteOnboardingUseCase completeOnboarding,
  })  : _getPages = getPages,
        _completeOnboarding = completeOnboarding,
        super(const OnboardingState());

  final GetOnboardingPagesUseCase _getPages;
  final CompleteOnboardingUseCase _completeOnboarding;

  Future<void> loadPages() async {
    final result = await _getPages(const NoParams());
    result.fold(
      // Pages are bundled, so a failure here means the onboarding is skipped.
      (_) => emit(state.copyWith(status: OnboardingStatus.completed)),
      (pages) =>
          emit(state.copyWith(status: OnboardingStatus.ready, pages: pages)),
    );
  }

  void pageChanged(int index) => emit(state.copyWith(currentIndex: index));

  /// Marks onboarding as seen (Skip or Get started). Navigation continues even
  /// if saving fails; the user simply sees the stories again next launch.
  Future<void> finish() async {
    await _completeOnboarding(const NoParams());
    emit(state.copyWith(status: OnboardingStatus.completed));
  }
}
