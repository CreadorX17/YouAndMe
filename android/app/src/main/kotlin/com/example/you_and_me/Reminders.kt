package com.example.you_and_me

import android.app.AlarmManager
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.os.Build
import androidx.core.app.NotificationCompat
import androidx.core.app.NotificationManagerCompat
import org.json.JSONArray
import org.json.JSONObject

/** Avisos de tareas: la app calcula cuándo y con qué texto; aquí solo se programan y se muestran. */
object Reminders {
    private const val PREFS = "reminders"
    private const val KEY = "list"
    private const val CHANNEL = "reminders"

    /** Sustituye todos los avisos programados por [items] (cada uno trae at, title, body, channel y route). */
    fun set(context: Context, items: List<Map<*, *>>) {
        cancelAll(context)
        val array = JSONArray()
        items.forEach { m ->
            array.put(JSONObject().apply {
                put("at", (m["at"] as Number).toLong())
                put("title", m["title"] as String)
                put("body", m["body"] as String)
                put("channel", m["channel"] as String)
                put("route", m["route"] as String)
            })
        }
        context.getSharedPreferences(PREFS, Context.MODE_PRIVATE).edit().putString(KEY, array.toString()).apply()
        arm(context, array)
    }

    /** Tras reiniciar o actualizar la app el sistema borra las alarmas: se vuelven a programar las que faltan. */
    fun rearm(context: Context) {
        val raw = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE).getString(KEY, null) ?: return
        arm(context, JSONArray(raw))
    }

    /** Hay avisos programados: el trabajo en segundo plano debe seguir para mantenerlos al día. */
    fun wanted(context: Context): Boolean =
        context.getSharedPreferences(PREFS, Context.MODE_PRIVATE).getString(KEY, null).let { it != null && it != "[]" }

    fun allowed(context: Context): Boolean = NotificationManagerCompat.from(context).areNotificationsEnabled()

    private fun cancelAll(context: Context) {
        val raw = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE).getString(KEY, null) ?: return
        val manager = context.getSystemService(Context.ALARM_SERVICE) as AlarmManager
        for (i in 0 until JSONArray(raw).length()) manager.cancel(intent(context, i, null))
    }

    private fun arm(context: Context, array: JSONArray) {
        val manager = context.getSystemService(Context.ALARM_SERVICE) as AlarmManager
        val now = System.currentTimeMillis()
        for (i in 0 until array.length()) {
            val item = array.getJSONObject(i)
            val at = item.getLong("at")
            if (at <= now) continue
            // Sin permiso de alarmas exactas: Android puede retrasarlo unos minutos con el móvil en reposo.
            manager.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, at, intent(context, i, item))
        }
    }

    private fun intent(context: Context, index: Int, item: JSONObject?): PendingIntent {
        val intent = Intent(context, ReminderReceiver::class.java)
        item?.let {
            intent.putExtra("title", it.getString("title")).putExtra("body", it.getString("body"))
                .putExtra("channel", it.getString("channel")).putExtra("route", it.getString("route"))
                .putExtra("at", it.getLong("at"))
        }
        return PendingIntent.getBroadcast(context, index, intent, PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE)
    }

    fun show(context: Context, intent: Intent) {
        if (!allowed(context)) return
        val manager = context.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            manager.createNotificationChannel(
                NotificationChannel(CHANNEL, intent.getStringExtra("channel") ?: "YouAndMe", NotificationManager.IMPORTANCE_DEFAULT))
        }
        val open = Intent(context, MainActivity::class.java)
            .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP or Intent.FLAG_ACTIVITY_SINGLE_TOP)
            .putExtra(WIDGET_ROUTE, intent.getStringExtra("route") ?: "")
        val tap = PendingIntent.getActivity(context, 0, open, PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE)
        // Con el móvil bloqueado solo se ve «YouAndMe»: el texto aparece al desbloquear.
        val hidden = NotificationCompat.Builder(context, CHANNEL)
            .setSmallIcon(R.drawable.ic_stat_notify).setContentTitle("YouAndMe").build()
        val notification = NotificationCompat.Builder(context, CHANNEL)
            .setSmallIcon(R.drawable.ic_stat_notify)
            .setColor(0xFFC19DE6.toInt())
            .setContentTitle(intent.getStringExtra("title"))
            .setContentText(intent.getStringExtra("body"))
            .setVisibility(NotificationCompat.VISIBILITY_PRIVATE)
            .setPublicVersion(hidden)
            .setAutoCancel(true)
            .setContentIntent(tap)
            .build()
        manager.notify("${intent.getLongExtra("at", 0)}${intent.getStringExtra("body")}".hashCode(), notification)
    }
}

class ReminderReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) = Reminders.show(context, intent)
}
