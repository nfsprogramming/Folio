package com.folio.reader.folio

import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.graphics.BitmapShader
import android.graphics.Canvas
import android.graphics.Matrix
import android.graphics.Paint
import android.graphics.RectF
import android.graphics.Shader
import android.view.View
import android.widget.RemoteViews

/**
 * Home screen widgets in three sizes, all showing the book being read.
 * Tapping any of them resumes it.
 */
open class ReadingWidget(private val layout: Int = R.layout.widget_reading) : AppWidgetProvider() {
    override fun onUpdate(context: Context, manager: AppWidgetManager, ids: IntArray) {
        manager.updateAppWidget(ids, views(context, layout))
    }

    companion object {
        fun updateAll(context: Context) {
            val manager = AppWidgetManager.getInstance(context) ?: return
            val kinds = listOf(
                ReadingWidget::class.java to R.layout.widget_reading,
                ReadingWidgetSmall::class.java to R.layout.widget_small,
                ReadingWidgetLarge::class.java to R.layout.widget_large,
            )
            for ((kind, layout) in kinds) {
                val ids = manager.getAppWidgetIds(ComponentName(context, kind))
                if (ids.isNotEmpty()) manager.updateAppWidget(ids, views(context, layout))
            }
        }

        private fun views(context: Context, layout: Int): RemoteViews {
            val book = ReadingStore.read(context)
            val views = RemoteViews(context.packageName, layout)
            val empty = book.id == null
            views.setTextViewText(
                R.id.widget_title,
                if (empty) context.getString(R.string.widget_empty_title) else book.title ?: "",
            )
            views.setViewVisibility(R.id.widget_progress, if (empty) View.INVISIBLE else View.VISIBLE)
            views.setProgressBar(R.id.widget_progress, 100, book.progress, false)
            // Each size shows what it has room for.
            if (layout == R.layout.widget_small) {
                views.setTextViewText(R.id.widget_percent, if (empty) "" else "${book.progress}%")
            } else {
                views.setTextViewText(
                    R.id.widget_detail,
                    if (empty) context.getString(R.string.widget_empty_text) else book.detail ?: "",
                )
            }
            if (layout == R.layout.widget_large) {
                views.setTextViewText(R.id.widget_author, if (empty) "" else book.author ?: "")
            }
            val cover = cover(context, book.coverPath)
            views.setImageViewBitmap(R.id.widget_cover, cover)
            views.setOnClickPendingIntent(R.id.widget_root, ReadingStore.openApp(context, book.id, 1))
            return views
        }

        /** The saved cover with rounded corners, small enough for a widget. */
        fun cover(context: Context, path: String?): Bitmap {
            val width = 160
            val height = 240
            val picture = path?.let { decode(it) }
            val out = Bitmap.createBitmap(width, height, Bitmap.Config.ARGB_8888)
            val canvas = Canvas(out)
            val paint = Paint(Paint.ANTI_ALIAS_FLAG or Paint.FILTER_BITMAP_FLAG)
            val area = RectF(0f, 0f, width.toFloat(), height.toFloat())
            if (picture != null) {
                val scale = maxOf(width / picture.width.toFloat(), height / picture.height.toFloat())
                paint.shader = BitmapShader(picture, Shader.TileMode.CLAMP, Shader.TileMode.CLAMP).apply {
                    setLocalMatrix(
                        Matrix().apply {
                            setScale(scale, scale)
                            postTranslate((width - picture.width * scale) / 2, (height - picture.height * scale) / 2)
                        },
                    )
                }
                canvas.drawRoundRect(area, 20f, 20f, paint)
            } else {
                // A simple drawn cover, like the ones in the app.
                paint.color = 0xFF2F3E5C.toInt()
                canvas.drawRoundRect(area, 20f, 20f, paint)
                paint.color = 0xFFF3CA7A.toInt()
                canvas.drawRoundRect(RectF(36f, 70f, 124f, 200f), 44f, 44f, paint)
                paint.color = 0xFFF6F2EA.toInt()
                canvas.drawCircle(80f, 104f, 20f, paint)
            }
            return out
        }

        private fun decode(path: String): Bitmap? {
            val bounds = BitmapFactory.Options().apply { inJustDecodeBounds = true }
            BitmapFactory.decodeFile(path, bounds)
            if (bounds.outWidth <= 0) return null
            var sample = 1
            while (bounds.outWidth / (sample * 2) >= 160) sample *= 2
            return BitmapFactory.decodeFile(path, BitmapFactory.Options().apply { inSampleSize = sample })
        }
    }
}

class ReadingWidgetSmall : ReadingWidget(R.layout.widget_small)

class ReadingWidgetLarge : ReadingWidget(R.layout.widget_large)
