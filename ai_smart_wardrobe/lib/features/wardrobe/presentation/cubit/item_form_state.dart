part of 'item_form_cubit.dart';

/// What the form is for; changes the header, title and button label.
enum ItemFormMode {
  /// 08 · Wardrobe — Edit Item.
  edit,

  /// 11 · Add — Enter Manually.
  manual,

  /// "Edit details" from the AI review screen (new, AI-tagged item).
  review,
}

enum ItemFormStatus { loading, editing, saving, saved, failure }

class ItemFormState extends Equatable {
  const ItemFormState({
    required this.mode,
    this.status = ItemFormStatus.loading,
    this.original,
    this.name = '',
    this.category,
    this.colorName,
    this.seasons = const {},
    this.occasions = const {},
    this.brand = '',
    this.imagePath = '',
    this.savedId,
    this.message,
  });

  final ItemFormMode mode;
  final ItemFormStatus status;

  /// The item being edited (or the AI draft); `null` for manual entry.
  final ClothingItemEntity? original;
  final String name;
  final ClothingCategory? category;
  final String? colorName;
  final Set<Season> seasons;
  final Set<String> occasions;
  final String brand;
  final String imagePath;
  final String? savedId;
  final String? message;

  static const occasionOptions = [
    'Casual',
    'Work',
    'Date night',
    'Travel',
    'Formal',
    'Party',
    'Sport',
  ];

  bool get canSave =>
      name.trim().isNotEmpty &&
      category != null &&
      status != ItemFormStatus.saving;

  ItemFormState copyWith({
    ItemFormStatus? status,
    ClothingItemEntity? original,
    String? name,
    ClothingCategory? category,
    String? Function()? colorName,
    Set<Season>? seasons,
    Set<String>? occasions,
    String? brand,
    String? imagePath,
    String? savedId,
    String? Function()? message,
  }) =>
      ItemFormState(
        mode: mode,
        status: status ?? this.status,
        original: original ?? this.original,
        name: name ?? this.name,
        category: category ?? this.category,
        colorName: colorName != null ? colorName() : this.colorName,
        seasons: seasons ?? this.seasons,
        occasions: occasions ?? this.occasions,
        brand: brand ?? this.brand,
        imagePath: imagePath ?? this.imagePath,
        savedId: savedId ?? this.savedId,
        message: message != null ? message() : this.message,
      );

  @override
  List<Object?> get props => [
        mode,
        status,
        original,
        name,
        category,
        colorName,
        seasons,
        occasions,
        brand,
        imagePath,
        savedId,
        message,
      ];
}
