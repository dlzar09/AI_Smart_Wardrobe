import 'dart:async';

/// Emits [build] with the latest value of [source] every time [source]
/// emits or [changes] fires (used to re-hydrate stored outfits whenever the
/// wardrobe or the stored records change).
Stream<R> combineWithChanges<S, R>(
  Stream<S> source,
  Stream<void> changes,
  R Function(S latest) build,
) {
  late StreamController<R> controller;
  StreamSubscription<S>? sourceSub;
  StreamSubscription<void>? changeSub;
  S? latest;
  var hasLatest = false;

  controller = StreamController<R>(
    onListen: () {
      sourceSub = source.listen((value) {
        latest = value;
        hasLatest = true;
        controller.add(build(value));
      }, onError: controller.addError);
      changeSub = changes.listen((_) {
        if (hasLatest) controller.add(build(latest as S));
      });
    },
    onCancel: () async {
      await sourceSub?.cancel();
      await changeSub?.cancel();
    },
  );
  return controller.stream;
}
