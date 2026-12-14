import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/occasion.dart';
import '../entities/outfit_request.dart';
import '../repositories/outfit_repository.dart';

/// Loads wardrobe, forecast and preferences into an [OutfitRequest].
class PrepareOutfitRequestUseCase
    extends UseCase<OutfitRequest, PrepareOutfitParams> {
  const PrepareOutfitRequestUseCase(this._repository);

  final OutfitRepository _repository;

  @override
  Future<Either<Failure, OutfitRequest>> call(PrepareOutfitParams params) =>
      _repository.prepare(
        occasion: params.occasion,
        date: params.date,
        evening: params.evening,
        context: params.context,
        dressCode: params.dressCode,
      );
}

class PrepareOutfitParams extends Equatable {
  const PrepareOutfitParams({
    required this.occasion,
    this.date,
    this.evening = false,
    this.context,
    this.dressCode = DressCode.notSure,
  });

  final Occasion occasion;
  final DateTime? date;
  final bool evening;
  final String? context;
  final DressCode dressCode;

  @override
  List<Object?> get props => [occasion, date, evening, context, dressCode];
}
