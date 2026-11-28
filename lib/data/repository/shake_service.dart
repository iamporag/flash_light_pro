import 'dart:async';
import 'dart:ui' show PlatformDispatcher;

import 'package:sensors_plus/sensors_plus.dart';

import 'package:flash_light_pro/data/model/shake_detector.dart';
import 'package:flash_light_pro/data/model/shake_sensitivity.dart';

/// Emits one event per deliberate shake. Implementations must only listen to
/// hardware while [start] has been called and the app is in the foreground.
abstract interface class ShakeService {
  Stream<void> get shakes;

  void start({required ShakeSensitivity sensitivity});

  Future<void> stop();

  Future<void> dispose();
}

class SensorShakeService implements ShakeService {
  SensorShakeService();

  final StreamController<void> _controller = StreamController<void>.broadcast();

  StreamSubscription<AccelerometerEvent>? _accelerometerSubscription;
  StreamSubscription<GyroscopeEvent>? _gyroscopeSubscription;
  ShakeDetector? _detector;

  @override
  Stream<void> get shakes => _controller.stream;

  @override
  void start({required ShakeSensitivity sensitivity}) {
    if (_controller.isClosed) return;

    unawaited(_accelerometerSubscription?.cancel());
    unawaited(_gyroscopeSubscription?.cancel());
    _accelerometerSubscription = null;
    _gyroscopeSubscription = null;
    final detector = ShakeDetector(sensitivity: sensitivity);
    _detector = detector;

    // The Android background detector reads the display rotation directly.
    // This fallback can only observe the viewport, so it maps portrait to the
    // X axis and landscape to Y; a wrong sign can only miss a gesture, never
    // add a false positive.
    final views = PlatformDispatcher.instance.views;
    if (views.isNotEmpty) {
      final size = views.first.physicalSize;
      detector.setScreenAxes(useDeviceY: size.width > size.height);
    }

    try {
      _accelerometerSubscription =
          accelerometerEventStream(samplingPeriod: SensorInterval.gameInterval)
              .listen((event) {
                final detected = _detector?.addAccelerometer(
                  event.x,
                  event.y,
                  event.z,
                  event.timestamp,
                );
                if (detected == true && !_controller.isClosed) {
                  _controller.add(null);
                }
              }, onError: (Object _) {});
    } catch (_) {
      // A device without an accelerometer simply never reports a shake.
      _accelerometerSubscription = null;
    }

    try {
      _gyroscopeSubscription =
          gyroscopeEventStream(samplingPeriod: SensorInterval.gameInterval)
              .listen((event) {
                _detector?.addGyroscope(
                  event.x,
                  event.y,
                  event.z,
                  event.timestamp,
                );
              }, onError: (Object _) {});
    } catch (_) {
      // Rotation gates stay disabled when the hardware is absent.
      _gyroscopeSubscription = null;
    }
  }

  @override
  Future<void> stop() async {
    final accelerometer = _accelerometerSubscription;
    final gyroscope = _gyroscopeSubscription;
    _accelerometerSubscription = null;
    _gyroscopeSubscription = null;
    _detector = null;
    await accelerometer?.cancel();
    await gyroscope?.cancel();
  }

  @override
  Future<void> dispose() async {
    await stop();
    if (!_controller.isClosed) {
      await _controller.close();
    }
  }
}