part of 'add_item_cubit.dart';

enum AddItemStatus { idle, analysing, ready, saving, saved, failure }

class AddItemState extends Equatable {
  const AddItemState({
    this.status = AddItemStatus.idle,
    this.imagePath,
    this.completedSteps = 0,
    this.progress = 0,
    this.detected,
    this.draft,
    this.savedId,
    this.message,
  });

  /// The four checks shown on "Analysing your piece…".
  static const steps = [
    'Preparing your photo',
    'Detecting category & fabric',
    'Reading colors & pattern',
    'Matching with your style profile',
  ];

  final AddItemStatus status;
  final String? imagePath;

  /// How many of [steps] are done (0–4).
  final int completedSteps;

  /// 0–1 for the progress bar.
  final double progress;
  final DetectedAttributesEntity? detected;

  /// The item that will be saved; the review screen edits its name.
  final ClothingItemEntity? draft;
  final String? savedId;
  final String? message;

  AddItemState copyWith({
    AddItemStatus? status,
    String? imagePath,
    int? completedSteps,
    double? progress,
    DetectedAttributesEntity? detected,
    ClothingItemEntity? draft,
    String? savedId,
    String? Function()? message,
  }) =>
      AddItemState(
        status: status ?? this.status,
        imagePath: imagePath ?? this.imagePath,
        completedSteps: completedSteps ?? this.completedSteps,
        progress: progress ?? this.progress,
        detected: detected ?? this.detected,
        draft: draft ?? this.draft,
        savedId: savedId ?? this.savedId,
        message: message != null ? message() : this.message,
      );

  @override
  List<Object?> get props => [
        status,
        imagePath,
        completedSteps,
        progress,
        detected,
        draft,
        savedId,
        message,
      ];
}
