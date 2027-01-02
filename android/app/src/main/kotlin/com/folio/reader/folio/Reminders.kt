package com.folio.reader.folio

import android.app.AlarmManager
import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.os.Build
import android.widget.RemoteViews
import java.util.Calendar

/** A daily local notification inviting the reader back to their book. */
object Reminders {
    private const val CHANNEL = "reading_reminder"
    private const val NOTIFICATION_ID = 1

    private fun prefs(context: Context) = context.getSharedPreferences("folio_reminder", Context.MODE_PRIVATE)

    fun set(context: Context, enabled: Boolean, hour: Int, minute: Int) {
        prefs(context).edit().putBoolean("enabled", enabled).putInt("hour", hour).putInt("minute", minute).apply()
        schedule(context)
    }

    /** Books the next reminder, or cancels it. Safe to call again at any time. */
    fun schedule(context: Context) {
        val alarms = context.getSystemService(Context.ALARM_SERVICE) as AlarmManager
        val pending = PendingIntent.getBroadcast(
            context,
            0,
            Intent(context, ReminderReceiver::class.java),
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )
        alarms.cancel(pending)
        val saved = prefs(context)
        if (!saved.getBoolean("enabled", false)) return
        val next = Calendar.getInstance().apply {
            set(Calendar.HOUR_OF_DAY, saved.getInt("hour", 20))
            set(Calendar.MINUTE, saved.getInt("minute", 0))
            set(Calendar.SECOND, 0)
            set(Calendar.MILLISECOND, 0)
            if (timeInMillis <= System.currentTimeMillis()) add(Calendar.DAY_OF_YEAR, 1)
        }
        // Needs no exact-alarm permission; Android may deliver it a few minutes late.
        alarms.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, next.timeInMillis, pending)
    }

    fun allowed(context: Context): Boolean {
        val manager = context.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        return manager.areNotificationsEnabled()
    }

    /** Posts the notification now. False when Android has them turned off. */
    fun show(context: Context): Boolean {
        if (!allowed(context)) return false
        val manager = context.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        val builder = if (Build.VERSION.SDK_INT >= 26) {
            manager.createNotificationChannel(
                NotificationChannel(CHANNEL, "Reading reminders", NotificationManager.IMPORTANCE_DEFAULT),
            )
            Notification.Builder(context, CHANNEL)
        } else {
            @Suppress("DEPRECATION")
            Notification.Builder(context)
        }
        val book = ReadingStore.read(context)
        val open = ReadingStore.openApp(context, book.id, 2)
        val title = "Pick up where you left off"
        val text = if (book.id == null) "Open Folio and start a book." else "${book.title} · ${book.progress}% read"
        val longText = if (book.id == null) {
            text
        } else {
            "${book.title} by ${book.author}. Twenty quiet minutes today takes you closer to the end."
        }
        val cover = ReadingWidget.cover(context, book.coverPath)
        builder
            .setSmallIcon(R.drawable.ic_stat_folio)
            .setColor(0xFFE0735C.toInt())
            .setContentTitle(title)
            .setContentText(text)
            .setContentIntent(open)
            .setAutoCancel(true)
        if (Build.VERSION.SDK_INT >= 24) {
            val small = RemoteViews(context.packageName, R.layout.notification_small).apply {
                setTextViewText(R.id.note_title, title)
                setTextViewText(R.id.note_text, text)
                setImageViewBitmap(R.id.note_cover, cover)
            }
            val big = RemoteViews(context.packageName, R.layout.notification_big).apply {
                setTextViewText(R.id.note_title, title)
                setTextViewText(R.id.note_text, longText)
                setImageViewBitmap(R.id.note_cover, cover)
                setProgressBar(R.id.note_progress, 100, book.progress, false)
                setTextViewText(R.id.note_detail, if (book.id == null) "" else book.detail ?: "")
                setOnClickPendingIntent(R.id.note_open, open)
                setOnClickPendingIntent(R.id.note_later, snooze(context))
            }
            builder
                .setStyle(Notification.DecoratedCustomViewStyle())
                .setCustomContentView(small)
                .setCustomBigContentView(big)
        }
        manager.notify(NOTIFICATION_ID, builder.build())
        return true
    }

    private fun snooze(context: Context): PendingIntent = PendingIntent.getBroadcast(
        context,
        1,
        Intent(context, SnoozeReceiver::class.java),
        PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
    )

    /** Puts the notification away and brings it back in an hour. */
    fun remindLater(context: Context) {
        (context.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager).cancel(NOTIFICATION_ID)
        val again = PendingIntent.getBroadcast(
            context,
            2,
            Intent(context, ReminderReceiver::class.java),
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )
        val alarms = context.getSystemService(Context.ALARM_SERVICE) as AlarmManager
        alarms.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, System.currentTimeMillis() + 60 * 60 * 1000L, again)
    }
}

class SnoozeReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        Reminders.remindLater(context)
    }
}

class ReminderReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        Reminders.show(context)
        Reminders.schedule(context)
    }
}

/** Alarms are forgotten on restart, update and clock changes. */
class RestoreReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        when (intent.action) {
            Intent.ACTION_BOOT_COMPLETED,
            Intent.ACTION_MY_PACKAGE_REPLACED,
            Intent.ACTION_TIME_CHANGED,
            Intent.ACTION_TIMEZONE_CHANGED,
            -> Reminders.schedule(context)
        }
    }
}
