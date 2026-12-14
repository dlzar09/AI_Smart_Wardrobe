import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../../outfits/domain/entities/occasion.dart';
import '../../../outfits/domain/entities/outfit_entity.dart';
import '../../../wardrobe/domain/entities/clothing_item_entity.dart';
import '../../../wardrobe/domain/usecases/watch_wardrobe_items_usecase.dart';
import '../../domain/entities/saved_outfit_entity.dart';
import '../../domain/usecases/mark_outfit_worn_usecase.dart';
import '../../domain/usecases/record_suggestion_usecase.dart';
import '../../domain/usecases/remove_saved_outfit_usecase.dart';
import '../../domain/usecases/watch_outfit_history_usecase.dart';
import '../../domain/usecases/watch_saved_outfits_usecase.dart';

enum LibraryTab { saved, history, worn }

/// Filter chips on Favorites, grouping occasions the way people talk.
enum SavedFilter {
  all('All', {}),
  dateNight('Date night', {Occasion.dateNight}),
  work('Work', {Occasion.businessMeeting}),
  casual('Casual', {Occasion.casualOuting, Occasion.everyday, Occasion.university}),
  events('Events', {Occasion.wedding, Occasion.party, Occasion.dinner}),
  other('Other', {Occasion.somethingElse});

  const SavedFilter(this.label, this.occasions);

  final String label;
  final Set<Occasion> occasions;

  bool matches(OutfitEntity o) => this == all || occasions.contains(o.occasion);
}

class FavoritesState extends Equatable {
  const FavoritesState({
    this.tab = LibraryTab.saved,
    this.saved = const [],
    this.history = const [],
    this.wardrobe = const [],
    this.filter = SavedFilter.all,
    this.query = '',
    this.searching = false,
    this.message,
  });

  final LibraryTab tab;
  final List<SavedOutfitEntity> saved;
  final List<HistoryEntryEntity> history;
  final List<ClothingItemEntity> wardrobe;
  final SavedFilter filter;
  final String query;
  final bool searching;
  final String? message;

  List<SavedOutfitEntity> get visibleSaved {
    final q = query.trim().toLowerCase();
    return saved
        .where((s) => filter.matches(s.outfit))
        .where((s) => q.isEmpty || s.outfit.title.toLowerCase().contains(q))
        .toList();
  }

  /// Filter chips that have at least one saved look.
  List<SavedFilter> get filters => [
        SavedFilter.all,
        for (final f in SavedFilter.values.skip(1))
          if (saved.any((s) => f.matches(s.outfit))) f,
      ];

  /// Worn outfits, most worn first (deduplicated by outfit).
  List<(OutfitEntity, int)> get worn {
    final counts = <String, (OutfitEntity, int)>{};
    for (final h in history.where((h) => h.status == HistoryStatus.worn)) {
      final prev = counts[h.outfit.id];
      counts[h.outfit.id] = (h.outfit, (prev?.$2 ?? 0) + 1);
    }
    return counts.values.toList()..sort((a, b) => b.$2.compareTo(a.$2));
  }

  /// "November so far": outfits worn, pieces used, most-worn piece.
  ({String month, int outfits, int piecesUsed, int pieces, String topPiece})
      get monthStats {
    final now = DateTime.now();
    final thisMonth = history.where(
      (h) =>
          h.status == HistoryStatus.worn &&
          h.date.year == now.year &&
          h.date.month == now.month,
    );
    final used = {for (final h in thisMonth) ...h.outfit.items.map((i) => i.id)};
    final top = ([...wardrobe]..sort((a, b) => b.timesWorn.compareTo(a.timesWorn)))
        .firstOrNull;
    return (
      month: DateFormat('MMMM').format(now),
      outfits: thisMonth.length,
      piecesUsed: used.length,
      pieces: wardrobe.length,
      topPiece: top == null
          ? '—'
          : '${top.timesWorn}× ${('${top.colorName ?? ''} ${top.subcategory ?? top.category.label}').trim().toLowerCase()}',
    );
  }

  FavoritesState copyWith({
    LibraryTab? tab,
    List<SavedOutfitEntity>? saved,
    List<HistoryEntryEntity>? history,
    List<ClothingItemEntity>? wardrobe,
    SavedFilter? filter,
    String? query,
    bool? searching,
    String? Function()? message,
  }) =>
      FavoritesState(
        tab: tab ?? this.tab,
        saved: saved ?? this.saved,
        history: history ?? this.history,
        wardrobe: wardrobe ?? this.wardrobe,
        filter: filter ?? this.filter,
        query: query ?? this.query,
        searching: searching ?? this.searching,
        message: message != null ? message() : this.message,
      );

  @override
  List<Object?> get props =>
      [tab, saved, history, wardrobe, filter, query, searching, message];
}

/// 08 · 01 Favorites — Saved Outfits, 02 History & Worn.
class FavoritesCubit extends Cubit<FavoritesState> {
  FavoritesCubit({
    required WatchSavedOutfitsUseCase watchSaved,
    required WatchOutfitHistoryUseCase watchHistory,
    required WatchWardrobeItemsUseCase watchWardrobe,
    required RemoveSavedOutfitUseCase removeSaved,
    required MarkOutfitWornUseCase markWorn,
    LibraryTab initialTab = LibraryTab.saved,
  })  : _watchSaved = watchSaved,
        _watchHistory = watchHistory,
        _watchWardrobe = watchWardrobe,
        _remove = removeSaved,
        _markWorn = markWorn,
        super(FavoritesState(tab: initialTab));

  final WatchSavedOutfitsUseCase _watchSaved;
  final WatchOutfitHistoryUseCase _watchHistory;
  final WatchWardrobeItemsUseCase _watchWardrobe;
  final RemoveSavedOutfitUseCase _remove;
  final MarkOutfitWornUseCase _markWorn;
  final _subs = <StreamSubscription<Object?>>[];

  void load() {
    _subs
      ..add(_watchSaved().listen((s) => emit(state.copyWith(saved: s))))
      ..add(_watchHistory().listen((h) => emit(state.copyWith(history: h))))
      ..add(_watchWardrobe().listen((w) => emit(state.copyWith(wardrobe: w))));
  }

  void setTab(LibraryTab tab) => emit(state.copyWith(tab: tab));

  void setFilter(SavedFilter filter) => emit(state.copyWith(filter: filter));

  void toggleSearch() =>
      emit(state.copyWith(searching: !state.searching, query: ''));

  void search(String query) => emit(state.copyWith(query: query));

  Future<void> remove(OutfitEntity outfit) async {
    final result = await _remove(outfit.id);
    result.fold((f) => emit(state.copyWith(message: () => f.message)), (_) {});
  }

  Future<void> wearToday(OutfitEntity outfit) async {
    final result = await _markWorn(
      OutfitLogParams(outfit: outfit, context: outfit.label),
    );
    result.fold(
      (f) => emit(state.copyWith(message: () => f.message)),
      (_) => emit(state.copyWith(message: () => 'Logged “${outfit.title}” as worn today.')),
    );
  }

  void clearMessage() => emit(state.copyWith(message: () => null));

  @override
  Future<void> close() async {
    for (final s in _subs) {
      await s.cancel();
    }
    return super.close();
  }
}
