import 'dart:math' as math;

import 'package:flash_light_pro/data/model/shake_detector.dart';
import 'package:flash_light_pro/data/model/shake_sensitivity.dart';
import 'package:flutter_test/flutter_test.dart';

const double _g = 9.80665;
const int _step = 20;
final DateTime _start = DateTime(2026, 1, 1, 12);

DateTime _at(int ms) => _start.add(Duration(milliseconds: ms));

double _zero(int _) => 0;
double _gravity(int _) => _g;

ShakeDetector detector({ShakeSensitivity sensitivity = ShakeSensitivity.medium}) {
  return ShakeDetector(sensitivity: sensitivity);
}

/// Feeds flat-on-a-table rest samples and returns the next timestamp.
int rest(ShakeDetector d, int fromMs, int durationMs) {
  var t = fromMs;
  while (t <= fromMs + durationMs) {
    d.addAccelerometer(0, 0, _g, _at(t));
    t += _step;
  }
  return t;
}

/// Feeds rest samples while a zero-rate gyroscope sample is available.
int restWithGyro(ShakeDetector d, int fromMs, int durationMs) {
  var t = fromMs;
  while (t <= fromMs + durationMs) {
    d.addGyroscope(0, 0, 0, _at(t));
    d.addAccelerometer(0, 0, _g, _at(t));
    t += _step;
  }
  return t;
}

/// A strong +X leg followed by an opposite leg. Returns true when the detector
/// fires during the reversal.
bool gesture(ShakeDetector d, int fromMs, {double amplitude = 20, int legMs = 120}) {
  var t = fromMs;
  var detected = false;
  final samples = legMs ~/ _step;
  for (var i = 0; i < samples; i++) {
    if (d.addAccelerometer(amplitude, 0, _g, _at(t))) detected = true;
    t += _step;
  }
  for (var i = 0; i < samples; i++) {
    if (d.addAccelerometer(-amplitude, 0, _g, _at(t))) detected = true;
    t += _step;
  }
  return detected;
}

int feed(
  ShakeDetector d,
  int fromMs,
  int count, {
  required double Function(int) x,
  double Function(int)? y,
  double Function(int)? z,
}) {
  var t = fromMs;
  for (var i = 0; i < count; i++) {
    d.addAccelerometer(x(i), (y ?? _zero)(i), (z ?? _gravity)(i), _at(t));
    t += _step;
  }
  return t;
}

void main() {
  group('ShakeDetector', () {
    test('a deliberate left to right gesture is detected exactly once', () {
      final subject = detector();
      var t = rest(subject, 0, 400);
      t = rest(subject, t, 20);

      var detections = 0;
      const samples = 6;
      for (var i = 0; i < samples; i++) {
        if (subject.addAccelerometer(20, 0, _g, _at(t))) detections++;
        t += _step;
      }
      for (var i = 0; i < samples; i++) {
        if (subject.addAccelerometer(-20, 0, _g, _at(t))) detections++;
        t += _step;
      }

      expect(detections, 1);
      expect(subject.detectionCount, 1);
      expect(subject.state, ShakeState.cooldown);
    });

    test('walking never arms or fires', () {
      final subject = detector();
      rest(subject, 0, 400);
      const start = 420;
      var t = start;
      for (var i = 0; i < 300; i++) {
        final seconds = i * _step / 1000.0;
        final x = 4.0 * math.sin(2 * math.pi * 2.0 * seconds);
        final z = _g + 2.5 * math.sin(2 * math.pi * 4.0 * seconds);
        expect(subject.addAccelerometer(x, 0, z, _at(t)), isFalse);
        t += _step;
      }
      expect(subject.detectionCount, 0);
    });

    test('picking the phone up from a table does not fire', () {
      final subject = detector();
      var t = rest(subject, 0, 400);

      for (var i = 0; i < 20; i++) {
        final fraction = i / 19.0;
        expect(
          subject.addAccelerometer(
            1.0 * fraction,
            _g * fraction,
            _g * (1 - fraction),
            _at(t),
          ),
          isFalse,
        );
        t += _step;
      }
      t = rest(subject, t, 500);
      expect(subject.detectionCount, 0);
    });

    test('placing the phone on a table does not fire', () {
      final subject = detector();
      var t = rest(subject, 0, 400);

      for (var i = 0; i < 4; i++) {
        expect(subject.addAccelerometer(0, 0, _g + 40, _at(t)), isFalse);
        t += _step;
      }
      for (var i = 0; i < 4; i++) {
        expect(subject.addAccelerometer(0, 0, _g - 40, _at(t)), isFalse);
        t += _step;
      }
      t = rest(subject, t, 400);
      expect(subject.detectionCount, 0);
    });

    test('a small casual shake stays below the gate', () {
      final subject = detector();
      rest(subject, 0, 400);
      const start = 420;
      var t = start;
      for (var i = 0; i < 150; i++) {
        final seconds = i * _step / 1000.0;
        final x = 9.0 * math.sin(2 * math.pi * 4.0 * seconds);
        expect(subject.addAccelerometer(x, 0, _g, _at(t)), isFalse);
        t += _step;
      }
      expect(subject.detectionCount, 0);
    });

    test('vertical shaking never fires', () {
      final subject = detector();
      rest(subject, 0, 400);
      const start = 420;
      var t = start;
      for (var i = 0; i < 150; i++) {
        final seconds = i * _step / 1000.0;
        final z = _g + 20.0 * math.sin(2 * math.pi * 5.0 * seconds);
        expect(subject.addAccelerometer(0, 0, z, _at(t)), isFalse);
        t += _step;
      }
      expect(subject.detectionCount, 0);
    });

    test('irregular hand movement never fires', () {
      final subject = detector();
      rest(subject, 0, 400);
      const values = <double>[6, -9, 4, 10, -7, 3, 8, -11];
      var t = 420;
      for (var i = 0; i < 240; i++) {
        final x = values[i % values.length];
        final y = values[(i + 3) % values.length];
        final z = _g + values[(i + 5) % values.length];
        expect(subject.addAccelerometer(x, y, z, _at(t)), isFalse);
        t += _step;
      }
      expect(subject.detectionCount, 0);
    });

    test('device vibration buzz does not fire', () {
      final subject = detector();
      rest(subject, 0, 400);
      const start = 420;
      var t = start;
      for (var i = 0; i < 250; i++) {
        final x = i.isEven ? 5.0 : -5.0;
        expect(subject.addAccelerometer(x, 0, _g, _at(t)), isFalse);
        t += _step;
      }
      expect(subject.detectionCount, 0);
    });

    test('right to left first movement is not a gesture', () {
      final subject = detector();
      rest(subject, 0, 400);
      var clock = 420;

      var detected = false;
      for (var i = 0; i < 6; i++) {
        if (subject.addAccelerometer(-20, 0, _g, _at(clock))) detected = true;
        clock += _step;
      }
      for (var i = 0; i < 6; i++) {
        if (subject.addAccelerometer(20, 0, _g, _at(clock))) detected = true;
        clock += _step;
      }

      expect(detected, isFalse);
      expect(subject.detectionCount, 0);
    });

    test('a missing reversal times out without firing', () {
      final subject = detector();
      var t = rest(subject, 0, 400);
      t = feed(subject, t, 6, x: (_) => 20);
      t = rest(subject, t, 900);

      expect(subject.detectionCount, 0);
      expect(subject.lastRejection, ShakeRejection.timeout);
    });

    test('a reversal that is too quick is rejected', () {
      final subject = detector();
      var t = rest(subject, 0, 400);

      subject.addAccelerometer(20, 0, _g, _at(t));
      t += _step;
      expect(subject.addAccelerometer(-20, 0, _g, _at(t + 20)), isFalse);
      expect(subject.detectionCount, 0);
      expect(subject.lastRejection, ShakeRejection.tooFast);
    });

    test('a sensor spike above the maximum peak is rejected', () {
      final subject = detector();
      var t = rest(subject, 0, 400);
      expect(subject.addAccelerometer(60, 0, _g, _at(t)), isFalse);
      t += _step;
      expect(subject.addAccelerometer(-60, 0, _g, _at(t)), isFalse);
      expect(subject.detectionCount, 0);
      expect(subject.lastRejection, ShakeRejection.peakTooHigh);
    });

    test('a reversal dominated by another axis is rejected', () {
      final subject = detector();
      var t = rest(subject, 0, 400);
      t = feed(subject, t, 6, x: (_) => 20);

      expect(subject.addAccelerometer(-12, 25, _g, _at(t)), isFalse);
      expect(subject.detectionCount, 0);
      expect(subject.lastRejection, ShakeRejection.notHorizontal);
    });

    test('excessive rotation during the primary peak is rejected', () {
      final subject = detector();
      var t = restWithGyro(subject, 0, 400);

      subject.addGyroscope(0, 0, 15, _at(t));
      expect(subject.addAccelerometer(20, 0, _g, _at(t)), isFalse);
      t += _step;
      subject.addGyroscope(0, 0, 15, _at(t));
      expect(subject.addAccelerometer(-20, 0, _g, _at(t)), isFalse);

      expect(subject.detectionCount, 0);
      expect(subject.lastRejection, ShakeRejection.excessiveRotation);
    });

    test('a stale gyroscope prevents detection', () {
      final subject = detector();
      var t = restWithGyro(subject, 0, 400);

      // Accelerometer keeps flowing but rotation stops reporting.
      var detected = false;
      for (var i = 0; i < 40; i++) {
        if (subject.addAccelerometer(0, 0, _g, _at(t))) detected = true;
        t += _step;
      }
      expect(subject.lastRejection, ShakeRejection.gyroscopeStale);
      expect(detected, isFalse);
      expect(subject.detectionCount, 0);
    });

    test('movement during cooldown cannot toggle twice', () {
      final subject = detector();
      var t = rest(subject, 0, 400);
      expect(gesture(subject, t), isTrue);
      expect(subject.cooldownRemainingMs(_at(t)), greaterThan(0));

      // Immediately try again; still inside the cooldown window.
      final secondStart = t + 40;
      expect(gesture(subject, secondStart), isFalse);

      // Wait out the cooldown, settle, then a fresh gesture works.
      t = rest(subject, secondStart + 200, 2400);
      expect(gesture(subject, t), isTrue);
      expect(subject.detectionCount, 2);
    });

    test('landscape maps the gesture to the device Y axis', () {
      final subject = detector();
      subject.setScreenAxes(useDeviceY: true, sign: 1);
      rest(subject, 0, 400);

      var t = 420;
      var detected = false;
      for (var i = 0; i < 6; i++) {
        if (subject.addAccelerometer(0, 20, _g, _at(t))) detected = true;
        t += _step;
      }
      for (var i = 0; i < 6; i++) {
        if (subject.addAccelerometer(0, -20, _g, _at(t))) detected = true;
        t += _step;
      }

      expect(detected, isTrue);
    });

    test('portrait gesture is ignored while the screen is landscape', () {
      final subject = detector();
      subject.setScreenAxes(useDeviceY: true, sign: 1);
      rest(subject, 0, 400);

      var t = 420;
      var detected = false;
      for (var i = 0; i < 6; i++) {
        if (subject.addAccelerometer(20, 0, _g, _at(t))) detected = true;
        t += _step;
      }
      for (var i = 0; i < 6; i++) {
        if (subject.addAccelerometer(-20, 0, _g, _at(t))) detected = true;
        t += _step;
      }

      expect(detected, isFalse);
    });

    test('rotated 180 degrees flips the expected direction', () {
      final subject = detector();
      subject.setScreenAxes(useDeviceY: false, sign: -1);
      rest(subject, 0, 400);

      var t = 420;
      var detected = false;
      for (var i = 0; i < 6; i++) {
        if (subject.addAccelerometer(-20, 0, _g, _at(t))) detected = true;
        t += _step;
      }
      for (var i = 0; i < 6; i++) {
        if (subject.addAccelerometer(20, 0, _g, _at(t))) detected = true;
        t += _step;
      }

      expect(detected, isTrue);
    });

    test('high sensitivity accepts a lighter deliberate gesture than medium', () {
      final high = detector(sensitivity: ShakeSensitivity.high);
      final medium = detector(sensitivity: ShakeSensitivity.medium);
      final low = detector(sensitivity: ShakeSensitivity.low);

      final highRest = rest(high, 0, 400);
      final mediumRest = rest(medium, 0, 400);
      final lowRest = rest(low, 0, 400);

      expect(gesture(high, highRest, amplitude: 16), isTrue);
      expect(gesture(medium, mediumRest, amplitude: 16), isFalse);
      expect(gesture(low, lowRest, amplitude: 16), isFalse);
    });

    test('sensitivity presets keep every false positive gate shared', () {
      final low = ShakeThresholds.forSensitivity(ShakeSensitivity.low);
      final medium = ShakeThresholds.forSensitivity(ShakeSensitivity.medium);
      final high = ShakeThresholds.forSensitivity(ShakeSensitivity.high);

      expect(low.startAccel, greaterThan(medium.startAccel));
      expect(medium.startAccel, greaterThan(high.startAccel));
      expect(low.reversalAccel, greaterThan(medium.reversalAccel));
      expect(medium.reversalAccel, greaterThan(high.reversalAccel));

      expect(low.settleMs, high.settleMs);
      expect(low.cooldownMs, high.cooldownMs);
      expect(low.minHorizontalDominance, high.minHorizontalDominance);
      expect(low.maxRotationRate, high.maxRotationRate);
      expect(low.maxPeakAccel, high.maxPeakAccel);
    });

    test('a sensor gap resets the gesture', () {
      final subject = detector();
      final t = rest(subject, 0, 400);

      // Longer than the maximum sample gap, then a fresh primary peak.
      final resumed = subject.addAccelerometer(20, 0, _g, _at(t + 1000));
      expect(resumed, isFalse);
      expect(subject.lastRejection, ShakeRejection.sensorGap);
    });

    test('reset disarms a partially completed gesture', () {
      final subject = detector();
      var t = rest(subject, 0, 400);
      t = feed(subject, t, 6, x: (_) => 20);

      subject.reset();
      expect(subject.addAccelerometer(-20, 0, _g, _at(t)), isFalse);
      expect(subject.detectionCount, 0);
    });
  });
}