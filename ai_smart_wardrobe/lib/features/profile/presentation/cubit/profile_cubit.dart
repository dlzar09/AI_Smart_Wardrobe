import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/usecases/usecase.dart';
import '../../../auth/domain/entities/user_entity.dart';
import '../../../auth/domain/usecases/get_current_user_usecase.dart';
import '../../../auth/domain/usecases/sign_out_usecase.dart';
import '../../../favorites/domain/entities/saved_outfit_entity.dart';
import '../../../favorites/domain/usecases/watch_outfit_history_usecase.dart';
import '../../../favorites/domain/usecases/watch_saved_outfits_usecase.dart';
import '../../../planner/domain/entities/event_entity.dart';
import '../../../planner/domain/usecases/watch_events_usecase.dart';
import '../../../setup/domain/usecases/get_style_preferences_usecase.dart';
import '../../../wardrobe/domain/entities/clothing_colors.dart';
import '../../../wardrobe/domain/entities/clothing_item_entity.dart';
import '../../../wardrobe/domain/usecases/watch_wardrobe_items_usecase.dart';

part 'profile_state.dart';

/// 08 · 03 Profile: account card, stats, style DNA and settings links.
class ProfileCubit extends Cubit<ProfileState> {
  ProfileCubit({
    required GetCurrentUserUseCase getCurrentUser,
    required SignOutUseCase signOut,
    required GetStylePreferencesUseCase getStylePreferences,
    required WatchWardrobeItemsUseCase watchWardrobe,
    required WatchSavedOutfitsUseCase watchSaved,
    required WatchOutfitHistoryUseCase watchHistory,
    required WatchEventsUseCase watchEvents,
  })  : _getCurrentUser = getCurrentUser,
        _signOut = signOut,
        _getStylePreferences = getStylePreferences,
        _watchWardrobe = watchWardrobe,
        _watchSaved = watchSaved,
        _watchHistory = watchHistory,
        _watchEvents = watchEvents,
        super(const ProfileState());

  final GetCurrentUserUseCase _getCurrentUser;
  final SignOutUseCase _signOut;
  final GetStylePreferencesUseCase _getStylePreferences;
  final WatchWardrobeItemsUseCase _watchWardrobe;
  final WatchSavedOutfitsUseCase _watchSaved;
  final WatchOutfitHistoryUseCase _watchHistory;
  final WatchEventsUseCase _watchEvents;

  final _subs = <StreamSubscription<Object?>>[];
  int _worn = 0;
  int _planned = 0;

  Future<void> load() async {
    await refreshUser();
    _subs
      ..add(_watchWardrobe().listen(_onWardrobe))
      ..add(
        _watchSaved().listen(
          (List<SavedOutfitEntity> s) => emit(state.copyWith(saved: s.length)),
        ),
      )
      ..add(
        _watchHistory().listen((List<HistoryEntryEntity> h) {
          _worn = h.where((e) => e.status == HistoryStatus.worn).length;
          emit(state.copyWith(outfits: _worn + _planned));
        }),
      )
      ..add(
        _watchEvents().listen((List<EventEntity> events) {
          _planned = events.where((e) => e.isPlanned).length;
          emit(state.copyWith(outfits: _worn + _planned));
        }),
      );
  }

  /// Re-reads the account and style choices (after editing them).
  Future<void> refreshUser() async {
    final user = (await _getCurrentUser(const NoParams())).fold((_) => null, (u) => u);
    final prefs =
        (await _getStylePreferences(const NoParams())).fold((_) => null, (p) => p);
    emit(
      state.copyWith(
        user: user,
        styleNames: [
          for (final id in prefs?.styleIds ?? const <String>[])
            id[0].toUpperCase() + id.substring(1),
        ],
      ),
    );
  }

  void _onWardrobe(List<ClothingItemEntity> items) {
    // Colors weighted by how often each piece is worn.
    final weights = <String, int>{};
    for (final i in items) {
      final c = i.colorName;
      if (c == null) continue;
      weights[c] = (weights[c] ?? 0) + 1 + i.timesWorn;
    }
    final colors = (weights.entries.toList()..sort((a, b) => b.value.compareTo(a.value)))
        .take(6)
        .map((e) => ClothingColors.palette[e.key])
        .whereType<int>()
        .toList();

    const neutrals = {
      'Black', 'White', 'Ivory', 'Beige', 'Camel', 'Tan', 'Brown', 'Charcoal',
      'Grey', 'Navy', 'Indigo',
    };
    final tags = <String>[];
    if (items.isNotEmpty &&
        items.where((i) => neutrals.contains(i.colorName)).length / items.length >=
            0.6) {
      tags.add('Tonal dressing');
    }
    if (items.any((i) =>
        i.subcategory == 'Earrings' || i.name.toLowerCase().contains('gold'))) {
      tags.add('Gold jewelry');
    }
    if (items.any((i) => i.subcategory == 'Blazer' || i.subcategory == 'Trousers')) {
      tags.add('Relaxed tailoring');
    }
    if (items.where((i) => i.fabric == 'Leather').length >= 3) {
      tags.add('Leather accents');
    }
    final shoes = items.where((i) => i.category == ClothingCategory.shoes).toList()
      ..sort((a, b) => b.timesWorn.compareTo(a.timesWorn));
    if (shoes.isNotEmpty && shoes.first.subcategory == 'Sneakers') {
      tags.add('Easy sneakers');
    }

    emit(state.copyWith(pieces: items.length, dnaColors: colors, dnaTags: tags));
  }

  Future<void> signOut() async {
    await _signOut(const NoParams());
    emit(state.copyWith(signedOut: true));
  }

  @override
  Future<void> close() async {
    for (final s in _subs) {
      await s.cancel();
    }
    return super.close();
  }
}
