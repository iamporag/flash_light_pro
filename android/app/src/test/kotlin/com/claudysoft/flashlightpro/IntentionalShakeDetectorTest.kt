package com.claudysoft.flashlightpro

import kotlin.math.PI
import kotlin.math.sin
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNotNull
import org.junit.Assert.assertTrue
import org.junit.Test

class IntentionalShakeDetectorTest {
    private val g = 9.80665f
    private val step = 20L

    private fun detector(sensitivity: Int = 1) =
        IntentionalShakeDetector(ShakeThresholds.forSensitivity(sensitivity))

    /** Feeds flat-on-a-table rest samples and returns the next timestamp. */
    private fun IntentionalShakeDetector.rest(
        fromMs: Long,
        durationMs: Long,
    ): Long {
        var t = fromMs
        while (t <= fromMs + durationMs) {
            addAccelerometer(0f, 0f, g, t)
            t += step
        }
        return t
    }

    /** Feeds rest samples while a zero-rate gyroscope sample is available. */
    private fun IntentionalShakeDetector.restWithGyro(
        fromMs: Long,
        durationMs: Long,
    ): Long {
        var t = fromMs
        while (t <= fromMs + durationMs) {
            addGyroscope(0f, 0f, 0f, t)
            addAccelerometer(0f, 0f, g, t)
            t += step
        }
        return t
    }

    /**
     * A strong +X leg followed by an opposite leg. Returns true when the
     * detector fires during the reversal.
     */
    private fun IntentionalShakeDetector.gesture(
        fromMs: Long,
        amplitude: Float = 20f,
        legMs: Long = 120,
    ): Boolean {
        var t = fromMs
        var detected = false
        val samples = (legMs / step).toInt()
        repeat(samples) {
            if (addAccelerometer(amplitude, 0f, g, t)) detected = true
            t += step
        }
        repeat(samples) {
            if (addAccelerometer(-amplitude, 0f, g, t)) detected = true
            t += step
        }
        return detected
    }

    private fun IntentionalShakeDetector.feed(
        fromMs: Long,
        count: Int,
        x: (Int) -> Float,
        y: (Int) -> Float = { 0f },
        z: (Int) -> Float = { g },
    ): Long {
        var t = fromMs
        repeat(count) { index ->
            addAccelerometer(x(index), y(index), z(index), t)
            t += step
        }
        return t
    }

    @Test
    fun `a deliberate left to right gesture is detected exactly once`() {
        val subject = detector()
        var t = subject.rest(0, 400)
        t = subject.rest(t, 20)

        var detections = 0
        val samples = 6
        repeat(samples) {
            if (subject.addAccelerometer(20f, 0f, g, t)) detections++
            t += step
        }
        repeat(samples) {
            if (subject.addAccelerometer(-20f, 0f, g, t)) detections++
            t += step
        }

        assertEquals(1, detections)
        assertEquals(1, subject.detectionCount)
        assertEquals(IntentionalShakeDetector.State.COOLDOWN, subject.state)
    }

    @Test
    fun `walking never arms or fires`() {
        val subject = detector()
        subject.rest(0, 400)
        val start = 420L
        val samples = 300
        var t = start
        repeat(samples) { index ->
            val seconds = index * step / 1000.0
            val x = (4.0 * sin(2 * PI * 2.0 * seconds)).toFloat()
            val z = (g + 2.5 * sin(2 * PI * 4.0 * seconds)).toFloat()
            assertFalse(subject.addAccelerometer(x, 0f, z, t))
            t += step
        }
        assertEquals(0, subject.detectionCount)
    }

    @Test
    fun `picking the phone up from a table does not fire`() {
        val subject = detector()
        var t = subject.rest(0, 400)

        repeat(20) { index ->
            val fraction = index / 19f
            assertFalse(
                subject.addAccelerometer(
                    1f * fraction,
                    g * fraction,
                    g * (1f - fraction),
                    t,
                ),
            )
            t += step
        }
        t = subject.rest(t, 500)
        assertEquals(0, subject.detectionCount)
    }

    @Test
    fun `placing the phone on a table does not fire`() {
        val subject = detector()
        var t = subject.rest(0, 400)

        repeat(4) {
            assertFalse(subject.addAccelerometer(0f, 0f, g + 40f, t))
            t += step
        }
        repeat(4) {
            assertFalse(subject.addAccelerometer(0f, 0f, g - 40f, t))
            t += step
        }
        t = subject.rest(t, 400)
        assertEquals(0, subject.detectionCount)
    }

    @Test
    fun `a small casual shake stays below the gate`() {
        val subject = detector()
        subject.rest(0, 400)
        val start = 420L
        var t = start
        repeat(150) { index ->
            val seconds = index * step / 1000.0
            val x = (9.0 * sin(2 * PI * 4.0 * seconds)).toFloat()
            assertFalse(subject.addAccelerometer(x, 0f, g, t))
            t += step
        }
        assertEquals(0, subject.detectionCount)
    }

    @Test
    fun `vertical shaking never fires`() {
        val subject = detector()
        subject.rest(0, 400)
        val start = 420L
        var t = start
        repeat(150) { index ->
            val seconds = index * step / 1000.0
            val z = (g + 20.0 * sin(2 * PI * 5.0 * seconds)).toFloat()
            assertFalse(subject.addAccelerometer(0f, 0f, z, t))
            t += step
        }
        assertEquals(0, subject.detectionCount)
    }

    @Test
    fun `irregular hand movement never fires`() {
        val subject = detector()
        subject.rest(0, 400)
        val values = floatArrayOf(6f, -9f, 4f, 10f, -7f, 3f, 8f, -11f)
        var t = 420L
        repeat(240) { index ->
            val x = values[index % values.size]
            val y = values[(index + 3) % values.size]
            val z = g + values[(index + 5) % values.size]
            assertFalse(subject.addAccelerometer(x, y, z, t))
            t += step
        }
        assertEquals(0, subject.detectionCount)
    }

    @Test
    fun `device vibration buzz does not fire`() {
        val subject = detector()
        subject.rest(0, 400)
        val start = 420L
        var t = start
        repeat(250) { index ->
            val x = if (index % 2 == 0) 5f else -5f
            assertFalse(subject.addAccelerometer(x, 0f, g, t))
            t += step
        }
        assertEquals(0, subject.detectionCount)
    }

    @Test
    fun `right to left first movement is not a gesture`() {
        val subject = detector()
        subject.rest(0, 400)
        val t = 420L

        var detected = false
        var clock = t
        repeat(6) {
            if (subject.addAccelerometer(-20f, 0f, g, clock)) detected = true
            clock += step
        }
        repeat(6) {
            if (subject.addAccelerometer(20f, 0f, g, clock)) detected = true
            clock += step
        }

        assertFalse(detected)
        assertEquals(0, subject.detectionCount)
    }

    @Test
    fun `a missing reversal times out without firing`() {
        val subject = detector()
        var t = subject.rest(0, 400)
        t = subject.feed(t, 6, x = { 20f })
        t = subject.rest(t, 900)

        assertEquals(0, subject.detectionCount)
        assertEquals(
            IntentionalShakeDetector.Rejection.TIMEOUT,
            subject.lastRejection,
        )
    }

    @Test
    fun `a reversal that is too quick is rejected`() {
        val subject = detector()
        var t = subject.rest(0, 400)

        subject.addAccelerometer(20f, 0f, g, t)
        t += step
        assertFalse(subject.addAccelerometer(-20f, 0f, g, t + 20))
        assertEquals(0, subject.detectionCount)
        assertEquals(
            IntentionalShakeDetector.Rejection.TOO_FAST,
            subject.lastRejection,
        )
    }

    @Test
    fun `a sensor spike above the maximum peak is rejected`() {
        val subject = detector()
        var t = subject.rest(0, 400)
        assertFalse(subject.addAccelerometer(60f, 0f, g, t))
        t += step
        assertFalse(subject.addAccelerometer(-60f, 0f, g, t))
        assertEquals(0, subject.detectionCount)
        assertEquals(
            IntentionalShakeDetector.Rejection.PEAK_TOO_HIGH,
            subject.lastRejection,
        )
    }

    @Test
    fun `a reversal dominated by another axis is rejected`() {
        val subject = detector()
        var t = subject.rest(0, 400)
        t = subject.feed(t, 6, x = { 20f })

        assertFalse(subject.addAccelerometer(-12f, 25f, g, t))
        assertEquals(0, subject.detectionCount)
        assertEquals(
            IntentionalShakeDetector.Rejection.NOT_HORIZONTAL,
            subject.lastRejection,
        )
    }

    @Test
    fun `excessive rotation during the primary peak is rejected`() {
        val subject = detector()
        var t = subject.restWithGyro(0, 400)

        subject.addGyroscope(0f, 0f, 15f, t)
        assertFalse(subject.addAccelerometer(20f, 0f, g, t))
        t += step
        subject.addGyroscope(0f, 0f, 15f, t)
        assertFalse(subject.addAccelerometer(-20f, 0f, g, t))

        assertEquals(0, subject.detectionCount)
        assertEquals(
            IntentionalShakeDetector.Rejection.EXCESSIVE_ROTATION,
            subject.lastRejection,
        )
    }

    @Test
    fun `a stale gyroscope prevents detection`() {
        val subject = detector()
        var t = subject.restWithGyro(0, 400)

        // Accelerometer keeps flowing but rotation stops reporting.
        var detected = false
        repeat(40) {
            if (subject.addAccelerometer(0f, 0f, g, t)) detected = true
            t += step
        }
        assertEquals(
            IntentionalShakeDetector.Rejection.GYROSCOPE_STALE,
            subject.lastRejection,
        )
        assertFalse(detected)
        assertEquals(0, subject.detectionCount)
    }

    @Test
    fun `movement during cooldown cannot toggle twice`() {
        val subject = detector()
        var t = subject.rest(0, 400)
        assertTrue(subject.gesture(t))

        // Immediately try again; still inside the 1800 ms cooldown.
        val secondStart = t + 40
        assertFalse(subject.gesture(secondStart))

        // Wait out the cooldown, settle, then a fresh gesture works.
        t = subject.rest(secondStart + 200, 2400)
        assertTrue(subject.gesture(t))
        assertEquals(2, subject.detectionCount)
    }

    @Test
    fun `landscape maps the gesture to the device Y axis`() {
        val subject = detector()
        subject.setScreenAxes(useDeviceY = true, sign = 1f)
        subject.rest(0, 400)

        var t = 420L
        var detected = false
        repeat(6) {
            if (subject.addAccelerometer(0f, 20f, g, t)) detected = true
            t += step
        }
        repeat(6) {
            if (subject.addAccelerometer(0f, -20f, g, t)) detected = true
            t += step
        }

        assertTrue(detected)
    }

    @Test
    fun `portrait gesture is ignored while the screen is landscape`() {
        val subject = detector()
        subject.setScreenAxes(useDeviceY = true, sign = 1f)
        subject.rest(0, 400)

        var t = 420L
        var detected = false
        repeat(6) {
            if (subject.addAccelerometer(20f, 0f, g, t)) detected = true
            t += step
        }
        repeat(6) {
            if (subject.addAccelerometer(-20f, 0f, g, t)) detected = true
            t += step
        }

        assertFalse(detected)
    }

    @Test
    fun `rotated 180 degrees flips the expected direction`() {
        val subject = detector()
        subject.setScreenAxes(useDeviceY = false, sign = -1f)
        subject.rest(0, 400)

        var t = 420L
        var detected = false
        repeat(6) {
            if (subject.addAccelerometer(-20f, 0f, g, t)) detected = true
            t += step
        }
        repeat(6) {
            if (subject.addAccelerometer(20f, 0f, g, t)) detected = true
            t += step
        }

        assertTrue(detected)
    }

    @Test
    fun `high sensitivity accepts a lighter deliberate gesture than medium`() {
        val high = detector(sensitivity = 2)
        val medium = detector(sensitivity = 1)
        val low = detector(sensitivity = 0)

        val highRest = high.rest(0, 400)
        val mediumRest = medium.rest(0, 400)
        val lowRest = low.rest(0, 400)

        assertTrue(high.gesture(highRest, amplitude = 16f))
        assertFalse(medium.gesture(mediumRest, amplitude = 16f))
        assertFalse(low.gesture(lowRest, amplitude = 16f))
    }

    @Test
    fun `sensitivity presets keep every false positive gate shared`() {
        val low = ShakeThresholds.forSensitivity(0)
        val medium = ShakeThresholds.forSensitivity(1)
        val high = ShakeThresholds.forSensitivity(2)

        assertTrue(low.startAccel > medium.startAccel)
        assertTrue(medium.startAccel > high.startAccel)
        assertTrue(low.reversalAccel > medium.reversalAccel)
        assertTrue(medium.reversalAccel > high.reversalAccel)

        assertEquals(low.settleMs, high.settleMs)
        assertEquals(low.cooldownMs, high.cooldownMs)
        assertEquals(low.minHorizontalDominance, high.minHorizontalDominance)
        assertEquals(low.maxRotationRate, high.maxRotationRate)
        assertEquals(low.maxPeakAccel, high.maxPeakAccel)
    }

    @Test
    fun `a sensor gap resets the gesture`() {
        val subject = detector()
        var t = subject.rest(0, 400)

        // Longer than the maximum sample gap, then a fresh primary peak.
        val resumed = subject.addAccelerometer(20f, 0f, g, t + 1_000)
        assertFalse(resumed)
        assertEquals(
            IntentionalShakeDetector.Rejection.SENSOR_GAP,
            subject.lastRejection,
        )
        assertNotNull(subject.lastRejectionAtMs)
    }

    @Test
    fun `reset disarms a partially completed gesture`() {
        val subject = detector()
        var t = subject.rest(0, 400)
        t = subject.feed(t, 6, x = { 20f })

        subject.reset()
        assertFalse(subject.addAccelerometer(-20f, 0f, g, t))
        assertEquals(0, subject.detectionCount)
    }
}