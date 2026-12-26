import 'dart:async';

class FakeState<T> {
  FakeState(this._value);

  T _value;
  final _changes = StreamController<T>.broadcast();
  Future<void> Function()? onCancel;

  T get value => _value;
  bool get hasListener => _changes.hasListener;

  Stream<T> get stream => Stream<T>.multi((events) {
    events.add(_value);
    final subscription = _changes.stream.listen(
      events.add,
      onError: events.addError,
      onDone: events.close,
    );
    events.onPause = subscription.pause;
    events.onResume = subscription.resume;
    events.onCancel = () async {
      await subscription.cancel();
      final callback = onCancel;
      if (callback != null) await callback();
    };
  }, isBroadcast: true);

  void update(T value) {
    if (_value == value) return;
    _value = value;
    _changes.add(value);
  }

  void addError(Object error, StackTrace stackTrace) {
    _changes.addError(error, stackTrace);
  }

  Future<void> close() => _changes.close();
}
