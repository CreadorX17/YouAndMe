package com.example.you_and_me

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.graphics.Bitmap
import android.graphics.Canvas
import android.os.Build
import android.os.Bundle
import android.os.SystemClock
import android.text.SpannableString
import android.text.Spanned
import android.text.style.RelativeSizeSpan
import android.text.style.StrikethroughSpan
import android.util.TypedValue
import android.view.View
import android.widget.FrameLayout
import android.widget.RemoteViews
import java.io.ByteArrayOutputStream
import java.text.SimpleDateFormat
import java.util.Calendar
import java.util.Date
import java.util.Locale
import java.util.TimeZone

const val WIDGET_ROUTE = "widget_route"
private const val PREFS = "home_widgets"
private val FACES = listOf("😞", "🙁", "😐", "🙂", "😄")

private fun stored(context: Context): Map<String, String> =
    context.getSharedPreferences(PREFS, Context.MODE_PRIVATE).all.mapValues { it.value.toString() }

/** Los textos llegan ya calculados desde la app; aquí solo se pintan. */
abstract class BaseWidget(private val id: String, private val layout: Int) : AppWidgetProvider() {
    override fun onEnabled(context: Context) = WidgetRefresh.schedule(context)

    override fun onDisabled(context: Context) {
        if (!Widgets.anyPlaced(context) && !Reminders.wanted(context)) WidgetRefresh.cancel(context)
    }

    override fun onUpdate(context: Context, manager: AppWidgetManager, ids: IntArray) {
        val data = stored(context)
        for (widgetId in ids) {
            manager.updateAppWidget(widgetId, render(context, manager.getAppWidgetOptions(widgetId), data))
        }
    }

    override fun onAppWidgetOptionsChanged(context: Context, manager: AppWidgetManager, widgetId: Int, options: Bundle) {
        manager.updateAppWidget(widgetId, render(context, options, stored(context)))
    }

    open fun render(context: Context, options: Bundle, data: Map<String, String>): RemoteViews {
        fun text(key: String) = data[key] ?: ""
        fun own(key: String) = text("${id}_$key")

        val views = RemoteViews(context.packageName, layout)
        views.setTextViewText(R.id.widget_title, own("title").ifEmpty { "YouAndMe" })

        // Lo que es "de hoy" no se enseña otro día.
        val today = SimpleDateFormat("yyyy-MM-dd", Locale.US).format(Date())
        val otherDay = text("day").isNotEmpty() && text("day") != today
        val stale = otherDay && id in listOf("tasks", "next", "progress")
        var value = if (stale) "" else own("value")
        var detail = if (stale) text("stale") else own("detail")
        val chip = if (stale) "" else own("chip")
        val foot = if (stale || (otherDay && id == "points")) "" else own("foot")
        val foot2 = if (stale) "" else own("foot2")
        val progress = if (stale) null else own("progress").toIntOrNull()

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
        val counting = deadline != null && left > 0
        if (counting) {
            views.setViewVisibility(R.id.widget_timer, View.VISIBLE)
            views.setChronometerCountDown(R.id.widget_timer, true)
            views.setChronometer(R.id.widget_timer, SystemClock.elapsedRealtime() + left, null, true)
        } else {
            views.setViewVisibility(R.id.widget_timer, View.GONE)
            if (deadline != null) detail = text("next_late")
        }

        if (data.isEmpty() && detail.isEmpty()) detail = context.getString(R.string.widget_open)
        show(views, R.id.widget_value, styled(value))
        show(views, R.id.widget_detail, detail)
        show(views, R.id.widget_chip, chip)
        show(views, R.id.widget_foot, foot)
        show(views, R.id.widget_foot2, foot2)
        if (progress == null) {
            views.setViewVisibility(R.id.widget_progress, View.GONE)
        } else {
            views.setViewVisibility(R.id.widget_progress, View.VISIBLE)
            views.setProgressBar(R.id.widget_progress, 100, progress, false)
        }

        when (id) {
            "tasks" -> rows(views, data, stale)
            "points" -> {
                val values = text("points_bars").split(",").mapNotNull { it.toIntOrNull() }
                picture(views, R.id.widget_art, values.takeIf { it.any { v -> v > 0 } }?.let { WidgetArt.bars(it) })
            }
            "reward" -> show(views, R.id.widget_emoji, text("reward_emoji"))
            "subMood" -> {
                picture(views, R.id.widget_art, text("subMood_energy").toIntOrNull()?.let { WidgetArt.dots(it) })
                week(views, data, text("subMood_week")) { mood -> FACES.getOrNull(mood - 1) ?: "·" }
            }
            "progress" -> {
                views.setViewVisibility(R.id.widget_ring, if (progress == null) View.GONE else View.VISIBLE)
                if (progress != null) views.setImageViewBitmap(R.id.widget_art, WidgetArt.ring(progress))
                week(views, data, if (stale) "" else text("progress_week")) { done ->
                    when {
                        done >= 100 -> "●"
                        done > 0 -> "◐"
                        done == 0 -> "○"
                        else -> "·"
                    }
                }
            }
            "countdown" -> {
                val shown = value.isNotEmpty() && text("countdown_num").isNotEmpty()
                views.setViewVisibility(R.id.widget_tile, if (shown) View.VISIBLE else View.GONE)
                views.setTextViewText(R.id.widget_month, text("countdown_month"))
                views.setTextViewText(R.id.widget_num, text("countdown_num"))
            }
        }

        // En una fila baja solo caben el título y lo principal.
        if (options.getInt(AppWidgetManager.OPTION_APPWIDGET_MAX_HEIGHT) in 1..119) compact(context, views, value, counting)
        views.setOnClickPendingIntent(R.id.widget_root, open(context, own("route")))
        return views
    }

    private fun compact(context: Context, views: RemoteViews, value: String, counting: Boolean) {
        val pad = (8 * context.resources.displayMetrics.density).toInt()
        views.setViewPadding(R.id.widget_content, pad, pad, pad, pad)
        val extras = listOf(
            R.id.widget_deco, R.id.widget_chip, R.id.widget_footer, R.id.widget_progress, R.id.widget_week,
            R.id.widget_emoji, R.id.widget_tile, R.id.widget_foot2, R.id.row2, R.id.row3,
        )
        for (view in extras) views.setViewVisibility(view, View.GONE)
        views.setViewVisibility(R.id.widget_art, View.GONE)
        if (id == "subMood") {
            views.setInt(R.id.widget_value, "setMinHeight", 0)
            views.setInt(R.id.widget_value, "setBackgroundResource", 0)
        }
        if (id in listOf("review", "subMood")) views.setViewVisibility(R.id.widget_foot, View.GONE)
        views.setTextViewTextSize(R.id.widget_value, TypedValue.COMPLEX_UNIT_SP, if (id == "reward") 15f else 24f)
        views.setTextViewTextSize(R.id.widget_timer, TypedValue.COMPLEX_UNIT_SP, 24f)
        views.setInt(R.id.widget_value, "setMaxLines", 1)
        if (counting) views.setViewVisibility(R.id.widget_value, View.GONE)
        if (counting || value.isNotEmpty()) views.setViewVisibility(R.id.widget_detail, View.GONE)
    }

    /** Las tres primeras tareas del día, tachadas las hechas. */
    private fun rows(views: RemoteViews, data: Map<String, String>, stale: Boolean) {
        val ids = listOf(
            listOf(R.id.row1, R.id.row1_icon, R.id.row1_text, R.id.row1_time),
            listOf(R.id.row2, R.id.row2_icon, R.id.row2_text, R.id.row2_time),
            listOf(R.id.row3, R.id.row3_icon, R.id.row3_text, R.id.row3_time),
        )
        ids.forEachIndexed { i, (row, icon, label, time) ->
            val title = if (stale) "" else data["tasks_r${i + 1}_text"] ?: ""
            views.setViewVisibility(row, if (title.isEmpty()) View.GONE else View.VISIBLE)
            val done = data["tasks_r${i + 1}_done"] == "1"
            views.setImageViewResource(icon, if (done) R.drawable.widget_ic_tasks else R.drawable.widget_ring_empty)
            val shown = SpannableString(title)
            if (done) shown.setSpan(StrikethroughSpan(), 0, title.length, Spanned.SPAN_EXCLUSIVE_EXCLUSIVE)
            views.setTextViewText(label, shown)
            views.setTextViewText(time, data["tasks_r${i + 1}_time"] ?: "")
        }
    }

    /** Los últimos siete días, hoy a la derecha. */
    private fun week(views: RemoteViews, data: Map<String, String>, values: String, face: (Int) -> String) {
        val cells = listOf(R.id.wk1, R.id.wk2, R.id.wk3, R.id.wk4, R.id.wk5, R.id.wk6, R.id.wk7)
        val days = listOf(R.id.wd1, R.id.wd2, R.id.wd3, R.id.wd4, R.id.wd5, R.id.wd6, R.id.wd7)
        val list = values.split(",").mapNotNull { it.toIntOrNull() }
        val letters = (data["week_days"] ?: "").split(",")
        if (list.size != 7 || letters.size != 7) {
            views.setViewVisibility(R.id.widget_week, View.GONE)
            return
        }
        views.setViewVisibility(R.id.widget_week, View.VISIBLE)
        for (i in 0 until 7) {
            views.setTextViewText(cells[i], face(list[i]))
            views.setTextViewText(days[i], letters[i])
        }
    }

    private fun picture(views: RemoteViews, view: Int, bitmap: Bitmap?) {
        views.setViewVisibility(view, if (bitmap == null) View.GONE else View.VISIBLE)
        if (bitmap != null) views.setImageViewBitmap(view, bitmap)
    }

    /** En los puntos, la unidad va más pequeña que la cifra. */
    private fun styled(value: String): CharSequence {
        val space = value.indexOf(' ')
        if (id != "points" || space < 1 || !value[0].isDigit()) return value
        return SpannableString(value).apply {
            setSpan(RelativeSizeSpan(0.5f), space, value.length, Spanned.SPAN_EXCLUSIVE_EXCLUSIVE)
        }
    }

    protected fun show(views: RemoteViews, view: Int, text: CharSequence) {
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
    override fun render(context: Context, options: Bundle, data: Map<String, String>): RemoteViews {
        val views = RemoteViews(context.packageName, R.layout.widget_checkin)
        views.setTextViewText(R.id.widget_title, data["checkin_title"] ?: "YouAndMe")
        val route = data["checkin_route"] ?: ""
        // en una fila baja no cabe el título: quedan solo las caritas
        val height = options.getInt(AppWidgetManager.OPTION_APPWIDGET_MAX_HEIGHT)
        views.setViewVisibility(R.id.widget_header, if (height in 1..87) View.GONE else View.VISIBLE)

        // el check-in de hoy queda marcado
        val today = SimpleDateFormat("yyyy-MM-dd", Locale.US).format(Date())
        val fresh = data["day"] == today
        show(views, R.id.widget_chip, if (fresh) data["checkin_chip"] ?: "" else "")
        val chosen = if (fresh) data["checkin_mood"]?.toIntOrNull() else null
        listOf(R.id.mark1, R.id.mark2, R.id.mark3, R.id.mark4, R.id.mark5).forEachIndexed { i, mark ->
            views.setViewVisibility(mark, if (chosen == i + 1) View.VISIBLE else View.GONE)
        }
        listOf(R.id.mood1, R.id.mood2, R.id.mood3, R.id.mood4, R.id.mood5).forEachIndexed { i, face ->
            views.setOnClickPendingIntent(face, open(context, if (route.isEmpty()) "" else "$route?mood=${i + 1}"))
        }
        views.setOnClickPendingIntent(R.id.widget_root, open(context, route))
        return views
    }
}

object Widgets {
    private val providers = mapOf(
        "tasks" to TasksWidget::class.java, "next" to NextWidget::class.java,
        "checkin" to CheckinWidget::class.java, "points" to PointsWidget::class.java,
        "reward" to RewardWidget::class.java, "subMood" to SubMoodWidget::class.java,
        "review" to ReviewWidget::class.java, "progress" to ProgressWidget::class.java,
        "countdown" to CountdownWidget::class.java,
    )

    /** Pinta el widget en una imagen (PNG) del tamaño pedido en dp, para enseñarlo dentro de la app. */
    fun preview(context: Context, id: String, data: Map<*, *>, width: Int, height: Int): ByteArray? {
        val widget = providers[id]?.getDeclaredConstructor()?.newInstance() as BaseWidget? ?: return null
        val density = context.resources.displayMetrics.density
        val w = (width * density).toInt()
        val h = (height * density).toInt()
        val values = data.entries.associate { it.key as String to it.value as String }
        val view = widget.render(context, Bundle(), values).apply(context, FrameLayout(context))
        view.measure(
            View.MeasureSpec.makeMeasureSpec(w, View.MeasureSpec.EXACTLY),
            View.MeasureSpec.makeMeasureSpec(h, View.MeasureSpec.EXACTLY),
        )
        view.layout(0, 0, w, h)
        val bitmap = Bitmap.createBitmap(w, h, Bitmap.Config.ARGB_8888)
        view.draw(Canvas(bitmap))
        return ByteArrayOutputStream().also { bitmap.compress(Bitmap.CompressFormat.PNG, 100, it) }.toByteArray()
    }

    /** Abre el diálogo del sistema para colocar el widget. False si el lanzador no lo admite. */
    fun pin(context: Context, id: String): Boolean {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return false
        val provider = providers[id] ?: return false
        val manager = AppWidgetManager.getInstance(context)
        if (!manager.isRequestPinAppWidgetSupported) return false
        return manager.requestPinAppWidget(ComponentName(context, provider), null, null)
    }

    /** Hay algún widget de YouAndMe en la pantalla de inicio. */
    fun anyPlaced(context: Context): Boolean {
        val manager = AppWidgetManager.getInstance(context)
        return providers.values.any { manager.getAppWidgetIds(ComponentName(context, it)).isNotEmpty() }
    }

    fun save(context: Context, data: Map<*, *>) {
        val edit = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE).edit().clear()
        for ((key, value) in data) edit.putString(key as String, value as String)
        edit.apply()
        val manager = AppWidgetManager.getInstance(context)
        for (provider in providers.values) {
            val ids = manager.getAppWidgetIds(ComponentName(context, provider))
            if (ids.isEmpty()) continue
            context.sendBroadcast(Intent(context, provider)
                .setAction(AppWidgetManager.ACTION_APPWIDGET_UPDATE)
                .putExtra(AppWidgetManager.EXTRA_APPWIDGET_IDS, ids))
        }
    }
}
