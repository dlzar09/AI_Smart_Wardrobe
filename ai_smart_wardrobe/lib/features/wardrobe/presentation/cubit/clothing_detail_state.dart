part of 'clothing_detail_cubit.dart';

enum ClothingDetailStatus { loading, ready, missing, deleted }

class ClothingDetailState extends Equatable {
  const ClothingDetailState({
    this.status = ClothingDetailStatus.loading,
    this.item,
    this.pairings = const [],
    this.message,
  });

  final ClothingDetailStatus status;
  final ClothingItemEntity? item;
  final List<ClothingItemEntity> pairings;
  final String? message;

  ClothingDetailState copyWith({
    ClothingDetailStatus? status,
    String? message,
  }) =>
      ClothingDetailState(
        status: status ?? this.status,
        item: item,
        pairings: pairings,
        message: message,
      );

  @override
  List<Object?> get props => [status, item, pairings, message];
}
