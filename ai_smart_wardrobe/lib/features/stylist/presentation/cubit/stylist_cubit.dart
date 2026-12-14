import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/usecases/usecase.dart';
import '../../../auth/domain/usecases/get_current_user_usecase.dart';
import '../../../planner/domain/entities/event_entity.dart';
import '../../../planner/domain/usecases/watch_events_usecase.dart';
import '../../../wardrobe/domain/entities/clothing_item_entity.dart';
import '../../../wardrobe/domain/usecases/watch_wardrobe_items_usecase.dart';
import '../../../weather/domain/entities/weather_entity.dart';
import '../../../weather/domain/usecases/get_weather_usecase.dart';
import '../../domain/entities/conversation_entity.dart';
import '../../domain/usecases/send_message_usecase.dart';
import '../../domain/usecases/watch_conversations_usecase.dart';

class StylistState extends Equatable {
  const StylistState({
    this.conversationId,
    this.conversations = const [],
    this.pendingText,
    this.thinking = false,
    this.thinkingLine = '',
    this.firstName,
    this.weather,
    this.pieces = 0,
    this.eventsThisWeek = 0,
    this.message,
  });

  /// `null` = the "new chat" screen.
  final String? conversationId;
  final List<ConversationEntity> conversations;

  /// The user's message while the stylist is thinking.
  final String? pendingText;
  final bool thinking;
  final String thinkingLine;
  final String? firstName;
  final WeatherEntity? weather;
  final int pieces;
  final int eventsThisWeek;
  final String? message;

  ConversationEntity? get conversation =>
      conversations.where((c) => c.id == conversationId).firstOrNull;

  bool get isNewChat => conversationId == null && pendingText == null;

  StylistState copyWith({
    String? Function()? conversationId,
    List<ConversationEntity>? conversations,
    String? Function()? pendingText,
    bool? thinking,
    String? thinkingLine,
    String? firstName,
    WeatherEntity? weather,
    int? pieces,
    int? eventsThisWeek,
    String? Function()? message,
  }) =>
      StylistState(
        conversationId:
            conversationId != null ? conversationId() : this.conversationId,
        conversations: conversations ?? this.conversations,
        pendingText: pendingText != null ? pendingText() : this.pendingText,
        thinking: thinking ?? this.thinking,
        thinkingLine: thinkingLine ?? this.thinkingLine,
        firstName: firstName ?? this.firstName,
        weather: weather ?? this.weather,
        pieces: pieces ?? this.pieces,
        eventsThisWeek: eventsThisWeek ?? this.eventsThisWeek,
        message: message != null ? message() : this.message,
      );

  @override
  List<Object?> get props => [
        conversationId,
        conversations,
        pendingText,
        thinking,
        thinkingLine,
        firstName,
        weather,
        pieces,
        eventsThisWeek,
        message,
      ];
}

/// 06 · AI Stylist Chat (new chat, conversation, thinking, history).
class StylistCubit extends Cubit<StylistState> {
  StylistCubit({
    required SendMessageUseCase sendMessage,
    required WatchConversationsUseCase watchConversations,
    required GetWeatherUseCase getWeather,
    required WatchWardrobeItemsUseCase watchWardrobe,
    required WatchEventsUseCase watchEvents,
    required GetCurrentUserUseCase getCurrentUser,
    this.minimumThinking = const Duration(milliseconds: 1200),
  })  : _send = sendMessage,
        _watchConversations = watchConversations,
        _getWeather = getWeather,
        _watchWardrobe = watchWardrobe,
        _watchEvents = watchEvents,
        _getCurrentUser = getCurrentUser,
        super(const StylistState());

  final SendMessageUseCase _send;
  final WatchConversationsUseCase _watchConversations;
  final GetWeatherUseCase _getWeather;
  final WatchWardrobeItemsUseCase _watchWardrobe;
  final WatchEventsUseCase _watchEvents;
  final GetCurrentUserUseCase _getCurrentUser;

  /// The typing indicator stays at least this long so replies feel natural.
  final Duration minimumThinking;

  final _subs = <StreamSubscription<Object?>>[];

  Future<void> load() async {
    _subs
      ..add(
        _watchConversations().listen(
          (c) => emit(state.copyWith(conversations: c)),
        ),
      )
      ..add(
        _watchWardrobe().listen(
          (List<ClothingItemEntity> items) =>
              emit(state.copyWith(pieces: items.length)),
        ),
      )
      ..add(
        _watchEvents().listen((List<EventEntity> events) {
          final now = DateTime.now();
          final weekEnd = DateTime(now.year, now.month, now.day)
              .add(Duration(days: 8 - now.weekday));
          emit(
            state.copyWith(
              eventsThisWeek: events
                  .where((e) => !e.start.isBefore(now) && e.start.isBefore(weekEnd))
                  .length,
            ),
          );
        }),
      );
    final user = (await _getCurrentUser(const NoParams())).fold((_) => null, (u) => u);
    final weather = (await _getWeather(null)).fold((_) => null, (w) => w);
    emit(state.copyWith(firstName: user?.firstName, weather: weather));
  }

  Future<void> send(String text) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty || state.thinking) return;
    emit(
      state.copyWith(
        pendingText: () => trimmed,
        thinking: true,
        thinkingLine: thinkingLineFor(trimmed),
      ),
    );
    final pending = _send(
      SendMessageParams(conversationId: state.conversationId, text: trimmed),
    );
    await Future.wait([pending, Future<void>.delayed(minimumThinking)]);
    final result = await pending;
    if (isClosed) return;
    result.fold(
      (failure) => emit(
        state.copyWith(
          thinking: false,
          pendingText: () => null,
          message: () => failure.message,
        ),
      ),
      (conversation) {
        final others = state.conversations.where((x) => x.id != conversation.id);
        emit(
          state.copyWith(
            conversationId: () => conversation.id,
            conversations: [conversation, ...others],
            thinking: false,
            pendingText: () => null,
          ),
        );
      },
    );
  }

  void newChat() => emit(state.copyWith(conversationId: () => null));

  void open(String conversationId) =>
      emit(state.copyWith(conversationId: () => conversationId));

  void clearMessage() => emit(state.copyWith(message: () => null));

  @override
  Future<void> close() async {
    for (final s in _subs) {
      await s.cancel();
    }
    return super.close();
  }
}
