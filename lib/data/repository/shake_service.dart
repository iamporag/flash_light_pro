import 'dart:async';

/// Emits one event per deliberate shake. Implementations must only listen to
/// hardware while [start] has been called and the app is in the foreground.
abstract interface class ShakeService {
  Stream<void> get shakes;

  void start();

  Future<void> stop();

  Future<void> dispose();
}

class SensorShakeService implements ShakeService {
  SensorShakeService();

  final StreamController<void> _controller = StreamController<void>.broadcast();

  @override
  Stream<void> get shakes => _controller.stream;

  @override
  void start() {
    if (_controller.isClosed) return;
  }

  @override
  Future<void> stop() async {
    _controller.close();
  }

  @override
  Future<void> dispose() async {
    await stop();
    if (!_controller.isClosed) {
      await _controller.close();
    }
  }
}