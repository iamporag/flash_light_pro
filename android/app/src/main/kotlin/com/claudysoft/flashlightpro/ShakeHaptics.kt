package com.claudysoft.flashlightpro

import android.Manifest
import android.content.Context
import android.content.pm.PackageManager
import android.os.Build
import android.os.VibrationEffect
import android.os.Vibrator
import android.os.VibratorManager

/**
 * Distinct confirmation for a completed gesture. It runs only after the torch
 * result is known, so rejected gestures and failed toggles stay silent.
 */
internal object ShakeHaptics {
    private const val ON_DURATION_MS = 30L
    private val OFF_TIMINGS = longArrayOf(0L, 16L, 80L, 16L)
    // -1 is VibrationEffect.DEFAULT_AMPLITUDE; kept literal so this object can
    // initialize on Android 7 devices where VibrationEffect does not exist.
    private val OFF_AMPLITUDES = intArrayOf(0, -1, 0, -1)

    fun play(context: Context, turnedOn: Boolean): Boolean {
        if (!TorchPreferences.shakeHapticsEnabled(context)) {
            record("disabled_by_setting")
            return false
        }
        if (context.checkSelfPermission(Manifest.permission.VIBRATE) !=
            PackageManager.PERMISSION_GRANTED
        ) {
            record("permission_missing")
            return false
        }

        val vibrator = vibrator(context)
        if (vibrator == null || !vibrator.hasVibrator()) {
            record("no_hardware")
            return false
        }

        return try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                val effect = if (turnedOn) {
                    VibrationEffect.createOneShot(
                        ON_DURATION_MS,
                        VibrationEffect.DEFAULT_AMPLITUDE,
                    )
                } else {
                    VibrationEffect.createWaveform(OFF_TIMINGS, OFF_AMPLITUDES, -1)
                }
                vibrator.vibrate(effect)
            } else {
                @Suppress("DEPRECATION")
                if (turnedOn) {
                    vibrator.vibrate(ON_DURATION_MS)
                } else {
                    vibrator.vibrate(OFF_TIMINGS, -1)
                }
            }
            record(if (turnedOn) "played_on" else "played_off")
            true
        } catch (failure: Exception) {
            record("failed:${failure.javaClass.simpleName}")
            false
        }
    }

    private fun vibrator(context: Context): Vibrator? {
        return if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            context.getSystemService(VibratorManager::class.java)?.defaultVibrator
        } else {
            @Suppress("DEPRECATION")
            context.getSystemService(Vibrator::class.java)
        }
    }

    private fun record(result: String) {
        ShakeDiagnostics.lastHapticResult = result
        ShakeDiagnostics.d { "haptic result=$result" }
    }
}