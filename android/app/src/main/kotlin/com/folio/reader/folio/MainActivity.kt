package com.folio.reader.folio

import android.Manifest
import android.appwidget.AppWidgetManager
import android.content.ComponentName
import android.content.Intent
import android.content.pm.PackageManager
import android.os.Build
import android.os.Bundle
import android.view.KeyEvent
import android.view.WindowManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

/** Connects the app to the home screen widget and to notifications. */
class MainActivity : FlutterActivity() {
    private var channel: MethodChannel? = null
    private var pendingBook: String? = null
    private var permissionResult: MethodChannel.Result? = null
    private var turnWithVolume = false
    private val voice by lazy { ReadAloud(this) { runOnUiThread { channel?.invokeMethod("spoken", null) } } }
    private var spoke = false

    override fun onCreate(savedInstanceState: Bundle?) {
        // A restored activity must not reopen the book it was first started with.
        if (savedInstanceState == null) pendingBook = bookFrom(intent)
        super.onCreate(savedInstanceState)
        useFastestRefresh()
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        channel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "folio/native").apply {
            setMethodCallHandler { call, result ->
                when (call.method) {
                    "sync" -> {
                        ReadingStore.save(
                            this@MainActivity,
                            call.argument<String>("bookId"),
                            call.argument<String>("title"),
                            call.argument<String>("author"),
                            call.argument<Int>("progress") ?: 0,
                            call.argument<String>("coverPath"),
                            call.argument<String>("detail"),
                        )
                        ReadingWidget.updateAll(this@MainActivity)
                        result.success(null)
                    }
                    "pinWidget" -> result.success(pinWidget(call.argument<String>("size")))
                    "volumeKeys" -> {
                        turnWithVolume = call.argument<Boolean>("on") ?: false
                        result.success(null)
                    }
                    "keepScreenOn" -> {
                        if (call.argument<Boolean>("on") == true) {
                            window.addFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)
                        } else {
                            window.clearFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)
                        }
                        result.success(null)
                    }
                    "brightness" -> {
                        val settings = window.attributes
                        settings.screenBrightness = (call.argument<Double>("value") ?: -1.0).toFloat()
                        window.attributes = settings
                        result.success(null)
                    }
                    "shareText" -> {
                        val send = Intent(Intent.ACTION_SEND)
                            .setType("text/plain")
                            .putExtra(Intent.EXTRA_TEXT, call.argument<String>("text") ?: "")
                        startActivity(Intent.createChooser(send, null))
                        result.success(null)
                    }
                    "speak" -> {
                        spoke = true
                        voice.speak(
                            call.argument<String>("text") ?: "",
                            (call.argument<Double>("rate") ?: 1.0).toFloat(),
                        ) { ok -> runOnUiThread { result.success(ok) } }
                    }
                    "stopSpeaking" -> {
                        if (spoke) voice.stop()
                        result.success(null)
                    }
                    "restart" -> {
                        result.success(null)
                        restart()
                    }
                    "requestNotifications" -> requestNotifications(result)
                    "setReminder" -> {
                        Reminders.set(
                            this@MainActivity,
                            call.argument<Boolean>("enabled") ?: false,
                            call.argument<Int>("hour") ?: 20,
                            call.argument<Int>("minute") ?: 0,
                        )
                        result.success(null)
                    }
                    "takeOpenBook" -> {
                        result.success(pendingBook)
                        pendingBook = null
                    }
                    else -> result.notImplemented()
                }
            }
        }
    }

    override fun onDestroy() {
        if (spoke) voice.shutdown()
        super.onDestroy()
    }

    private fun restart() {
        val again = packageManager.getLaunchIntentForPackage(packageName) ?: return
        startActivity(again.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TASK))
        Runtime.getRuntime().exit(0)
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        bookFrom(intent)?.let { channel?.invokeMethod("openBook", it) }
    }

    private fun bookFrom(intent: Intent?): String? {
        if (intent == null || intent.flags and Intent.FLAG_ACTIVITY_LAUNCHED_FROM_HISTORY != 0) return null
        return intent.getStringExtra(EXTRA_BOOK)
    }

    /** While a book is open, volume up turns forward and volume down back. */
    override fun onKeyDown(keyCode: Int, event: KeyEvent): Boolean {
        if (turnWithVolume && isVolume(keyCode)) {
            if (event.repeatCount == 0) {
                channel?.invokeMethod("volumeKey", keyCode == KeyEvent.KEYCODE_VOLUME_UP)
            }
            return true
        }
        return super.onKeyDown(keyCode, event)
    }

    // The release is swallowed too, so the volume panel never appears.
    override fun onKeyUp(keyCode: Int, event: KeyEvent): Boolean =
        if (turnWithVolume && isVolume(keyCode)) true else super.onKeyUp(keyCode, event)

    private fun isVolume(keyCode: Int) =
        keyCode == KeyEvent.KEYCODE_VOLUME_UP || keyCode == KeyEvent.KEYCODE_VOLUME_DOWN

    /** 90 and 120 Hz screens otherwise often run apps at 60. */
    private fun useFastestRefresh() {
        if (Build.VERSION.SDK_INT < 23) return
        @Suppress("DEPRECATION")
        val display = windowManager.defaultDisplay
        val now = display.mode
        val best = display.supportedModes
            .filter { it.physicalWidth == now.physicalWidth && it.physicalHeight == now.physicalHeight }
            .maxByOrNull { it.refreshRate } ?: return
        window.attributes = window.attributes.apply { preferredDisplayModeId = best.modeId }
    }

    /** Asks the launcher to place a widget. False if the launcher cannot. */
    private fun pinWidget(size: String?): Boolean {
        if (Build.VERSION.SDK_INT < 26) return false
        val manager = getSystemService(AppWidgetManager::class.java) ?: return false
        if (!manager.isRequestPinAppWidgetSupported) return false
        val kind = when (size) {
            "small" -> ReadingWidgetSmall::class.java
            "large" -> ReadingWidgetLarge::class.java
            else -> ReadingWidget::class.java
        }
        return manager.requestPinAppWidget(ComponentName(this, kind), null, null)
    }

    private fun requestNotifications(result: MethodChannel.Result) {
        if (Build.VERSION.SDK_INT < 33 ||
            checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) == PackageManager.PERMISSION_GRANTED
        ) {
            result.success(Reminders.allowed(this))
            return
        }
        permissionResult?.success(false)
        permissionResult = result
        requestPermissions(arrayOf(Manifest.permission.POST_NOTIFICATIONS), PERMISSION_CODE)
    }

    override fun onRequestPermissionsResult(requestCode: Int, permissions: Array<out String>, grantResults: IntArray) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode != PERMISSION_CODE) return
        permissionResult?.success(grantResults.firstOrNull() == PackageManager.PERMISSION_GRANTED)
        permissionResult = null
    }

    companion object {
        const val EXTRA_BOOK = "com.folio.reader.folio.BOOK_ID"
        private const val PERMISSION_CODE = 4711
    }
}
