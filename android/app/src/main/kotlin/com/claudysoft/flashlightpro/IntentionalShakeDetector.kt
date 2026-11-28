package com.claudysoft.flashlightpro

import kotlin.math.abs
import kotlin.math.exp
import kotlin.math.sqrt

/**
 * Tunable gates for the deliberate left-to-right torch gesture.
 *
 * Sensitivity only moves the two amplitude gates. Stillness, dominance,
 * timing, rotation, and cooldown stay identical so a lower sensitivity can
 * never turn ordinary handling into a torch toggle.
 */
data class ShakeThresholds(
    val startAccel: Float,
    val reversalAccel: Float,
    val maxPeakAccel: Float = MAX_PEAK_ACCEL,
    val minHorizontalDominance: Float = MIN_HORIZONTAL_DOMINANCE,
    val minGestureMs: Long = MIN_GESTURE_MS,
    val maxGestureMs: Long = MAX_GESTURE_MS,
    val settleAccel: Float = SETTLE_ACCEL,
    val settleRotation: Float = SETTLE_ROTATION,
    val settleMs: Long = SETTLE_MS,
    val cooldownMs: Long = COOLDOWN_MS,
    val maxRotationRate: Float = MAX_ROTATION_RATE,
    val maxSampleGapMs: Long = MAX_SAMPLE_GAP_MS,
) {
    companion object {
        const val MAX_PEAK_ACCEL = 48f
        const val MIN_HORIZONTAL_DOMINANCE = 1.6f
        const val MIN_GESTURE_MS = 90L
        const val MAX_GESTURE_MS = 700L
        const val SETTLE_ACCEL = 1.6f
        const val SETTLE_ROTATION = 0.9f
        const val SETTLE_MS = 300L
        const val COOLDOWN_MS = 1800L
        const val MAX_ROTATION_RATE = 12f
        const val MAX_SAMPLE_GAP_MS = 200L

        /** Index order matches the Flutter ShakeSensitivity enum. */
        @JvmStatic
        fun forSensitivity(index: Int): ShakeThresholds = when (index) {
            0 -> ShakeThresholds(startAccel = 19f, reversalAccel = 13f)
            2 -> ShakeThresholds(startAccel = 13.5f, reversalAccel = 9f)
            else -> ShakeThresholds(startAccel = 16f, reversalAccel = 11f)
        }
    }
}

/**
 * Deliberate left-to-right shake detector.
 *
 * A gesture is accepted only when all of these are true:
 * - the phone was still (linear acceleration and rotation) for [ShakeThresholds.settleMs];
 * - a horizontal peak in the screen's rightward direction reaches the start gate;
 * - the motion is horizontally dominant over every off-axis component;
 * - rotation stays below the rate gate;
 * - an opposite, horizontally dominant peak follows within the gesture window;
 * - the cooldown after the previous toggle has elapsed.
 *
 * The detector is pure: callers pass accelerometer and gyroscope samples with
 * a monotonic clock. All math is allocation-free after construction.
 */
class IntentionalShakeDetector(
    thresholds: ShakeThresholds = ShakeThresholds.forSensitivity(1),
) {
    enum class State(val wireName: String) {
        SETTLING("settling"),
        READY("ready"),
        PRIMARY("primary"),
        COOLDOWN("cooldown"),
    }

    enum class Rejection(val wireName: String) {
        RESET("reset"),
        SENSOR_GAP("sensor_gap"),
        GYROSCOPE_STALE("gyroscope_stale"),
        PEAK_TOO_HIGH("peak_too_high"),
        EXCESSIVE_ROTATION("excessive_rotation"),
        NOT_HORIZONTAL("not_horizontal"),
        TOO_FAST("too_fast"),
        TIMEOUT("timeout"),
        AXIS_CHANGED("axis_changed"),
    }

    @Volatile
    var thresholds: ShakeThresholds = thresholds
        private set

    var state: State = State.SETTLING
        private set

    var gyroscopeAvailable: Boolean = false

    var lastRejection: Rejection? = null
        private set

    var lastRejectionAtMs: Long = 0L
        private set

    var lastDetectionAtMs: Long = 0L
        private set

    var detectionCount: Int = 0
        private set

    @Volatile
    var lastHorizontal: Float = 0f
        private set

    @Volatile
    var lastOffAxis: Float = 0f
        private set

    @Volatile
    var lastRotation: Float = 0f
        private set

    private val gravity = FloatArray(3)
    private var gravityReady = false
    private var lastSampleMs = 0L
    private var lastGyroMs = 0L
    private var gyroRate = 0f
    private var quietSinceMs = 0L
    private var gestureStartMs = 0L
    private var cooldownStartMs = 0L

    /** 0 = device X, 1 = device Y. Updated from the display rotation. */
    private var horizontalAxis = 0
    private var horizontalSign = 1f

    fun updateThresholds(value: ShakeThresholds) {
        if (value == thresholds) return
        thresholds = value
        reset()
    }

    /**
     * Maps the screen's left-to-right direction onto the device sensor axes.
     * The accelerometer frame never rotates; the display rotation does.
     */
    fun setScreenAxes(useDeviceY: Boolean, sign: Float) {
        val axis = if (useDeviceY) 1 else 0
        if (axis == horizontalAxis && sign == horizontalSign) return
        horizontalAxis = axis
        horizontalSign = sign
        resetInternal(Rejection.AXIS_CHANGED, lastSampleMs)
    }

    fun addGyroscope(x: Float, y: Float, z: Float, nowMs: Long) {
        gyroscopeAvailable = true
        gyroRate = sqrt(x * x + y * y + z * z)
        lastGyroMs = nowMs
    }

    fun addAccelerometer(x: Float, y: Float, z: Float, nowMs: Long): Boolean {
        if (!gravityReady) {
            gravity[0] = x
            gravity[1] = y
            gravity[2] = z
            gravityReady = true
            lastSampleMs = nowMs
            quietSinceMs = nowMs
            state = State.SETTLING
            return false
        }

        val dt = nowMs - lastSampleMs
        if (dt <= 0L || dt > thresholds.maxSampleGapMs) {
            gravity[0] = x
            gravity[1] = y
            gravity[2] = z
            lastSampleMs = nowMs
            resetInternal(Rejection.SENSOR_GAP, nowMs)
            return false
        }
        lastSampleMs = nowMs

        // Time-based low pass: the same time constant at any sample rate.
        val alpha = exp(-dt / GRAVITY_TAU_MS)
        gravity[0] = alpha * gravity[0] + (1f - alpha) * x
        gravity[1] = alpha * gravity[1] + (1f - alpha) * y
        gravity[2] = alpha * gravity[2] + (1f - alpha) * z

        val gx = gravity[0]
        val gy = gravity[1]
        val gz = gravity[2]
        val gMag = sqrt(gx * gx + gy * gy + gz * gz)
        if (gMag < 1f) {
            resetInternal(Rejection.SENSOR_GAP, nowMs)
            return false
        }

        if (gyroscopeAvailable && nowMs - lastGyroMs > GYRO_STALE_MS) {
            resetInternal(Rejection.GYROSCOPE_STALE, nowMs)
            return false
        }

        val lx = x - gx
        val ly = y - gy
        val lz = z - gz
        val linearSq = lx * lx + ly * ly + lz * lz

        val h = (if (horizontalAxis == 0) lx else ly) * horizontalSign
        val offAxisSq = (linearSq - h * h).coerceAtLeast(0f)
        val offAxis = sqrt(offAxisSq)
        val horizontalDominant = abs(h) >= thresholds.minHorizontalDominance * offAxis
        val rotation = if (gyroscopeAvailable) gyroRate else 0f
        lastHorizontal = h
        lastOffAxis = offAxis
        lastRotation = rotation
        val quiet = linearSq <= thresholds.settleAccel * thresholds.settleAccel &&
            rotation <= thresholds.settleRotation

        return when (state) {
            State.COOLDOWN -> {
                if (nowMs - cooldownStartMs >= thresholds.cooldownMs) {
                    state = State.SETTLING
                    quietSinceMs = nowMs
                }
                false
            }

            State.SETTLING -> {
                if (quiet) {
                    if (nowMs - quietSinceMs >= thresholds.settleMs) {
                        state = State.READY
                    }
                } else {
                    quietSinceMs = nowMs
                }
                false
            }

            State.READY -> {
                if (quiet) return false

                val primary = h >= thresholds.startAccel && h <= thresholds.maxPeakAccel
                if (primary && horizontalDominant && rotation <= thresholds.maxRotationRate) {
                    state = State.PRIMARY
                    gestureStartMs = nowMs
                    false
                } else {
                    when {
                        abs(h) > thresholds.maxPeakAccel ->
                            resetInternal(Rejection.PEAK_TOO_HIGH, nowMs)
                        h >= thresholds.startAccel && rotation > thresholds.maxRotationRate ->
                            resetInternal(Rejection.EXCESSIVE_ROTATION, nowMs)
                        h >= thresholds.startAccel ->
                            resetInternal(Rejection.NOT_HORIZONTAL, nowMs)
                        // Any other motion simply ends the stillness window.
                        else -> resetInternal(null, nowMs)
                    }
                    false
                }
            }

            State.PRIMARY -> {
                val elapsed = nowMs - gestureStartMs

                if (abs(h) > thresholds.maxPeakAccel || offAxis > thresholds.maxPeakAccel) {
                    resetInternal(Rejection.PEAK_TOO_HIGH, nowMs)
                    return false
                }
                if (rotation > thresholds.maxRotationRate) {
                    resetInternal(Rejection.EXCESSIVE_ROTATION, nowMs)
                    return false
                }

                if (h <= -thresholds.reversalAccel) {
                    if (elapsed < thresholds.minGestureMs) {
                        resetInternal(Rejection.TOO_FAST, nowMs)
                        return false
                    }
                    if (!horizontalDominant) {
                        resetInternal(Rejection.NOT_HORIZONTAL, nowMs)
                        return false
                    }

                    state = State.COOLDOWN
                    cooldownStartMs = nowMs
                    quietSinceMs = nowMs
                    lastDetectionAtMs = nowMs
                    lastRejection = null
                    detectionCount++
                    return true
                }

                if (elapsed > thresholds.maxGestureMs) {
                    resetInternal(Rejection.TIMEOUT, nowMs)
                }
                false
            }
        }
    }

    fun cooldownRemainingMs(nowMs: Long): Long {
        if (state != State.COOLDOWN) return 0L
        val remaining = thresholds.cooldownMs - (nowMs - cooldownStartMs)
        return remaining.coerceAtLeast(0L)
    }

    fun reset() {
        gravityReady = false
        gyroscopeAvailable = false
        gyroRate = 0f
        state = State.SETTLING
        gestureStartMs = 0L
        cooldownStartMs = 0L
        quietSinceMs = lastSampleMs
        lastRejection = null
        lastRejectionAtMs = 0L
    }

    private fun resetInternal(reason: Rejection?, nowMs: Long) {
        state = State.SETTLING
        gestureStartMs = 0L
        quietSinceMs = nowMs
        if (reason == null) return
        if (reason != lastRejection || nowMs - lastRejectionAtMs >= REJECTION_LOG_INTERVAL_MS) {
            lastRejection = reason
            lastRejectionAtMs = nowMs
        }
    }

    private companion object {
        // Subtracts gravity without eating a 100-400 ms gesture. A longer time
    // constant also keeps a real orientation change visible as motion, which
    // simply delays the next arming.
    const val GRAVITY_TAU_MS = 300f
        const val GYRO_STALE_MS = 250L
        const val REJECTION_LOG_INTERVAL_MS = 500L
    }
}