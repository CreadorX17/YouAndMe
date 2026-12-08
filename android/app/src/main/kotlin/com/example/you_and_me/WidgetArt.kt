package com.example.you_and_me

import android.graphics.Bitmap
import android.graphics.Canvas
import android.graphics.Color
import android.graphics.Paint
import android.graphics.RectF

/**
 * Dibujos de los widgets. Salen en un solo color y el layout los tiñe, así siguen al tema claro u oscuro
 * aunque no se vuelvan a dibujar.
 */
object WidgetArt {
    private fun paint(alpha: Int) = Paint(Paint.ANTI_ALIAS_FLAG).apply {
        color = Color.BLACK
        this.alpha = alpha
    }

    /** Anillo de avance, de 0 a 100. */
    fun ring(progress: Int): Bitmap {
        val bitmap = Bitmap.createBitmap(240, 240, Bitmap.Config.ARGB_8888)
        val canvas = Canvas(bitmap)
        val box = RectF(16f, 16f, 224f, 224f)
        val track = paint(55).apply { style = Paint.Style.STROKE; strokeWidth = 28f }
        canvas.drawArc(box, 0f, 360f, false, track)
        if (progress > 0) {
            val fill = paint(255).apply {
                style = Paint.Style.STROKE
                strokeWidth = 28f
                strokeCap = Paint.Cap.ROUND
            }
            canvas.drawArc(box, -90f, 360f * progress.coerceAtMost(100) / 100f, false, fill)
        }
        return bitmap
    }

    /** Una barra por día; la última (hoy) resaltada. */
    fun bars(values: List<Int>): Bitmap {
        val bitmap = Bitmap.createBitmap(420, 120, Bitmap.Config.ARGB_8888)
        val canvas = Canvas(bitmap)
        val top = (values.maxOrNull() ?: 0).coerceAtLeast(1)
        val step = 420f / values.size.coerceAtLeast(1)
        values.forEachIndexed { i, value ->
            val height = (120f * value / top).coerceAtLeast(10f)
            val box = RectF(i * step + 8f, 120f - height, (i + 1) * step - 8f, 120f)
            canvas.drawRoundRect(box, 12f, 12f, paint(if (i == values.lastIndex) 255 else 105))
        }
        return bitmap
    }

    /** Energía de 1 a 5 en puntos. */
    fun dots(filled: Int): Bitmap {
        val bitmap = Bitmap.createBitmap(170, 30, Bitmap.Config.ARGB_8888)
        val canvas = Canvas(bitmap)
        for (i in 0 until 5) canvas.drawCircle(14f + i * 34f, 15f, 13f, paint(if (i < filled) 255 else 60))
        return bitmap
    }
}
