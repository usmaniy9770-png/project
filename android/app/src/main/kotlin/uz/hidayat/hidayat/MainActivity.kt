package uz.hidayat.hidayat

import android.content.Context
import android.content.Intent
import android.hardware.GeomagneticField
import android.hardware.Sensor
import android.hardware.SensorEvent
import android.hardware.SensorEventListener
import android.hardware.SensorManager
import android.view.WindowManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel

/**
 * lib/core/platform/device.dart bilan juft: ekranni yoniq tutish, ulashish,
 * magnit og'ishi va magnitometr aniqligi (qibla uchun).
 */
class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val messenger = flutterEngine.dartExecutor.binaryMessenger
        EventChannel(messenger, "uz.hidayat/magnet_accuracy").setStreamHandler(
            MagnetAccuracy(getSystemService(Context.SENSOR_SERVICE) as SensorManager)
        )
        MethodChannel(messenger, "uz.hidayat/device")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "keepAwake" -> {
                        if (call.arguments == true) {
                            window.addFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)
                        } else {
                            window.clearFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)
                        }
                        result.success(null)
                    }
                    "share" -> {
                        val send = Intent(Intent.ACTION_SEND).apply {
                            type = "text/plain"
                            putExtra(Intent.EXTRA_TEXT, call.arguments as String)
                        }
                        startActivity(Intent.createChooser(send, null))
                        result.success(null)
                    }
                    "declination" -> {
                        val field = GeomagneticField(
                            call.argument<Double>("lat")!!.toFloat(),
                            call.argument<Double>("lon")!!.toFloat(),
                            0f,
                            call.argument<Number>("time")!!.toLong(),
                        )
                        result.success(field.declination.toDouble())
                    }
                    else -> result.notImplemented()
                }
            }
    }
}

/** Faqat magnitometr aniqligini (0..3) o'zgarganda yuboradi. */
private class MagnetAccuracy(private val sensors: SensorManager) :
    EventChannel.StreamHandler, SensorEventListener {
    private var sink: EventChannel.EventSink? = null
    private var last: Int? = null

    override fun onListen(arguments: Any?, events: EventChannel.EventSink) {
        sink = events
        last = null
        sensors.getDefaultSensor(Sensor.TYPE_MAGNETIC_FIELD)?.let {
            sensors.registerListener(this, it, SensorManager.SENSOR_DELAY_NORMAL)
        }
    }

    override fun onCancel(arguments: Any?) {
        sensors.unregisterListener(this)
        sink = null
    }

    override fun onSensorChanged(event: SensorEvent) = send(event.accuracy)

    override fun onAccuracyChanged(sensor: Sensor, accuracy: Int) = send(accuracy)

    private fun send(accuracy: Int) {
        if (accuracy == last) return
        last = accuracy
        sink?.success(accuracy)
    }
}
