package com.claudysoft.flashlightpro

import android.content.Context
import android.content.pm.ApplicationInfo
import android.util.Log

/**
 * Debug-only diagnostics for the intentional shake gesture. Release builds
 * never write these logs because the debuggable flag is part of the gate.
 */
internal object ShakeDiagnostics {
    private const val TAG = "ShakeGesture"

    @Volatile
    private var enabled = false

    @Volatile
    var listening = false

    @Volatile
    var accelerometerRegistered = false

    @Volatile
    var gyroscopeRegistered = false

    @Volatile
    var gyroscopeAvailable = false

    @Volatile
    var screenRotation = 0

    @Volatile
    var state: String = IntentionalShakeDetector.State.SETTLING.wireName

    @Volatile
    var lastRejection: String? = null

    @Volatile
    var lastRejectionAtMs = 0L

    @Volatile
    var detectionCount = 0

    @Volatile
    var lastDetectionAtMs = 0L

    @Volatile
    var cooldownRemainingMs = 0L

    @Volatile
    var lastToggleResult: String? = null

    @Volatile
    var lastHapticResult: String? = null

    fun configure(context: Context, requested: Boolean) {
        val debuggable =
            (context.applicationInfo.flags and ApplicationInfo.FLAG_DEBUGGABLE) != 0
        enabled = debuggable && requested
    }

    val debugEnabled: Boolean get() = enabled

    fun d(message: () -> String) {
        if (enabled) Log.d(TAG, message())
    }

    fun snapshot(): Map<String, Any?> = mapOf(
        "debug" to enabled,
        "listening" to listening,
        "accelerometerRegistered" to accelerometerRegistered,
        "gyroscopeRegistered" to gyroscopeRegistered,
        "gyroscopeAvailable" to gyroscopeAvailable,
        "screenRotation" to screenRotation,
        "state" to state,
        "lastRejection" to lastRejection,
        "lastRejectionAtMs" to lastRejectionAtMs,
        "detectionCount" to detectionCount,
        "lastDetectionAtMs" to lastDetectionAtMs,
        "cooldownRemainingMs" to cooldownRemainingMs,
        "lastToggleResult" to lastToggleResult,
        "lastHapticResult" to lastHapticResult,
    )
}