import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/constants/app_assets.dart';
import '../../../../core/constants/storage_keys.dart';
import '../../../../core/error/exceptions.dart';
import '../../domain/entities/clothing_colors.dart';
import '../../domain/entities/clothing_item_entity.dart';
import '../models/clothing_item_model.dart';

/// Stores the wardrobe on the device. Swap for a remote source once a backend
/// exists; the repository contract stays the same.
abstract class WardrobeLocalDataSource {
  List<ClothingItemModel> getItems();

  Future<void> saveItems(List<ClothingItemModel> items);

  /// Example pieces built from the design's photography.
  List<ClothingItemModel> sampleItems();
}

class WardrobeLocalDataSourceImpl implements WardrobeLocalDataSource {
  WardrobeLocalDataSourceImpl(this._prefs);

  final SharedPreferences _prefs;

  @override
  List<ClothingItemModel> getItems() {
    final raw = _prefs.getString(StorageKeys.wardrobeItems);
    if (raw == null) return [];
    try {
      return [
        for (final json in jsonDecode(raw) as List)
          ClothingItemModel.fromJson(json as Map<String, dynamic>),
      ];
    } on Object {
      throw const CacheException('Could not read your wardrobe.');
    }
  }

  @override
  Future<void> saveItems(List<ClothingItemModel> items) async {
    final saved = await _prefs.setString(
      StorageKeys.wardrobeItems,
      jsonEncode([for (final item in items) item.toJson()]),
    );
    if (!saved) throw const CacheException('Could not save your wardrobe.');
  }

  @override
  List<ClothingItemModel> sampleItems() {
    final now = DateTime.now();
    var index = 0;

    ClothingItemModel item(
      String name,
      ClothingCategory category,
      String image, {
      required String subcategory,
      required String color,
      required String fabric,
      String pattern = 'Solid',
      List<Season> seasons = Season.values,
      List<String> occasions = const ['Casual'],
      int worn = 0,
      int? lastWornDaysAgo,
      double? price,
      bool favorite = false,
    }) {
      index++;
      return ClothingItemModel(
        id: 'sample-$index',
        name: name,
        category: category,
        imagePath: image,
        addedAt: now.subtract(Duration(days: index * 9)),
        subcategory: subcategory,
        colorName: color,
        colorArgb: ClothingColors.palette[color],
        fabric: fabric,
        pattern: pattern,
        seasons: seasons,
        occasions: occasions,
        timesWorn: worn,
        lastWorn: lastWornDaysAgo == null
            ? null
            : now.subtract(Duration(days: lastWornDaysAgo)),
        price: price,
        isFavorite: favorite,
        aiTagged: true,
      );
    }

    const coldMonths = [Season.autumn, Season.winter];
    const warmMonths = [Season.spring, Season.summer];

    return [
      item('Camel Wool Long Overcoat', ClothingCategory.outerwear,
          AppAssets.coatCamel,
          subcategory: 'Long coat', color: 'Camel', fabric: 'Wool',
          seasons: coldMonths, occasions: const ['Work', 'Casual'],
          worn: 9, lastWornDaysAgo: 3, price: 320, favorite: true),
      item('Camel Cashmere Crewneck', ClothingCategory.knitwear,
          AppAssets.knitCamel,
          subcategory: 'Sweater', color: 'Camel', fabric: 'Cashmere blend',
          seasons: coldMonths, occasions: const ['Casual', 'Work'],
          worn: 12, lastWornDaysAgo: 12, price: 114),
      item('Navy Breton Stripe Long-Sleeve Top', ClothingCategory.tops,
          AppAssets.topBreton,
          subcategory: 'Long-sleeve top', color: 'Navy', fabric: 'Cotton',
          pattern: 'Striped', seasons: const [Season.spring, Season.autumn],
          worn: 15, lastWornDaysAgo: 6, price: 65),
      item('Dark Indigo Straight-Leg Jeans', ClothingCategory.bottoms,
          AppAssets.jeansIndigo,
          subcategory: 'Jeans', color: 'Indigo', fabric: 'Denim',
          worn: 22, lastWornDaysAgo: 2, price: 120),
      item('Minimal White Leather Sneakers', ClothingCategory.shoes,
          AppAssets.sneakersWhite,
          subcategory: 'Sneakers', color: 'White', fabric: 'Leather',
          seasons: const [Season.spring, Season.summer, Season.autumn],
          worn: 30, lastWornDaysAgo: 1, price: 140),
      item('Tan Leather Crossbody Bag', ClothingCategory.accessories,
          AppAssets.bagTan,
          subcategory: 'Bag', color: 'Tan', fabric: 'Leather',
          occasions: const ['Casual', 'Work', 'Date night'],
          worn: 18, lastWornDaysAgo: 4, price: 180),
      item('Brown Leather Strap Watch', ClothingCategory.accessories,
          AppAssets.watchGold,
          subcategory: 'Watch', color: 'Brown', fabric: 'Leather',
          occasions: const ['Casual', 'Work'], worn: 25, lastWornDaysAgo: 1),
      item('Black Strappy Mid-Heel Sandals', ClothingCategory.shoes,
          AppAssets.heelsBlack,
          subcategory: 'Heels', color: 'Black', fabric: 'Leather',
          seasons: warmMonths, occasions: const ['Date night', 'Party'],
          worn: 4, lastWornDaysAgo: 40, price: 150),
      item('Charcoal Tailored Trousers', ClothingCategory.bottoms,
          AppAssets.trousersCharcoal,
          subcategory: 'Trousers', color: 'Charcoal', fabric: 'Wool blend',
          seasons: coldMonths, occasions: const ['Work'],
          worn: 10, lastWornDaysAgo: 8, price: 95),
      item('Oatmeal Linen Blazer', ClothingCategory.outerwear,
          AppAssets.styleBusiness,
          subcategory: 'Blazer', color: 'Beige', fabric: 'Linen',
          seasons: warmMonths, occasions: const ['Work'],
          worn: 6, lastWornDaysAgo: 70, price: 210),
      item('Emerald Satin Slip Dress', ClothingCategory.dresses,
          AppAssets.styleEvening,
          subcategory: 'Slip dress', color: 'Emerald', fabric: 'Satin',
          occasions: const ['Date night', 'Party', 'Wedding'],
          worn: 2, lastWornDaysAgo: 95, price: 190),
      item('White Cotton Tee', ClothingCategory.tops, AppAssets.styleMinimal,
          subcategory: 'T-shirt', color: 'White', fabric: 'Cotton',
          worn: 28, lastWornDaysAgo: 5, price: 30),
      item('Beige Trench Coat', ClothingCategory.outerwear,
          AppAssets.styleClassic,
          subcategory: 'Trench coat', color: 'Beige', fabric: 'Cotton',
          seasons: const [Season.spring, Season.autumn],
          occasions: const ['Work', 'Casual'], worn: 11, lastWornDaysAgo: 9,
          price: 260),
      item('Ivory Floral Midi Dress', ClothingCategory.dresses,
          AppAssets.styleRomantic,
          subcategory: 'Midi dress', color: 'Ivory', fabric: 'Cotton',
          pattern: 'Floral', seasons: warmMonths,
          occasions: const ['Casual', 'Date night'], worn: 3,
          lastWornDaysAgo: 80, price: 85),
      item('Black Leather Biker Jacket', ClothingCategory.outerwear,
          AppAssets.styleEdgy,
          subcategory: 'Biker jacket', color: 'Black', fabric: 'Leather',
          seasons: const [Season.spring, Season.autumn],
          occasions: const ['Casual', 'Date night'], worn: 14,
          lastWornDaysAgo: 21, price: 290),
      item('Ivory Silk Relaxed Shirt', ClothingCategory.tops,
          AppAssets.shirtSilkIvory,
          subcategory: 'Shirt', color: 'Ivory', fabric: 'Silk',
          occasions: const ['Work', 'Date night'], worn: 8,
          lastWornDaysAgo: 14, price: 130),
      item('Black Rib-Knit Square-Neck Top', ClothingCategory.tops,
          AppAssets.topBlackKnit,
          subcategory: 'Knit top', color: 'Black', fabric: 'Rib knit',
          seasons: coldMonths, occasions: const ['Date night', 'Work'],
          worn: 9, lastWornDaysAgo: 10, price: 55),
      item('Black Satin Bias-Cut Midi Skirt', ClothingCategory.bottoms,
          AppAssets.skirtSatinBlack,
          subcategory: 'Midi skirt', color: 'Black', fabric: 'Satin',
          seasons: coldMonths, occasions: const ['Date night', 'Party'],
          worn: 5, lastWornDaysAgo: 30, price: 89),
      item('Sand Wide-Leg Trousers', ClothingCategory.bottoms,
          AppAssets.trousersSand,
          subcategory: 'Trousers', color: 'Beige', fabric: 'Linen blend',
          seasons: warmMonths, occasions: const ['Work', 'Casual'],
          worn: 7, lastWornDaysAgo: 65, price: 79),
      item('Black Leather Penny Loafers', ClothingCategory.shoes,
          AppAssets.loafersBlack,
          subcategory: 'Loafers', color: 'Black', fabric: 'Leather',
          occasions: const ['Work'], worn: 16, lastWornDaysAgo: 7,
          price: 160),
      item('Tan Suede Chelsea Boots', ClothingCategory.shoes,
          AppAssets.bootsTan,
          subcategory: 'Boots', color: 'Tan', fabric: 'Suede',
          seasons: coldMonths, worn: 12, lastWornDaysAgo: 11, price: 175),
      item('Black Wrap Midi Dress', ClothingCategory.dresses,
          AppAssets.dressBlackWrap,
          subcategory: 'Wrap dress', color: 'Black', fabric: 'Crepe',
          occasions: const ['Date night', 'Work', 'Party'], worn: 6,
          lastWornDaysAgo: 25, price: 140),
      item('Black Leather Belt', ClothingCategory.accessories,
          AppAssets.beltBlack,
          subcategory: 'Belt', color: 'Black', fabric: 'Leather',
          occasions: const ['Work', 'Casual'], worn: 20,
          lastWornDaysAgo: 6, price: 45),
      item('Gold Hoop Earrings', ClothingCategory.accessories,
          AppAssets.earringsGold,
          subcategory: 'Earrings', color: 'Camel', fabric: 'Metal',
          occasions: const ['Date night', 'Party', 'Work'], worn: 10,
          lastWornDaysAgo: 12, price: 60),
      item('Tortoiseshell Sunglasses', ClothingCategory.accessories,
          AppAssets.sunglassesTortoise,
          subcategory: 'Sunglasses', color: 'Brown', fabric: 'Acetate',
          seasons: warmMonths, worn: 4, lastWornDaysAgo: 90, price: 120),
    ];
  }
}
