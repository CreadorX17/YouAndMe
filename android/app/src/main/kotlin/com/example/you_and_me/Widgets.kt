package com.example.you_and_me

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.os.Build
import android.os.Bundle
import android.os.SystemClock
import android.text.SpannableString
import android.text.Spanned
import android.text.style.RelativeSizeSpan
import android.util.TypedValue
import android.view.View
import android.widget.RemoteViews
import java.text.SimpleDateFormat
import java.util.Calendar
import java.util.Date
import java.util.Locale
import java.util.TimeZone

const val WIDGET_ROUTE = "widget_route"
private const val PREFS = "home_widgets"

/** Los textos llegan ya calculados desde la app; aquí solo se pintan. */
abstract class BaseWidget(private val id: String, private val layout: Int) : AppWidgetProvider() {
    override fun onUpdate(context: Context, manager: AppWidgetManager, ids: IntArray) {
        for (widgetId in ids) manager.updateAppWidget(widgetId, render(context, manager.getAppWidgetOptions(widgetId)))
    }

    override fun onAppWidgetOptionsChanged(context: Context, manager: AppWidgetManager, widgetId: Int, options: Bundle) {
        manager.updateAppWidget(widgetId, render(context, options))
    }

    open fun render(context: Context, options: Bundle): RemoteViews {
        val data = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
        fun text(key: String) = data.getString(key, "") ?: ""

        val views = RemoteViews(context.packageName, layout)
        views.setTextViewText(R.id.widget_title, text("${id}_title").ifEmpty { "YouAndMe" })
        var value = text("${id}_value")
        var detail = text("${id}_detail")
        var progress = text("${id}_progress").toIntOrNull()

        // Lo que es "de hoy" no se enseña otro día.
        val today = SimpleDateFormat("yyyy-MM-dd", Locale.US).format(Date())
        val stale = id in listOf("tasks", "next", "progress") && text("day").isNotEmpty() && text("day") != today
        if (stale) {
            value = ""
            detail = text("stale")
            progress = null
        }

        if (id == "countdown") {
            text("countdown_epochDay").toLongOrNull()?.let { target ->
                val days = target - epochDayToday()
                value = when {
                    days < 0 -> ""
                    days == 0L -> text("countdown_today")
                    days == 1L -> text("countdown_tomorrow")
                    else -> text("countdown_in").replace("%d", days.toString())
                }
            }
        }

        val deadline = if (id == "next" && !stale) text("next_deadline").toLongOrNull() else null
        val left = if (deadline == null) 0 else deadline - System.currentTimeMillis()
        if (deadline != null && left > 0) {
            views.setViewVisibility(R.id.widget_timer, View.VISIBLE)
            views.setChronometerCountDown(R.id.widget_timer, true)
            views.setChronometer(R.id.widget_timer, SystemClock.elapsedRealtime() + left, null, true)
        } else {
            views.setViewVisibility(R.id.widget_timer, View.GONE)
            if (deadline != null) detail = text("next_late")
        }

        show(views, R.id.widget_value, styled(value))
        // un premio con título es una frase; solo el emoji va en grande
        if (id == "reward") {
            val size = if (value.codePointCount(0, value.length) <= 4) 34f else 18f
            views.setTextViewTextSize(R.id.widget_value, TypedValue.COMPLEX_UNIT_SP, size)
        }
        show(views, R.id.widget_detail, detail.ifEmpty { if (data.all.isEmpty()) context.getString(R.string.widget_open) else "" })
        if (progress == null) {
            views.setViewVisibility(R.id.widget_progress, View.GONE)
        } else {
            views.setViewVisibility(R.id.widget_progress, View.VISIBLE)
            views.setProgressBar(R.id.widget_progress, 100, progress!!, false)
        }
        // En una fila baja solo caben el título y lo principal.
        if (options.getInt(AppWidgetManager.OPTION_APPWIDGET_MAX_HEIGHT) in 1..119) {
            val pad = (8 * context.resources.displayMetrics.density).toInt()
            views.setViewPadding(R.id.widget_root, pad, pad, pad, pad)
            views.setTextViewTextSize(R.id.widget_value, TypedValue.COMPLEX_UNIT_SP, if (id == "reward") 18f else 24f)
            views.setTextViewTextSize(R.id.widget_timer, TypedValue.COMPLEX_UNIT_SP, 24f)
            views.setInt(R.id.widget_value, "setMaxLines", 1)
            views.setViewVisibility(R.id.widget_progress, View.GONE)
            val counting = deadline != null && left > 0
            if (counting) views.setViewVisibility(R.id.widget_value, View.GONE)
            if (counting || value.isNotEmpty()) views.setViewVisibility(R.id.widget_detail, View.GONE)
        }
        views.setOnClickPendingIntent(R.id.widget_root, open(context, text("${id}_route")))
        return views
    }

    /** En las cifras, lo que sigue al número ("pts", "/ 5") va más pequeño. */
    private fun styled(value: String): CharSequence {
        val space = value.indexOf(' ')
        if (id !in listOf("points", "progress") || space < 1 || !value[0].isDigit()) return value
        return SpannableString(value).apply {
            setSpan(RelativeSizeSpan(0.55f), space, value.length, Spanned.SPAN_EXCLUSIVE_EXCLUSIVE)
        }
    }

    private fun show(views: RemoteViews, view: Int, text: CharSequence) {
        views.setTextViewText(view, text)
        views.setViewVisibility(view, if (text.isEmpty()) View.GONE else View.VISIBLE)
    }

    private fun epochDayToday(): Long {
        val local = Calendar.getInstance()
        val utc = Calendar.getInstance(TimeZone.getTimeZone("UTC"))
        utc.clear()
        utc.set(local.get(Calendar.YEAR), local.get(Calendar.MONTH), local.get(Calendar.DAY_OF_MONTH))
        return utc.timeInMillis / 86_400_000L
    }

    protected fun open(context: Context, route: String): PendingIntent {
        val intent = Intent(context, MainActivity::class.java)
            .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP or Intent.FLAG_ACTIVITY_SINGLE_TOP)
        if (route.isNotEmpty()) intent.putExtra(WIDGET_ROUTE, route)
        // el código distingue un destino de otro
        return PendingIntent.getActivity(context, route.hashCode(), intent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE)
    }
}

class TasksWidget : BaseWidget("tasks", R.layout.widget_tasks)
class NextWidget : BaseWidget("next", R.layout.widget_next)
class PointsWidget : BaseWidget("points", R.layout.widget_points)
class RewardWidget : BaseWidget("reward", R.layout.widget_reward)
class SubMoodWidget : BaseWidget("subMood", R.layout.widget_sub_mood)
class ReviewWidget : BaseWidget("review", R.layout.widget_review)
class ProgressWidget : BaseWidget("progress", R.layout.widget_progress)
class CountdownWidget : BaseWidget("countdown", R.layout.widget_countdown)

/** Cinco caritas: cada una abre el check-in con ese ánimo marcado. */
class CheckinWidget : BaseWidget("checkin", R.layout.widget_checkin) {
    override fun render(context: Context, options: Bundle): RemoteViews {
        val data = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
        val views = RemoteViews(context.packageName, R.layout.widget_checkin)
        views.setTextViewText(R.id.widget_title, data.getString("checkin_title", null) ?: "YouAndMe")
        val route = data.getString("checkin_route", "") ?: ""
        // en una fila baja no cabe el título: quedan solo las caritas
        val height = options.getInt(AppWidgetManager.OPTION_APPWIDGET_MAX_HEIGHT)
        views.setViewVisibility(R.id.widget_header, if (height in 1..87) View.GONE else View.VISIBLE)
        listOf(R.id.mood1, R.id.mood2, R.id.mood3, R.id.mood4, R.id.mood5).forEachIndexed { i, face ->
            views.setOnClickPendingIntent(face, open(context, if (route.isEmpty()) "" else "$route?mood=${i + 1}"))
        }
        views.setOnClickPendingIntent(R.id.widget_root, open(context, route))
        return views
    }
}

object Widgets {
    private val providers = listOf(
        TasksWidget::class.java, NextWidget::class.java, CheckinWidget::class.java, PointsWidget::class.java,
        RewardWidget::class.java, SubMoodWidget::class.java, ReviewWidget::class.java, ProgressWidget::class.java,
        CountdownWidget::class.java,
    )

    /** Abre el diálogo del sistema para colocar el widget. False si el lanzador no lo admite. */
    fun pin(context: Context, id: String): Boolean {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return false
        val provider = mapOf(
            "tasks" to TasksWidget::class.java, "next" to NextWidget::class.java,
            "checkin" to CheckinWidget::class.java, "points" to PointsWidget::class.java,
            "reward" to RewardWidget::class.java, "subMood" to SubMoodWidget::class.java,
            "review" to ReviewWidget::class.java, "progress" to ProgressWidget::class.java,
            "countdown" to CountdownWidget::class.java,
        )[id] ?: return false
        val manager = AppWidgetManager.getInstance(context)
        if (!manager.isRequestPinAppWidgetSupported) return false
        return manager.requestPinAppWidget(ComponentName(context, provider), null, null)
    }

    fun save(context: Context, data: Map<*, *>) {
        val edit = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE).edit().clear()
        for ((key, value) in data) edit.putString(key as String, value as String)
        edit.apply()
        val manager = AppWidgetManager.getInstance(context)
        for (provider in providers) {
            val ids = manager.getAppWidgetIds(ComponentName(context, provider))
            if (ids.isEmpty()) continue
            context.sendBroadcast(Intent(context, provider)
                .setAction(AppWidgetManager.ACTION_APPWIDGET_UPDATE)
                .putExtra(AppWidgetManager.EXTRA_APPWIDGET_IDS, ids))
        }
    }
}
