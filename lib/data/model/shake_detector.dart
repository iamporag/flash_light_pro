import 'dart:math' as math;

import 'package:flash_light_pro/data/model/shake_sensitivity.dart';

/// Tunable gates for the deliberate left-to-right torch gesture.
///
/// Sensitivity only moves the two amplitude gates. Stillness, dominance,
/// timing, rotation, and cooldown stay identical so a lower sensitivity can
/// never turn ordinary handling into a torch toggle.
class ShakeThresholds {
  const ShakeThresholds({
    required this.startAccel,
    required this.reversalAccel,
    this.maxPeakAccel = maxPeakAccelDefault,
    this.minHorizontalDominance = minHorizontalDominanceDefault,
    this.minGestureMs = minGestureMsDefault,
    this.maxGestureMs = maxGestureMsDefault,
    this.settleAccel = settleAccelDefault,
    this.settleRotation = settleRotationDefault,
    this.settleMs = settleMsDefault,
    this.cooldownMs = cooldownMsDefault,
    this.maxRotationRate = maxRotationRateDefault,
    this.maxSampleGapMs = maxSampleGapMsDefault,
  });

  static const double maxPeakAccelDefault = 48.0;
  static const double minHorizontalDominanceDefault = 1.6;
  static const int minGestureMsDefault = 90;
  static const int maxGestureMsDefault = 700;
  static const double settleAccelDefault = 1.6;
  static const double settleRotationDefault = 0.9;
  static const int settleMsDefault = 300;
  static const int cooldownMsDefault = 1800;
  static const double maxRotationRateDefault = 12.0;
  static const int maxSampleGapMsDefault = 200;

  final double startAccel;
  final double reversalAccel;
  final double maxPeakAccel;
  final double minHorizontalDominance;
  final int minGestureMs;
  final int maxGestureMs;
  final double settleAccel;
  final double settleRotation;
  final int settleMs;
  final int cooldownMs;
  final double maxRotationRate;
  final int maxSampleGapMs;

  factory ShakeThresholds.forSensitivity(ShakeSensitivity sensitivity) {
    return switch (sensitivity) {
      ShakeSensitivity.low => const ShakeThresholds(
        startAccel: 19.0,
        reversalAccel: 13.0,
      ),
      ShakeSensitivity.medium => const ShakeThresholds(
        startAccel: 16.0,
        reversalAccel: 11.0,
      ),
      ShakeSensitivity.high => const ShakeThresholds(
        startAccel: 13.5,
        reversalAccel: 9.0,
      ),
    };
  }
}

enum ShakeState { settling, ready, primary, cooldown }

enum ShakeRejection {
  reset,
  sensorGap,
  gyroscopeStale,
  peakTooHigh,
  excessiveRotation,
  notHorizontal,
  tooFast,
  timeout,
  axisChanged,
}

/// Deliberate left-to-right shake detector.
///
/// A gesture is accepted only when all of these are true:
/// - the phone was still (linear acceleration and rotation) for [settleMs];
/// - a horizontal peak in the screen's rightward direction reaches the start
///   gate;
/// - the motion is horizontally dominant over every off-axis component;
/// - rotation stays below the rate gate;
/// - an opposite, horizontally dominant peak follows within the gesture
///   window;
/// - the cooldown after the previous toggle has elapsed.
///
/// This mirrors the Android [IntentionalShakeDetector] so the in-app fallback
/// and the background service accept the same gestures.
class ShakeDetector {
  ShakeDetector({
    required ShakeSensitivity sensitivity,
    ShakeThresholds? thresholds,
  }) : thresholds = thresholds ?? ShakeThresholds.forSensitivity(sensitivity);

  static const double _gravityTauMs = 300;
  static const int _gyroStaleMs = 250;
  static const int _rejectionLogIntervalMs = 500;

  final ShakeThresholds thresholds;

  ShakeState _state = ShakeState.settling;
  ShakeRejection? _lastRejection;

  /// Whether gyroscope samples are feeding this detector. Set by
  /// [addGyroscope]; rotation gates are skipped until then.
  bool _gyroscopeAvailable = false;

  int _lastRejectionAtMs = 0;
  int _lastDetectionAtMs = 0;
  int _detectionCount = 0;

  final List<double> _gravity = <double>[0, 0, 0];
  bool _gravityReady = false;
  int _lastSampleMs = 0;
  int _lastGyroMs = 0;
  double _gyroRate = 0;
  int _quietSinceMs = 0;
  int _gestureStartMs = 0;
  int _cooldownStartMs = 0;
  bool _useDeviceY = false;
  double _horizontalSign = 1.0;

  ShakeState get state => _state;
  ShakeRejection? get lastRejection => _lastRejection;
  int get detectionCount => _detectionCount;
  bool get gyroscopeAvailable => _gyroscopeAvailable;

  /// Maps the screen's left-to-right direction onto the sensor axes. The
  /// accelerometer frame never rotates; the display rotation does.
  void setScreenAxes({required bool useDeviceY, double sign = 1.0}) {
    if (useDeviceY == _useDeviceY && sign == _horizontalSign) return;
    _useDeviceY = useDeviceY;
    _horizontalSign = sign;
    _resetInternal(ShakeRejection.axisChanged, _lastSampleMs);
  }

  void addGyroscope(double x, double y, double z, DateTime at) {
    _gyroscopeAvailable = true;
    _gyroRate = math.sqrt(x * x + y * y + z * z);
    _lastGyroMs = _millis(at);
  }

  /// Returns true exactly once per completed gesture.
  bool addAccelerometer(double x, double y, double z, DateTime at) {
    final nowMs = _millis(at);

    if (!_gravityReady) {
      _gravity[0] = x;
      _gravity[1] = y;
      _gravity[2] = z;
      _gravityReady = true;
      _lastSampleMs = nowMs;
      _quietSinceMs = nowMs;
      _state = ShakeState.settling;
      return false;
    }

    final dt = nowMs - _lastSampleMs;
    if (dt <= 0 || dt > thresholds.maxSampleGapMs) {
      _gravity[0] = x;
      _gravity[1] = y;
      _gravity[2] = z;
      _lastSampleMs = nowMs;
      _resetInternal(ShakeRejection.sensorGap, nowMs);
      return false;
    }
    _lastSampleMs = nowMs;

    final alpha = math.exp(-dt / _gravityTauMs);
    _gravity[0] = alpha * _gravity[0] + (1 - alpha) * x;
    _gravity[1] = alpha * _gravity[1] + (1 - alpha) * y;
    _gravity[2] = alpha * _gravity[2] + (1 - alpha) * z;

    final gx = _gravity[0];
    final gy = _gravity[1];
    final gz = _gravity[2];
    final gMag = math.sqrt(gx * gx + gy * gy + gz * gz);
    if (gMag < 1) {
      _resetInternal(ShakeRejection.sensorGap, nowMs);
      return false;
    }

    if (_gyroscopeAvailable && nowMs - _lastGyroMs > _gyroStaleMs) {
      _resetInternal(ShakeRejection.gyroscopeStale, nowMs);
      return false;
    }

    final lx = x - gx;
    final ly = y - gy;
    final lz = z - gz;
    final linearSq = lx * lx + ly * ly + lz * lz;

    final h = (_useDeviceY ? ly : lx) * _horizontalSign;
    final offAxisSq = (linearSq - h * h).clamp(0.0, double.infinity);
    final offAxis = math.sqrt(offAxisSq);
    final horizontalDominant =
        h.abs() >= thresholds.minHorizontalDominance * offAxis;
    final rotation = _gyroscopeAvailable ? _gyroRate : 0.0;
    final quiet =
        linearSq <= thresholds.settleAccel * thresholds.settleAccel &&
        rotation <= thresholds.settleRotation;

    switch (_state) {
      case ShakeState.cooldown:
        if (nowMs - _cooldownStartMs >= thresholds.cooldownMs) {
          _state = ShakeState.settling;
          _quietSinceMs = nowMs;
        }
        return false;

      case ShakeState.settling:
        if (quiet) {
          if (nowMs - _quietSinceMs >= thresholds.settleMs) {
            _state = ShakeState.ready;
          }
        } else {
          _quietSinceMs = nowMs;
        }
        return false;

      case ShakeState.ready:
        if (quiet) return false;

        final primary =
            h >= thresholds.startAccel && h <= thresholds.maxPeakAccel;
        if (primary &&
            horizontalDominant &&
            rotation <= thresholds.maxRotationRate) {
          _state = ShakeState.primary;
          _gestureStartMs = nowMs;
          return false;
        }

        if (h.abs() > thresholds.maxPeakAccel) {
          _resetInternal(ShakeRejection.peakTooHigh, nowMs);
        } else if (h >= thresholds.startAccel &&
            rotation > thresholds.maxRotationRate) {
          _resetInternal(ShakeRejection.excessiveRotation, nowMs);
        } else if (h >= thresholds.startAccel) {
          _resetInternal(ShakeRejection.notHorizontal, nowMs);
        } else {
          _resetInternal(null, nowMs);
        }
        return false;

      case ShakeState.primary:
        final elapsed = nowMs - _gestureStartMs;

        if (h.abs() > thresholds.maxPeakAccel ||
            offAxis > thresholds.maxPeakAccel) {
          _resetInternal(ShakeRejection.peakTooHigh, nowMs);
          return false;
        }
        if (rotation > thresholds.maxRotationRate) {
          _resetInternal(ShakeRejection.excessiveRotation, nowMs);
          return false;
        }

        if (h <= -thresholds.reversalAccel) {
          if (elapsed < thresholds.minGestureMs) {
            _resetInternal(ShakeRejection.tooFast, nowMs);
            return false;
          }
          if (!horizontalDominant) {
            _resetInternal(ShakeRejection.notHorizontal, nowMs);
            return false;
          }

          _state = ShakeState.cooldown;
          _cooldownStartMs = nowMs;
          _quietSinceMs = nowMs;
          _lastDetectionAtMs = nowMs;
          _lastRejection = null;
          _detectionCount++;
          return true;
        }

        if (elapsed > thresholds.maxGestureMs) {
          _resetInternal(ShakeRejection.timeout, nowMs);
        }
        return false;
    }
  }

  int cooldownRemainingMs(DateTime at) {
    if (_state != ShakeState.cooldown) return 0;
    final remaining = thresholds.cooldownMs - (_millis(at) - _cooldownStartMs);
    return math.max(0, remaining);
  }

  void reset() {
    _gravityReady = false;
    _gyroscopeAvailable = false;
    _gyroRate = 0;
    _state = ShakeState.settling;
    _gestureStartMs = 0;
    _cooldownStartMs = 0;
    _quietSinceMs = _lastSampleMs;
    _lastRejection = null;
    _lastRejectionAtMs = 0;
  }

  void _resetInternal(ShakeRejection? reason, int nowMs) {
    _state = ShakeState.settling;
    _gestureStartMs = 0;
    _quietSinceMs = nowMs;
    if (reason == null) return;
    if (reason != _lastRejection ||
        nowMs - _lastRejectionAtMs >= _rejectionLogIntervalMs) {
      _lastRejection = reason;
      _lastRejectionAtMs = nowMs;
    }
  }

  int _millis(DateTime at) => at.microsecondsSinceEpoch ~/ 1000;

  int get lastDetectionAtMs => _lastDetectionAtMs;
}