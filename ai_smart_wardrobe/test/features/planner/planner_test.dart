import 'package:ai_smart_wardrobe/core/di/injection_container.dart';
import 'package:ai_smart_wardrobe/features/outfits/domain/entities/occasion.dart';
import 'package:ai_smart_wardrobe/features/planner/presentation/cubit/create_event_cubit.dart';
import 'package:ai_smart_wardrobe/features/planner/presentation/cubit/event_detail_cubit.dart';
import 'package:ai_smart_wardrobe/features/planner/presentation/cubit/planner_cubit.dart';
import 'package:flutter/material.dart' show TimeOfDay;
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/test_app.dart';

void main() {
  setUp(() => startTestApp(sampleWardrobe: true));

  test('create an event, get an outfit, plan it, see it on the calendar',
      () async {
    final day = DateTime.now().add(const Duration(days: 2));
    final create = sl<CreateEventCubit>(param1: day)
      ..nameChanged('Gallery opening')
      ..occasionChanged(Occasion.party)
      ..timesChanged(const TimeOfDay(hour: 19, minute: 30), null);
    await create.save();
    final id = create.state.savedId;
    expect(id, isNotNull);
    await create.close();

    final detail = sl<EventDetailCubit>(param1: id!)..load();
    await settle();
    await settle();
    expect(detail.state.status, EventDetailStatus.ready);
    final outfit = detail.state.outfit!;
    expect(outfit.occasion, Occasion.party);
    await detail.selectOutfit();
    await settle();
    expect(detail.state.status, EventDetailStatus.planned);
    await detail.close();

    final planner = sl<PlannerCubit>()..load();
    await settle();
    final event = planner.state.events.single;
    expect(event.isPlanned, isTrue);
    expect(event.isEvening, isTrue);
    expect(event.outfit!.id, outfit.id);

    await planner.unplan(event.id);
    await settle();
    expect(planner.state.events.single.isPlanned, isFalse);
    await planner.close();
  });
}
