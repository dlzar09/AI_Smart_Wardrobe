import '../entities/outfit_entity.dart';
import '../entities/outfit_request.dart';
import '../repositories/outfit_repository.dart';

/// "3 more ways to wear …".
class GetAlternativesUseCase {
  const GetAlternativesUseCase(this._repository);

  final OutfitRepository _repository;

  List<OutfitEntity> call(OutfitRequest request, {int count = 3}) =>
      _repository.alternatives(request, count: count);
}
