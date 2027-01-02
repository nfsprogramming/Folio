package com.folio.reader.folio

import android.app.PendingIntent
import android.content.Context
import android.content.Intent

/** The book last read, kept where the widget and reminders can see it. */
object ReadingStore {
    class Book(val id: String?, val title: String?, val author: String?, val progress: Int, val coverPath: String?, val detail: String?)

    private fun prefs(context: Context) = context.getSharedPreferences("folio_native", Context.MODE_PRIVATE)

    fun save(context: Context, id: String?, title: String?, author: String?, progress: Int, coverPath: String?, detail: String?) {
        prefs(context).edit()
            .putString("id", id)
            .putString("title", title)
            .putString("author", author)
            .putInt("progress", progress)
            .putString("cover", coverPath)
            .putString("detail", detail)
            .apply()
    }

    fun read(context: Context): Book = prefs(context).let {
        Book(
            it.getString("id", null),
            it.getString("title", null),
            it.getString("author", null),
            it.getInt("progress", 0),
            it.getString("cover", null),
            it.getString("detail", null),
        )
    }

    /** Opens the app, at [bookId] when there is one. */
    fun openApp(context: Context, bookId: String?, requestCode: Int): PendingIntent {
        val intent = Intent(context, MainActivity::class.java)
            .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_SINGLE_TOP or Intent.FLAG_ACTIVITY_CLEAR_TOP)
        if (bookId != null) intent.putExtra(MainActivity.EXTRA_BOOK, bookId)
        return PendingIntent.getActivity(
            context,
            requestCode,
            intent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )
    }
}
