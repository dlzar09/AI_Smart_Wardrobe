import '../../../wardrobe/domain/entities/clothing_item_entity.dart';

const _tagFormality = {
  'Sport': 1.0,
  'Casual': 2.0,
  'Travel': 2.0,
  'Work': 3.6,
  'Date night': 3.6,
  'Party': 4.0,
  'Formal': 4.6,
  'Wedding': 4.6,
};

const _typeFormality = {
  'Heels': 4.2, 'Loafers': 3.6, 'Boots': 2.8, 'Sneakers': 1.8,
  'Blazer': 4.0, 'Trousers': 3.5, 'Jeans': 2.0, 'T-shirt': 1.8,
  'Shirt': 3.6, 'Slip dress': 4.5, 'Wrap dress': 3.8, 'Midi skirt': 3.6,
  'Long coat': 3.5, 'Trench coat': 3.4, 'Biker jacket': 2.8,
};

/// How dressy a piece is, 1 (gym) to 5 (black tie): the average of its
/// occasion tags, or a default for its type.
double itemFormality(ClothingItemEntity item) {
  final tags =
      item.occasions.map((o) => _tagFormality[o]).whereType<double>().toList();
  if (tags.isNotEmpty) return tags.reduce((a, b) => a + b) / tags.length;
  return _typeFormality[item.subcategory] ?? 2.5;
}
