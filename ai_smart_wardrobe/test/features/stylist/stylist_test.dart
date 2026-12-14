import 'package:ai_smart_wardrobe/core/di/injection_container.dart';
import 'package:ai_smart_wardrobe/features/favorites/domain/usecases/watch_saved_outfits_usecase.dart';
import 'package:ai_smart_wardrobe/features/stylist/domain/entities/conversation_entity.dart';
import 'package:ai_smart_wardrobe/features/stylist/presentation/cubit/stylist_cubit.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/test_app.dart';

void main() {
  late StylistCubit cubit;

  setUp(() async {
    await startTestApp(sampleWardrobe: true);
    cubit = StylistCubit(
      sendMessage: sl(),
      watchConversations: sl(),
      getWeather: sl(),
      watchWardrobe: sl(),
      watchEvents: sl(),
      getCurrentUser: sl(),
      minimumThinking: Duration.zero,
    );
    await cubit.load();
    await settle();
  });

  tearDown(() => cubit.close());

  test('asks for an outfit, then follows up in the same conversation',
      () async {
    expect(cubit.state.isNewChat, isTrue);
    await cubit.send('What should I wear on a date tonight?');
    await settle();

    final chat = cubit.state.conversation!;
    expect(chat.messages.first.role, MessageRole.user);
    final reply = chat.messages.last;
    expect(reply.role, MessageRole.stylist);
    expect(reply.outfit, isNotNull);

    await cubit.send('Save it');
    await settle();
    expect(cubit.state.conversation!.id, chat.id);
    final saved = await sl<WatchSavedOutfitsUseCase>()().first;
    expect(saved.single.outfit.id, reply.outfit!.id);

    await cubit.send('Make it warmer');
    await settle();
    expect(cubit.state.conversation!.messages.last.outfit, isNotNull);
    expect(cubit.state.conversations, hasLength(1));
  });

  test('a new chat starts a second conversation in history', () async {
    await cubit.send('What should I wear to work tomorrow?');
    await settle();
    cubit.newChat();
    await cubit.send('What am I missing in my wardrobe?');
    await settle();
    expect(cubit.state.conversations, hasLength(2));
  });
}
