import 'dart:async';

import 'package:dartz/dartz.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/utils/combine_streams.dart';
import '../../../outfits/data/models/outfit_model.dart';
import '../../../wardrobe/domain/entities/clothing_item_entity.dart';
import '../../../wardrobe/domain/repositories/wardrobe_repository.dart';
import '../../domain/entities/conversation_entity.dart';
import '../../domain/repositories/stylist_repository.dart';
import '../datasources/stylist_engine.dart';
import '../datasources/stylist_local_datasource.dart';

class StylistRepositoryImpl implements StylistRepository {
  StylistRepositoryImpl({
    required StylistLocalDataSource local,
    required StylistEngine engine,
    required WardrobeRepository wardrobe,
  })  : _local = local,
        _engine = engine,
        _wardrobe = wardrobe;

  final StylistLocalDataSource _local;
  final StylistEngine _engine;
  final WardrobeRepository _wardrobe;
  final _changes = StreamController<void>.broadcast();

  @override
  Stream<List<ConversationEntity>> watchConversations() => combineWithChanges(
        _wardrobe.watchItems(),
        _changes.stream,
        (items) {
          final byId = {for (final i in items) i.id: i};
          List<Map<String, dynamic>> records;
          try {
            records = _local.read();
          } on CacheException {
            records = const [];
          }
          return [for (final r in records) _hydrate(r, byId)]
            ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
        },
      );

  @override
  Future<Either<Failure, ConversationEntity>> send({
    String? conversationId,
    required String text,
  }) async {
    try {
      final records = _local.read();
      final now = DateTime.now();
      var record = records.where((r) => r['id'] == conversationId).firstOrNull;
      if (record == null) {
        record = {
          'id': 'chat-${now.microsecondsSinceEpoch}',
          'title': text.length > 32 ? '${text.substring(0, 32)}…' : text,
          'updated_at': now.toIso8601String(),
          'messages': <Map<String, dynamic>>[],
        };
        records.add(record);
      }
      final messages = (record['messages'] as List).cast<Map<String, dynamic>>();
      final first = messages.isEmpty;
      messages.add({
        'id': 'm-${now.microsecondsSinceEpoch}',
        'role': MessageRole.user.name,
        'text': text,
        'sent_at': now.toIso8601String(),
      });

      final items = (await _wardrobe.getItems()).getOrElse(() => const []);
      final byId = {for (final i in items) i.id: i};
      final lastStylist = messages.reversed
          .where((m) => m['role'] == MessageRole.stylist.name)
          .firstOrNull;
      final lastOutfitJson = messages.reversed
          .where((m) => m['outfit'] != null)
          .firstOrNull?['outfit'] as Map<String, dynamic>?;

      final reply = await _engine.reply(
        text,
        memory: lastStylist?['memory'] as Map<String, dynamic>?,
        lastOutfit: lastOutfitJson == null
            ? null
            : OutfitModel.fromJson(lastOutfitJson, byId),
      );
      messages.add({
        'id': 'm-${DateTime.now().microsecondsSinceEpoch}',
        'role': MessageRole.stylist.name,
        'text': reply.text,
        'sent_at': DateTime.now().toIso8601String(),
        'outfit': reply.outfit == null ? null : OutfitModel.toJson(reply.outfit!),
        'quick_replies': reply.quickReplies,
        'memory': reply.memory,
      });
      if (first && reply.title != null) record['title'] = reply.title;
      record['updated_at'] = DateTime.now().toIso8601String();

      await _local.write(records);
      _changes.add(null);
      return Right(_hydrate(record, byId));
    } on CacheException catch (e) {
      return Left(CacheFailure(e.message));
    }
  }

  ConversationEntity _hydrate(
    Map<String, dynamic> r,
    Map<String, ClothingItemEntity> byId,
  ) =>
      ConversationEntity(
        id: r['id'] as String,
        title: r['title'] as String,
        updatedAt: DateTime.parse(r['updated_at'] as String),
        messages: [
          for (final m in (r['messages'] as List).cast<Map<String, dynamic>>())
            MessageEntity(
              id: m['id'] as String,
              role: MessageRole.values.byName(m['role'] as String),
              text: m['text'] as String,
              sentAt: DateTime.parse(m['sent_at'] as String),
              outfit: m['outfit'] == null
                  ? null
                  : OutfitModel.fromJson(m['outfit'] as Map<String, dynamic>, byId),
              quickReplies:
                  List<String>.from(m['quick_replies'] as List? ?? const []),
            ),
        ],
      );
}
